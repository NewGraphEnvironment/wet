# The bundled fixture tree, loaded into a throwaway schema in the local fwapg.
# The dataset ID is rewritten so the table lands in `wet_test_<n>`, never in
# the real `discharge` schema.

local_load_catalog <- function(conn, env = parent.frame()) {
  root <- local_discharge_tree(env)
  cat <- wet_catalog(file.path(root, "manifest.json"))
  # letters only: a dataset ID's variable admits no digits
  digits <- as.integer(strsplit(as.character(Sys.getpid()), "")[[1]])
  schema <- paste0("wet_test_", paste(letters[digits + 1L], collapse = ""))
  cat$dataset <- sub("^discharge/", paste0(schema, "/"), cat$dataset)
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)), envir = env)
  cat
}

test_that("a scenario loads, with the Hive keys as columns, and fresh's subquery gets one row per segment", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  out <- wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  expect_identical(sum(out$rows), 52)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  x <- DBI::dbGetQuery(conn, paste("SELECT * FROM", tbl))
  expect_identical(nrow(x), 52L)
  expect_setequal(paste(x$forcing, x$source), c("PNWNAmet pcic_routed", "climr wet_balance"))
  expect_type(x$pick, "logical")
  sql_fresh <- "select linear_feature_id, q_m3s as mad_m3s from %s where scenario = 'historical' and month = 0 and pick"
  fresh <- DBI::dbGetQuery(conn, sprintf(sql_fresh, tbl))
  expect_identical(sort(fresh$linear_feature_id), c(701001L, 701002L))
  expect_identical(fresh$mad_m3s[order(fresh$linear_feature_id)], c(2.4, 0.6))
  sql_key <- "SELECT a.attname FROM pg_index i
    JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
    WHERE i.indrelid = '%s'::regclass AND i.indisprimary"
  key <- DBI::dbGetQuery(conn, sprintf(sql_key, tbl))$attname
  expect_setequal(key, c("scenario", "forcing", "source", "linear_feature_id", "month", "period"))
  idx <- DBI::dbGetQuery(conn, sprintf("SELECT indexdef FROM pg_indexes WHERE schemaname = '%s'", sub("/.*", "", ds)))$indexdef
  expect_true(any(grepl("(scenario, linear_feature_id) WHERE ((month = 0) AND pick)", idx, fixed = TRUE)))
  expect_match(DBI::dbGetQuery(conn, sprintf("SELECT obj_description('%s'::regclass) AS d", tbl))$d,
               "scenario historical last loaded from")
})

test_that("a reload replaces the scenario rather than adding to it, and subsets apply", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  cache <- withr::local_tempdir()
  wet_db_load(conn, cat, ds, cache_dir = cache)
  wet_db_load(conn, cat, ds, cache_dir = cache)
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl))$n, 52L)
  wet_db_load(conn, cat, ds, months = 0, pick_only = TRUE, cache_dir = cache)
  x <- DBI::dbGetQuery(conn, paste("SELECT * FROM", tbl))
  expect_identical(nrow(x), 2L)
  expect_true(all(x$pick & x$month == 0L))
})

test_that("a part whose bytes differ from the manifest is refused and nothing is written", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  bad <- cat
  bad$md5[bad$source == "wet_balance" & bad$dataset == ds] <- strrep("0", 32)
  expect_error(wet_db_load(conn, bad, ds, months = 0, cache_dir = withr::local_tempdir()),
               "does not match the manifest")
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl))$n, 52L)
})

test_that("the watershed dataset loads, and pick_only is refused there", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("watershed_monthly$", unique(cat$dataset), value = TRUE)
  out <- wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  expect_identical(sum(out$rows), 13)
  expect_error(wet_db_load(conn, cat, ds, pick_only = TRUE, cache_dir = withr::local_tempdir()), "no `pick`")
})

