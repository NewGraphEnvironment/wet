# The fixture tree (helper-discharge.R): segments 701001 and 701002 in SALR,
# both sources, months 0-12. Read from its parquet parts, from Postgres after
# wet_db_load() into a throwaway schema, and fwapg's routed table.

fixture_catalog <- function(env = parent.frame()) {
  root <- local_discharge_tree(env)
  wet_catalog(file.path(root, "manifest.json"))
}

fixture_values <- function() {
  parts <- discharge_fixture_parts()
  seg <- parts[grepl("^segment_monthly", names(parts))]
  src <- sub(".*source=([a-z_]+)/.*", "\\1", names(seg))
  out <- do.call(rbind, Map(function(d, s) data.frame(d[c("linear_feature_id", "month", "q_m3s", "pick")], source = s),
                            seg, src))
  rownames(out) <- NULL
  out
}

seg_ds <- "discharge/fwa/v1/segment_monthly"

test_that("the parquet parts give each source's months 0-12, in the station family's shape", {
  cat <- fixture_catalog()
  out <- wet_segment_monthly(NULL, c(701002, 701001), catalog = cat)
  expect_named(out, c("linear_feature_id", "month", "q_m3s", "source", "pick"))
  expect_type(out$linear_feature_id, "integer")
  expect_type(out$pick, "logical")
  expect_type(out$month, "integer")
  expect_identical(nrow(out), 52L)
  # ordered by source as asked, segment as given, month
  expect_identical(out$source, rep(c("pcic_routed", "wet_balance"), each = 26))
  expect_identical(out$linear_feature_id, rep(rep(c(701002L, 701001L), each = 13), 2))
  expect_identical(out$month, rep(0:12, 4))
  fx <- fixture_values()
  key <- function(d) paste(d$source, d$linear_feature_id, d$month)
  expect_equal(out$q_m3s, fx$q_m3s[match(key(out), key(fx))])
  expect_identical(out$pick, fx$pick[match(key(out), key(fx))])
  # the fixture's picks: routed on 701001, the balance on 701002, on every month
  expect_true(all(out$pick[out$source == "pcic_routed" & out$linear_feature_id == 701001L]))
  expect_true(all(out$pick[out$source == "wet_balance" & out$linear_feature_id == 701002L]))
  expect_false(any(out$pick[out$source == "wet_balance" & out$linear_feature_id == 701001L]))
  one <- wet_segment_monthly(NULL, 701001, source = "wet_balance", catalog = cat)
  expect_identical(unique(one$source), "wet_balance")
  expect_identical(nrow(one), 13L)
})

test_that("a missing segment comes back as 13 NA rows, and duplicates once", {
  cat <- fixture_catalog()
  out <- wet_segment_monthly(NULL, c(701001, 999, 701001), source = "pcic_routed", catalog = cat)
  expect_identical(nrow(out), 26L)
  expect_identical(out$linear_feature_id, rep(c(701001L, 999L), each = 13))
  expect_true(all(is.na(out$q_m3s[out$linear_feature_id == 999L])))
  expect_true(all(is.na(out$pick[out$linear_feature_id == 999L])))
  expect_false(anyNA(out$q_m3s[out$linear_feature_id == 701001L]))
  expect_false(anyNA(out$pick[out$linear_feature_id == 701001L]))
  # a group that does not hold the segment reads as missing, not as an error
  g <- wet_segment_monthly(NULL, 701001, source = "pcic_routed", groups = "BULK", catalog = cat)
  expect_true(all(is.na(g$q_m3s)))
  expect_type(g$pick, "logical")
  expect_true(all(is.na(g$pick)))
  g <- wet_segment_monthly(NULL, 701001, source = "pcic_routed", groups = c("BULK", "SALR"), catalog = cat)
  expect_false(anyNA(g$q_m3s))
})

test_that("bad arguments and absent sources stop with the name", {
  cat <- fixture_catalog()
  expect_error(wet_segment_monthly(NULL, c(701001, NA), catalog = cat), "segments")
  expect_error(wet_segment_monthly(NULL, 701001.5, catalog = cat), "segments")
  expect_error(wet_segment_monthly(NULL, "701001", catalog = cat), "segments")
  expect_error(wet_segment_monthly(NULL, 701001, source = "pcic_gridded", catalog = cat), "pcic_gridded")
  expect_error(wet_segment_monthly(NULL, 701001, scenario = "ssp585", catalog = cat), "ssp585")
  no_bal <- cat[cat$source != "wet_balance", ]
  expect_error(wet_segment_monthly(NULL, 701001, catalog = no_bal), "wet_balance")
  expect_error(wet_segment_monthly(NULL, 701001, groups = NA, catalog = cat), "groups")
  expect_error(wet_segment_monthly(NULL, 701001, from = "fwapg"), "conn")
})

test_that("zero segments give zero rows", {
  cat <- fixture_catalog()
  out <- wet_segment_monthly(NULL, integer(), catalog = cat)
  expect_identical(nrow(out), 0L)
  expect_named(out, c("linear_feature_id", "month", "q_m3s", "source", "pick"))
  expect_type(out$pick, "logical")
})

test_that("two rows for one segment, month and source are refused", {
  cat <- fixture_catalog()
  dup <- cat[rep(which(cat$source == "pcic_routed" & grepl("segment", cat$dataset)), 2), ]
  expect_error(wet_segment_monthly(NULL, 701001, source = "pcic_routed", catalog = dup), "more than one")
})

# ---- Postgres --------------------------------------------------------------------------------------

local_pg_dataset <- function(conn, env = parent.frame(), ...) {
  cat <- fixture_catalog(env)
  digits <- as.integer(strsplit(as.character(Sys.getpid()), "")[[1]])
  schema <- paste0("wet_test_", paste(letters[digits + 1L], collapse = ""))
  cat$dataset <- sub("^discharge/", paste0(schema, "/"), cat$dataset)
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)), envir = env)
  ds <- paste0(schema, "/fwa/v1/segment_monthly")
  wet_db_load(conn, cat, ds, cache_dir = withr::local_tempdir(.local_envir = env), ...)
  list(catalog = cat, dataset = ds)
}

test_that("the Postgres table after wet_db_load() reads the same as the parts", {
  conn <- local_fwapg()
  pg <- local_pg_dataset(conn)
  ids <- c(701002, 999, 701001)
  from_pg <- wet:::wet_segment_read(conn, pg$dataset, ids, c("wet_balance", "pcic_routed"), "published",
                                    "historical", NULL, NULL)
  from_pq <- wet:::wet_segment_read(NULL, pg$dataset, ids, c("wet_balance", "pcic_routed"), "published",
                                    "historical", NULL, pg$catalog)
  expect_identical(nrow(from_pg), 78L)
  expect_equal(from_pg, from_pq)
  expect_identical(sum(is.na(from_pg$q_m3s)), 26L)
  expect_type(from_pg$pick, "logical")
  expect_identical(sum(is.na(from_pg$pick)), 26L)
  g <- wet:::wet_segment_read(conn, pg$dataset, 701001, "pcic_routed", "published", "historical", "BULK", NULL)
  expect_true(all(is.na(g$q_m3s)))
  # a scenario never loaded is an error, not every segment missing
  expect_error(wet:::wet_segment_read(conn, pg$dataset, 701001, "pcic_routed", "published", "ssp585", NULL, NULL),
               "no rows for scenario ssp585.*wet_db_load")
})