# The catchment example tree (#274), its variable renamed to a throwaway
# schema in the same way.
local_traits_catalog <- function(conn, env = parent.frame()) {
  testthat::skip_if_not_installed("duckdb")
  cat <- wet_catalog(wet_traits_example(file.path(withr::local_tempdir(.local_envir = env), "tree")))
  digits <- as.integer(strsplit(as.character(Sys.getpid()), "")[[1]])
  schema <- paste0("wet_test_", paste(letters[digits + 1L], collapse = ""))
  cat$dataset <- sub("^catchment/", paste0(schema, "/"), cat$dataset)
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)), envir = env)
  cat
}

# The example's rows, read as wet_traits_example() reads them
traits_example_rows <- function(groups) {
  ints <- c("linear_feature_id", "watershed_feature_id")
  chrs <- c("watershed_group_code", "trait_status", "area_source")
  cls <- ifelse(wet_traits_cols %in% ints, "integer", ifelse(wet_traits_cols %in% chrs, "character", "numeric"))
  x <- utils::read.csv(system.file("extdata", "traits_example.csv", package = "wet"),
                       colClasses = stats::setNames(cls, wet_traits_cols), na.strings = "NA")
  x <- x[x$watershed_group_code %in% groups, , drop = FALSE]
  x <- x[order(x$linear_feature_id), , drop = FALSE]
  rownames(x) <- NULL
  x
}

test_that("the catchment traits load by group, keyed without a time column, and a reload replaces them (#274)", {
  conn <- local_fwapg()
  cat <- local_traits_catalog(conn)
  ds <- unique(cat$dataset)
  expect_length(ds, 1L)
  schema <- sub("/.*", "", ds)
  tbl <- paste0(schema, ".fwa_v1_segment_traits")
  load_tbl <- paste0(schema, ".wet_load")
  cache <- withr::local_tempdir()
  rows <- function() {
    x <- DBI::dbGetQuery(conn, paste("SELECT * FROM", tbl, "ORDER BY linear_feature_id"))
    x <- x[wet_traits_cols]
    rownames(x) <- NULL
    x
  }
  loads <- function() {
    x <- DBI::dbGetQuery(conn, paste("SELECT * FROM", load_tbl, "ORDER BY key"))
    x[setdiff(names(x), "loaded_at")]
  }

  out <- wet_db_load(conn, cat, ds, groups = "AAAA", cache_dir = cache)
  expect_identical(out$rows, 4)
  expect_identical(rows(), traits_example_rows("AAAA"))
  x <- DBI::dbGetQuery(conn, paste("SELECT DISTINCT scenario, forcing, source FROM", tbl))
  expect_identical(x, data.frame(scenario = "historical", forcing = "ERA5-Land", source = "wet_upstream"))
  key <- DBI::dbGetQuery(conn, sprintf("SELECT a.attname FROM pg_index i
    JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
    WHERE i.indrelid = '%s'::regclass AND i.indisprimary", tbl))$attname
  expect_setequal(key, c("scenario", "forcing", "source", "linear_feature_id"))
  rec <- loads()
  part <- cat[cat$code == "AAAA", ]
  expect_identical(rec$key, part$key)
  expect_identical(rec$md5, part$md5)
  expect_identical(rec$subset, "watershed_group_code IN ('AAAA')")
  expect_identical(rec$dataset, ds)

  # the same load again replaces the rows and the record
  wet_db_load(conn, cat, ds, groups = "AAAA", cache_dir = cache)
  expect_identical(rows(), traits_example_rows("AAAA"))
  expect_identical(loads(), rec)

  # a whole load holds both groups, segment 6's NAs included; months are ignored
  wet_db_load(conn, cat, ds, months = 0, cache_dir = cache)
  expect_identical(rows(), traits_example_rows(c("AAAA", "BBBB")))
  rec <- loads()
  expect_identical(rec$key, sort(cat$key))
  expect_true(all(is.na(rec$subset)))
  expect_false(grepl("subset", DBI::dbGetQuery(conn, sprintf("SELECT obj_description('%s'::regclass) AS d", tbl))$d))

  expect_error(wet_db_load(conn, cat, ds, pick_only = TRUE, cache_dir = cache), "no `pick`")
})

test_that("a table loaded before a column was added is refused, says to drop it, and loads once dropped (#373)", {
  conn <- local_fwapg()
  cat <- local_traits_catalog(conn)
  ds <- unique(cat$dataset)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_traits")
  cache <- withr::local_tempdir()
  n <- function() DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl))$n
  wet_db_load(conn, cat, ds, groups = "BBBB", cache_dir = cache)
  DBI::dbExecute(conn, paste("ALTER TABLE", tbl, "DROP COLUMN area_source"))
  expect_error(wet_db_load(conn, cat, ds, cache_dir = cache), "drop the table and load again")
  expect_identical(n(), 3L)  # left as it was
  DBI::dbExecute(conn, paste("DROP TABLE", tbl))
  wet_db_load(conn, cat, ds, cache_dir = cache)
  expect_identical(n(), 7L)
})