test_that("a table loaded as a subset warns, and a missing table names wet_db_load()", {
  conn <- local_fwapg()
  pg <- local_pg_dataset(conn, pick_only = TRUE)
  expect_warning(
    out <- wet:::wet_segment_read(conn, pg$dataset, 701001, "pcic_routed", "published", "historical", NULL, NULL),
    "subset"
  )
  expect_false(anyNA(out$q_m3s))
  # a pick-only load holds the picked rows alone: routed on 701001 reads TRUE
  expect_true(all(out$pick))
  expect_error(wet:::wet_segment_read(conn, "wet_test_nothere/fwa/v1/segment_monthly", 701001, "pcic_routed",
                                      "published", "historical", NULL, NULL),
               "wet_test_nothere.fwa_v1_segment_monthly.*wet_db_load")
})

test_that("a table loaded without a pick column names wet_db_load()", {
  conn <- local_fwapg()
  pg <- local_pg_dataset(conn)
  DBI::dbExecute(conn, sprintf("ALTER TABLE %s DROP COLUMN pick", gsub("/fwa/v1/", ".fwa_v1_", pg$dataset)))
  expect_error(wet:::wet_segment_read(conn, pg$dataset, 701001, "pcic_routed", "published", "historical", NULL, NULL),
               "no `pick` column.*wet_db_load")
})