test_that("a flow table loaded before area_source was added is refused, and loads once dropped (#374)", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  cache <- withr::local_tempdir()
  wet_db_load(conn, cat, ds, months = 0, cache_dir = cache)
  DBI::dbExecute(conn, paste("ALTER TABLE", tbl, "DROP COLUMN area_source"))
  expect_error(wet_db_load(conn, cat, ds, cache_dir = cache), "drop the table and load again")
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl))$n, 4L)  # left as it was
  DBI::dbExecute(conn, paste("DROP TABLE", tbl))
  wet_db_load(conn, cat, ds, months = 0, cache_dir = cache)
  x <- DBI::dbGetQuery(conn, paste("SELECT source, area_source FROM", tbl,
                                   "WHERE linear_feature_id = 701002 ORDER BY 1"))
  expect_identical(x$area_source, c("polygon", "mainflow_tree"))
})

test_that("a group-only discharge load records its month term and group, word for word", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  wet_db_load(conn, cat, ds, groups = "SALR", cache_dir = withr::local_tempdir())
  subset <- paste0("month IN (", paste(0:12, collapse = ", "), ") AND watershed_group_code IN ('SALR')")
  x <- DBI::dbGetQuery(conn, paste0("SELECT DISTINCT subset FROM ", sub("/.*", "", ds), ".wet_load"))
  expect_identical(x$subset, subset)
  d <- DBI::dbGetQuery(conn, sprintf("SELECT obj_description('%s'::regclass) AS d", tbl))$d
  expect_true(endsWith(d, paste0("; subset ", subset)))
})

test_that("a dataset's time column and feature ID column come from its unit (#274)", {
  for (ds in c("catchment/fwa/v1/segment_traits", "wet_test_x/fwa/v1/segment_traits")) {
    expect_identical(wet_timebase(ds)$col, NA_character_)
  }
  expect_identical(wet_timebase("discharge/fwa/v1/segment_monthly"), list(col = "month", values = 0:12))
  expect_identical(wet_timebase("discharge/fwa/v1/segment_daily"), list(col = "doy", values = 1:365))
  expect_error(wet_timebase("discharge/fwa/v1/segment_weekly"), "timebase")
  expect_error(wet_timebase("catchment/fwa/v1/watershed_traits"), "timebase")
  expect_identical(wet_dataset_id_col("catchment/fwa/v1/segment_traits"), "linear_feature_id")
  expect_identical(wet_dataset_id_col("discharge/fwa/v1/segment_monthly"), "linear_feature_id")
  expect_identical(wet_dataset_id_col("discharge/fwa/v1/watershed_monthly"), "watershed_feature_id")
  expect_error(wet_dataset_id_col("discharge/fwa/v1/basin_monthly"), "feature ID")
})

test_that("parts without the dataset's feature ID column are refused before the database is used (#274)", {
  root <- local_discharge_tree()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  cat <- cat[!endsWith(cat$dataset, "/segment_monthly"), ]
  ws <- endsWith(cat$dataset, "/watershed_monthly")
  cat$dataset[ws] <- sub("watershed_monthly$", "segment_monthly", cat$dataset[ws])
  expect_error(wet_db_load(NULL, cat, "discharge/fwa/v1/segment_monthly", cache_dir = withr::local_tempdir()),
               "linear_feature_id")
})

test_that("arguments are checked before anything is written", {
  expect_error(wet_dataset_table("discharge/fwa/segment_monthly"), "dataset ID")
  expect_identical(wet_dataset_table("discharge/fwa/v1/segment_monthly"),
                   c(schema = "discharge", table = "fwa_v1_segment_monthly"))
  cat <- wet_catalog(system.file("extdata", "discharge_manifest.json", package = "wet"))
  expect_error(wet_db_load(NULL, cat, scenario = "ssp245"), "no parts for discharge/fwa/v1/segment_monthly ssp245")
  expect_error(wet_db_load(NULL, cat, months = 13))
})

test_that("the air temperature tree is refused before any part is fetched (#216)", {
  skip_if_not_installed("duckdb")
  cat <- wet_catalog(system.file("air", "manifest.json", package = "wet"))
  cache <- withr::local_tempdir()
  for (d in c("air_temperature/fwa/v1/cell_daily", "air_temperature/fwa/v1/segment_cell")) {
    expect_error(wet_db_load(NULL, cat, d, cache_dir = cache), "wet_air_daily")
  }
  expect_length(list.files(cache, recursive = TRUE), 0L)
})

test_that("a URL part is fetched into the cache, checked, and reused while it matches", {
  root <- local_discharge_tree()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  part <- cat[1, ]
  src <- part$href
  part$href <- paste0("https://example.org/discharge/fwa/v1/", part$key)
  calls <- 0L
  local_mocked_bindings(curl_fetch_disk = function(url, path, ...) {
    calls <<- calls + 1L
    file.copy(src, path, overwrite = TRUE)
    list(status_code = 200L)
  }, .package = "curl")
  cache <- withr::local_tempdir()
  f <- wet_part_fetch(part, cache)
  expect_identical(unname(tools::md5sum(f)), part$md5)
  expect_true(startsWith(f, file.path(cache, "discharge/fwa/v1")))
  wet_part_fetch(part, cache)
  expect_identical(calls, 1L)
  local_mocked_bindings(curl_fetch_disk = function(url, path, ...) list(status_code = 404L), .package = "curl")
  expect_error(wet_part_fetch(part, withr::local_tempdir()), "HTTP 404")
})

test_that("a failure partway through a load leaves the previous rows", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  appended <- 0L
  real_append <- DBI::dbAppendTable
  local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
    appended <<- appended + 1L
    if (appended == 2L) stop("connection lost")
    real_append(conn, name, value, ...)
  }, .package = "DBI")
  expect_error(wet_db_load(conn, cat, ds, months = 0, cache_dir = withr::local_tempdir()), "connection lost")
  expect_identical(appended, 2L)
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl))$n, 52L)
})

test_that("two picked rows for one segment and month are refused, and the load rolled back", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  tbl <- paste0(sub("/.*", "", ds), ".fwa_v1_segment_monthly")
  wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  # the balance part, rewritten with every row picked
  i <- which(cat$dataset == ds & cat$source == "wet_balance")
  con <- DBI::dbConnect(duckdb::duckdb())
  x <- DBI::dbGetQuery(con, "SELECT * FROM read_parquet(?, hive_partitioning = false)", params = list(cat$href[i]))
  x$pick <- TRUE
  duckdb::duckdb_register(con, "x", x)
  DBI::dbExecute(con, sprintf("COPY x TO '%s' (FORMAT parquet)", cat$href[i]))
  DBI::dbDisconnect(con, shutdown = TRUE)
  cat$bytes[i] <- file.size(cat$href[i])
  cat$md5[i] <- unname(tools::md5sum(cat$href[i]))
  load_tbl <- paste0(sub("/.*", "", ds), ".wet_load")
  before <- DBI::dbGetQuery(conn, paste("SELECT * FROM", load_tbl, "ORDER BY key"))
  expect_error(wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir()), "more than one picked row")
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl, "WHERE NOT pick"))$n, 26L)
  # the load table is rolled back with the rows (#88)
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT * FROM", load_tbl, "ORDER BY key")), before)
})