test_that("fwapg's routed table gives its months, and month 0 as their plain mean", {
  conn <- local_fwapg()
  skip_if(is.na(DBI::dbGetQuery(conn, "SELECT to_regclass('pcic.discharge_monthly') AS t")$t),
          "no pcic.discharge_monthly")
  ref <- DBI::dbGetQuery(conn, "SELECT month, q_m3s FROM pcic.discharge_monthly
                                WHERE (model, scenario, period) = ('PNWNAmet', 'historical', '1981-2010')
                                AND linear_feature_id = 17094080 ORDER BY month")
  skip_if(nrow(ref) != 12, "no routed months for 17094080")
  out <- wet_segment_monthly(conn, c(17094080, 1), source = "pcic_routed", from = "fwapg")
  expect_identical(nrow(out), 26L)
  b <- out[out$linear_feature_id == 17094080L, ]
  expect_identical(b$month, 0:12)
  expect_equal(b$q_m3s[-1], ref$q_m3s)
  expect_equal(b$q_m3s[1], mean(ref$q_m3s))
  # fwapg's table has no pick: wet's rule, so NA, logical
  expect_named(out, c("linear_feature_id", "month", "q_m3s", "source", "pick"))
  expect_type(out$pick, "logical")
  expect_true(all(is.na(out$pick)))
  expect_true(all(is.na(out$q_m3s[out$linear_feature_id == 1L])))
  # left out, `source` is what fwapg holds
  expect_identical(wet_segment_monthly(conn, c(17094080, 1), from = "fwapg"), out)
  expect_error(wet_segment_monthly(conn, 17094080, source = "wet_balance", from = "fwapg"), "wet_balance")
  expect_error(wet_segment_monthly(conn, 17094080, source = "pcic_routed", from = "fwapg", scenario = "ssp585"),
               "historical")
})

test_that("fwapg's month 0 is NA unless all twelve months have flow", {
  d <- data.frame(linear_feature_id = c(rep(1L, 12), rep(2L, 11), rep(3L, 12)),
                  month = c(1:12, 1:11, 1:12), q_m3s = c(1:12, 1:11, c(1:11, NA)))
  expect_identical(wet:::wet_segment_annual(d)$q_m3s, c(6.5, NA, NA))
})

test_that("a missing fwapg table names the fork's loads, and a missing run is an error", {
  conn <- local_fwapg()
  lk <- wet:::wet_segment_sources("discharge/fwa/v1/segment_monthly")
  lk <- lk[lk$from == "fwapg", ]
  expect_identical(unlist(lk[c("location", "model", "scenario", "period")], use.names = FALSE),
                   c("pcic.discharge_monthly", "PNWNAmet", "historical", "1981-2010"))
  mock <- function(...) function(dataset) utils::modifyList(lk, list(...))
  local_mocked_bindings(wet_segment_sources = mock(location = "pcic.no_such_table"))
  expect_error(wet_segment_monthly(conn, 17094080, source = "pcic_routed", from = "fwapg"),
               "no_such_table.*NewGraphEnvironment fork.*pcic_schema.sql.*pcic.sql.*pcic_run.sql")
  skip_if(is.na(DBI::dbGetQuery(conn, "SELECT to_regclass('pcic.discharge_monthly') AS t")$t),
          "no pcic.discharge_monthly")
  # a run never loaded is an error, not every segment missing
  local_mocked_bindings(wet_segment_sources = mock(period = "1900-1901"))
  expect_error(wet_segment_monthly(conn, 17094080, source = "pcic_routed", from = "fwapg"),
               "no rows for the run PNWNAmet historical 1900-1901.*pcic_run.sql")
})

# ---- flow under an emissions pathway (#398), helper-scenario.R's tree ---------------------------------
scenario_want <- function(rcp, forcing, period, ids) {
  x <- scenario_fixture_part(rcp, forcing)
  x <- x[x$period == period, ]
  x$q_m3s[match(paste(rep(ids, each = 13), 0:12), paste(x$linear_feature_id, x$month))]
}

test_that("a pathway's read is one period of the default forcing, or of the model named", {
  cat <- local_scenario_catalog()
  ids <- c(701002L, 999L, 701001L)
  q <- wet_segment_monthly(NULL, ids, scenario = "rcp85", catalog = cat, period = "2041-2070")
  expect_named(q, c("linear_feature_id", "month", "q_m3s", "source", "pick"))
  expect_identical(unique(q$source), "pcic_gridded")
  expect_identical(q$linear_feature_id, rep(ids, each = 13L))
  expect_equal(q$q_m3s, scenario_want("rcp85", "ensemble", "2041-2070", ids))
  expect_identical(q$pick, ifelse(q$linear_feature_id == 999L, NA, TRUE))
  m <- wet_segment_monthly(NULL, 701001, scenario = "rcp85", catalog = cat, period = "2041-2070", forcing = "CanESM2")
  expect_equal(m$q_m3s, scenario_want("rcp85", "CanESM2", "2041-2070", 701001L))
  expect_false(any(m$pick))
  # the default forcing by its name is the default read
  expect_identical(wet_segment_monthly(NULL, ids, scenario = "rcp85", catalog = cat, period = "2041-2070",
                                       forcing = "ensemble"), q)
  # each pathway and period is its own
  year <- function(rcp, p) wet_segment_monthly(NULL, 701001, scenario = rcp, catalog = cat, period = p)$q_m3s[1]
  expect_equal(c(year("rcp45", "1981-2010"), year("rcp45", "2041-2070"), year("rcp85", "1981-2010")), c(2.5, 3.05, 2.6))
  expect_true(all(is.na(wet_segment_monthly(NULL, 701001, scenario = "rcp45", groups = "BULK", catalog = cat,
                                            period = "1981-2010")$q_m3s)))
  # and found by the tree's option when no catalogue is given
  withr::local_options(wet.scenario_catalog_url = attr(cat, "manifest"), wet.catalog_url = "/nowhere/manifest.json")
  expect_identical(wet_segment_monthly(NULL, ids, scenario = "rcp85", period = "2041-2070"), q)
})

test_that("what a pathway's read cannot take is refused by name", {
  cat <- local_scenario_catalog()
  read <- function(...) wet_segment_monthly(NULL, 701001, catalog = cat, ...)
  expect_error(read(scenario = "rcp45"), "needs `period`, one of 1981-2010, 2011-2040, 2041-2070, 2070-2099$")
  expect_error(read(scenario = "rcp45", period = "2071-2099"), "got 2071-2099")
  expect_error(read(scenario = "rcp45", period = c("1981-2010", "2041-2070")), "needs `period`")
  expect_error(read(scenario = "rcp45", period = NA_character_), "needs `period`")
  expect_error(read(scenario = "rcp45", period = "1981-2010", forcing = "CCSM4"),
               "no .* parts for forcing CCSM4; it has ACCESS1-0, CanESM2, ensemble")
  expect_error(read(scenario = "rcp45", period = "1981-2010", forcing = scenario_models), "one climate model")
  expect_error(read(scenario = "rcp45", period = "1981-2010", source = "wet_balance"), "some of pcic_gridded")
  # a period the tree does not hold reads as missing, as any row that is not there
  expect_true(all(is.na(read(scenario = "rcp45", period = "2070-2099")$q_m3s)))
  # the historical read takes neither argument, and each tree's catalogue is its own
  hist <- fixture_catalog()
  expect_error(wet_segment_monthly(NULL, 701001, catalog = hist, period = "1981-2010"), "historical takes neither")
  expect_error(wet_segment_monthly(NULL, 701001, catalog = hist, forcing = "climr"), "historical takes neither")
  expect_error(wet_segment_monthly(NULL, 701001, scenario = "rcp45", period = "1981-2010", catalog = hist),
               "the catalog is discharge/fwa/v1: give wet_catalog\\(tree = \"discharge_scenario\"\\)")
  # base subset() drops the catalogue's attributes, and the parts it keeps still read
  q <- wet_segment_monthly(NULL, 701001, scenario = "rcp45", catalog = subset(cat, forcing == "ensemble"),
                           period = "1981-2010")
  expect_identical(sum(!is.na(q$q_m3s)), 13L)
  # one left with no parts is not another tree
  expect_error(wet_segment_monthly(NULL, 701001, scenario = "rcp45", catalog = subset(cat, forcing == "NOSUCH"),
                                   period = "1981-2010"), "the catalog has no parts for")
  expect_error(read(), "no parts for discharge/fwa/v1/segment_monthly historical")
  expect_error(wet_segment_monthly(structure(list(), class = "none"), 701001, scenario = "rcp45", from = "fwapg",
                                   period = "1981-2010", forcing = "CanESM2"), "historical scenario only, not rcp45")
  expect_error(wet_segment_monthly(structure(list(), class = "none"), 701001, scenario = "rcp45", from = "fwapg"),
               "historical scenario only, not rcp45")
})

test_that("a default read stops on a row that is not the default", {
  cat <- local_scenario_catalog(change = function(x, key) {
    if (grepl("rcp45/forcing=ensemble", key)) x$pick[x$linear_feature_id == 701002L & x$month == 7L] <- FALSE
    x
  })
  read <- function(...) wet_segment_monthly(NULL, 701002, scenario = "rcp45", period = "1981-2010", catalog = cat, ...)
  expect_error(read(), "a row of ensemble is not the default")
  # named, the rows are what they say they are
  expect_identical(which(!read(forcing = "ensemble")$pick), 8L)
})

test_that("the lookup of today's datasets is unchanged, and a scenario finds its dataset", {
  expect_identical(wet_segment_sources(seg_ds)$source, c("pcic_routed", "wet_balance", "pcic_routed"))
  s <- wet_segment_sources("discharge_scenario/fwa/v1/segment_monthly")
  expect_identical(s[c("from", "source")], data.frame(from = "published", source = "pcic_gridded"))
  expect_identical(wet_scenario_dataset("historical"), seg_ds)
  expect_identical(wet_scenario_dataset("ssp585"), seg_ds)
  expect_identical(wet_scenario_dataset("rcp85"), "discharge_scenario/fwa/v1/segment_monthly")
})

test_that("a pathway in Postgres reads as its parts do, and says what is not loaded", {
  conn <- local_fwapg()
  cat <- local_scenario_catalog()
  want <- wet_segment_monthly(NULL, c(701002, 999), scenario = "rcp45", catalog = cat, period = "2041-2070")
  model <- wet_segment_monthly(NULL, 701001, scenario = "rcp45", catalog = cat, period = "1981-2010",
                               forcing = "CanESM2")
  digits <- as.integer(strsplit(as.character(Sys.getpid()), "")[[1]])
  schema <- paste0("wet_test_", paste(letters[digits + 1L], collapse = ""))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)))
  cat$dataset <- sub("^discharge_scenario/", paste0(schema, "/"), cat$dataset)
  ds <- paste0(schema, "/fwa/v1/segment_monthly")
  # the throwaway schema stands for the scenario tree while it is read
  local_mocked_bindings(wet_scenario_id = paste0(schema, "/fwa/v1"))
  attr(cat, "id") <- wet_scenario_id
  read <- function(...) wet_segment_monthly(conn, ...)
  expect_error(read(701001, scenario = "rcp45", period = "1981-2010"),
               "does not exist.*tree = \"discharge_scenario\".*scenario = \"rcp45\"")
  wet_db_load(conn, cat, ds, scenario = "rcp45")
  expect_equal(read(c(701002, 999), scenario = "rcp45", period = "2041-2070"), want)
  expect_equal(read(701001, scenario = "rcp45", period = "1981-2010", forcing = "CanESM2"), model)
  expect_error(read(701001, scenario = "rcp85", period = "1981-2010"), "no rows for scenario rcp85, forcing ensemble")
  # one forcing loaded: the default reads with the subset's warning, and a model says it is not there
  wet_db_load(conn, cat, ds, scenario = "rcp45", forcing = "ensemble")
  expect_warning(out <- read(c(701002, 999), scenario = "rcp45", period = "2041-2070"), "forcing IN \\('ensemble'\\)")
  expect_equal(out, want)
  expect_error(suppressWarnings(read(701001, scenario = "rcp45", period = "1981-2010", forcing = "CanESM2")),
               "no rows for scenario rcp45, forcing CanESM2.*it has forcing ensemble")
})