test_that("the load table records each loaded part, replaced per dataset and scenario (#88)", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  schema <- sub("/.*", "", ds)
  tbl <- paste0(schema, ".fwa_v1_segment_monthly")
  load_tbl <- paste0(schema, ".wet_load")
  cache <- withr::local_tempdir()
  comment <- function() DBI::dbGetQuery(conn, sprintf("SELECT obj_description('%s'::regclass) AS d", tbl))$d
  loads <- function() {
    DBI::dbGetQuery(conn, paste("SELECT * FROM", load_tbl, "ORDER BY dataset, scenario, key"))
  }

  out <- wet_db_load(conn, cat, ds, cache_dir = cache)
  x <- loads()
  parts <- cat[cat$dataset == ds & cat$scenario == "historical", ]
  expect_setequal(x$key, parts$key)
  expect_identical(nrow(x), nrow(parts))
  expect_identical(x$md5, parts$md5[match(x$key, parts$key)])
  expect_identical(x$rows, out$rows[match(x$key, out$key)])
  expect_true(all(x$dataset == ds & x$scenario == "historical"))
  expect_true(all(is.na(x$subset)))
  expect_true(all(x$manifest == attr(cat, "manifest")))
  expect_true(all(x$wet_commit == attr(cat, "provenance")$wet_commit))
  expect_true(all(format(x$built, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC") == attr(cat, "built")))
  expect_true(all(is.na(x$recipe_id)))
  expect_false(anyNA(x$loaded_at))
  key <- DBI::dbGetQuery(conn, sprintf("SELECT a.attname FROM pg_index i
    JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
    WHERE i.indrelid = '%s'::regclass AND i.indisprimary", load_tbl))$attname
  expect_setequal(key, c("dataset", "scenario", "key"))
  # the comment link parses keeps its words, with no mention of the load table
  loaded_from <- sprintf("wet_db_load(): %s, scenario historical last loaded from %s (built %s, wet %s)", ds,
                         attr(cat, "manifest"), attr(cat, "built"), attr(cat, "provenance")$wet_commit)
  expect_identical(comment(), loaded_from)

  # a partial reload replaces the scenario's rows and records the subset
  wet_db_load(conn, cat, ds, months = 0, pick_only = TRUE, cache_dir = cache)
  x <- loads()
  expect_identical(nrow(x), nrow(parts))
  expect_true(all(x$subset == "month IN (0) AND pick"))
  expect_true(all(x$rows == 1))
  expect_identical(comment(), paste0(loaded_from, "; subset month IN (0) AND pick"))

  # another scenario's load leaves this one's record alone
  ssp <- cat
  ssp$scenario <- "ssp245"
  wet_db_load(conn, ssp, ds, scenario = "ssp245", cache_dir = cache)
  x <- loads()
  expect_identical(as.vector(table(x$scenario)), rep(nrow(parts), 2L))
  expect_true(all(x$subset[x$scenario == "historical"] == "month IN (0) AND pick"))
  expect_true(all(is.na(x$subset[x$scenario == "ssp245"])))

  # another dataset's load leaves this one's record alone too
  ws <- grep("watershed_monthly$", unique(cat$dataset), value = TRUE)
  wet_db_load(conn, cat, ws, cache_dir = cache)
  expect_setequal(unique(loads()$dataset), c(ds, ws))
  expect_identical(sum(loads()$dataset == ds), 2L * nrow(parts))
})

test_that("a failed load leaves the load table as it was (#88)", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  load_tbl <- paste0(sub("/.*", "", ds), ".wet_load")
  wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  before <- DBI::dbGetQuery(conn, paste("SELECT * FROM", load_tbl, "ORDER BY key"))
  appended <- 0L
  real_append <- DBI::dbAppendTable
  local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
    appended <<- appended + 1L
    if (appended == 2L) stop("connection lost")
    real_append(conn, name, value, ...)
  }, .package = "DBI")
  expect_error(wet_db_load(conn, cat, ds, months = 0, cache_dir = withr::local_tempdir()), "connection lost")
  expect_identical(DBI::dbGetQuery(conn, paste("SELECT * FROM", load_tbl, "ORDER BY key")), before)
})

test_that("the load table records the receipt's recipe_id when the catalog has one (#88)", {
  conn <- local_fwapg()
  cat <- local_load_catalog(conn)
  ds <- grep("segment_monthly$", unique(cat$dataset), value = TRUE)
  attr(cat, "receipt") <- list(key = "receipt.json", recipe_id = strrep("ab", 32))
  wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir())
  x <- DBI::dbGetQuery(conn, paste0("SELECT DISTINCT recipe_id FROM ", sub("/.*", "", ds), ".wet_load"))
  expect_identical(x$recipe_id, strrep("ab", 32))
})