test_that("each pathway in one table answers for its own load, not for the last one", {
  conn <- local_fwapg()
  cat <- local_scenario_load(conn)
  ds <- unique(cat$dataset)
  local_mocked_bindings(wet_scenario_id = sub("/segment_monthly$", "", ds))
  attr(cat, "id") <- wet_scenario_id
  read <- function(...) wet_segment_monthly(conn, 701001, period = "1981-2010", ...)
  wet_db_load(conn, cat, ds, scenario = "rcp45")
  wet_db_load(conn, cat, ds, scenario = "rcp85", forcing = "ensemble", groups = "SALR")
  expect_no_warning(whole <- read(scenario = "rcp45"))
  expect_warning(read(scenario = "rcp85"), "watershed_group_code IN \\('SALR'\\)")
  # a load limited to groups does not hide a model that was not loaded, or does not exist
  expect_error(suppressWarnings(read(scenario = "rcp85", forcing = "CanESM2")), "no rows for scenario rcp85, forcing CanESM2")
  expect_error(suppressWarnings(read(scenario = "rcp85", forcing = "NOSUCH")), "no rows for scenario rcp85, forcing NOSUCH")
  # the subset is the first pathway's, and the whole load of the other comes after it
  wet_db_load(conn, cat, ds, scenario = "rcp45", months = 0)
  wet_db_load(conn, cat, ds, scenario = "rcp85")
  expect_warning(out <- read(scenario = "rcp45"), "loaded as a subset \\(month IN \\(0\\)\\)")
  expect_identical(is.na(out$q_m3s), out$month != 0)
  expect_no_warning(read(scenario = "rcp85"))
  # every forcing named is the whole scenario, not a subset of it
  wet_db_load(conn, cat, ds, scenario = "rcp85", forcing = rev(unique(cat$forcing)))
  expect_no_warning(read(scenario = "rcp85"))
  # without the record of loads the table's comment answers, for the scenario it names and no other
  DBI::dbExecute(conn, sprintf("DROP TABLE %s.wet_load", sub("/.*", "", ds)))
  expect_no_warning(read(scenario = "rcp85"))
  expect_warning(read(scenario = "rcp45"), "does not say what was loaded for scenario rcp45")
})