# The scenario tree (#398), its variable renamed to a throwaway schema; its ID stays the scenario tree's
local_scenario_load <- function(conn, ..., env = parent.frame()) {
  cat <- local_scenario_catalog(..., env = env)
  digits <- as.integer(strsplit(as.character(Sys.getpid()), "")[[1]])
  schema <- paste0("wet_test_", paste(letters[digits + 1L], collapse = ""))
  cat$dataset <- sub("^discharge_scenario/", paste0(schema, "/"), cat$dataset)
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)), envir = env)
  cat
}

test_that("a pathway loads with a default a period, and by forcing only that forcing's part", {
  conn <- local_fwapg()
  cat <- local_scenario_load(conn)
  ds <- unique(cat$dataset)
  tbl <- sub("/fwa/v1/", ".fwa_v1_", ds)
  rows <- function(...) DBI::dbGetQuery(conn, paste("SELECT count(*)::int AS n FROM", tbl, ...))$n
  # 2 segments, 13 months, 2 periods, for 2 models and the ensemble
  expect_identical(sum(wet_db_load(conn, cat, ds, scenario = "rcp45")$rows), 156)
  annual <- "WHERE scenario = 'rcp45' AND month = 0 AND pick"
  expect_identical(rows(annual), 4L)
  expect_identical(rows(annual, "AND period = '2041-2070'"), 2L)
  # one forcing of the other pathway: its part alone is fetched, so a broken one beside it is not read
  bad <- cat
  bad$md5[bad$forcing != "ensemble"] <- strrep("0", 32)
  out <- wet_db_load(conn, bad, ds, scenario = "rcp85", forcing = "ensemble", groups = "SALR")
  expect_identical(nrow(out), 1L)
  expect_identical(rows("WHERE scenario = 'rcp85'"), 52L)
  expect_identical(rows("WHERE scenario = 'rcp45'"), 156L)
  rec <- DBI::dbGetQuery(conn, sprintf("SELECT DISTINCT scenario, subset FROM %s.wet_load ORDER BY 1", sub("/.*", "", ds)))
  months <- paste0("month IN (", paste(0:12, collapse = ", "), ")")
  expect_identical(rec$subset, c(NA, paste(months, "AND watershed_group_code IN ('SALR') AND forcing IN ('ensemble')")))
  expect_error(wet_db_load(conn, cat, ds, scenario = "rcp85", forcing = c("ensemble", "CCSM4")),
               "parts for forcing CCSM4; it has ACCESS1-0, CanESM2, ensemble")
  expect_error(wet_db_load(conn, cat, ds, scenario = "rcp85", forcing = character()))
})

test_that("two defaults in one period of a pathway are refused, and the historical tree's rule does not loosen", {
  conn <- local_fwapg()
  cat <- local_scenario_load(conn, change = function(x, key) {
    if (grepl("rcp45/forcing=CanESM2", key)) x$pick <- x$period == "2041-2070"
    x
  })
  ds <- unique(cat$dataset)
  expect_error(wet_db_load(conn, cat, ds, scenario = "rcp45"), "of 2041-2070 has more than one picked row")
  # the same rows under the historical tree's ID: two periods' defaults are two defaults
  expect_silent(wet_db_load(conn, cat, ds, scenario = "rcp85"))
  attr(cat, "id") <- "discharge/fwa/v1"
  expect_error(wet_db_load(conn, cat, ds, scenario = "rcp85"), "month [0-9]+ has more than one picked row")
})
