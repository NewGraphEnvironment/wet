shipped_manifest <- function() system.file("extdata", "discharge_manifest.json", package = "wet")

edit_manifest <- function(root, f) {
  p <- file.path(root, "manifest.json")
  m <- jsonlite::read_json(p)
  jsonlite::write_json(f(m), p, auto_unbox = TRUE, pretty = TRUE, digits = NA)
  p
}

test_that("the shipped manifest reads without its parts present", {
  cat <- wet_catalog(shipped_manifest())
  expect_identical(nrow(cat), 5L)
  expect_identical(attr(cat, "id"), "discharge/fwa/v1")
})

test_that("a manifest reads as one row per part, fields from the path", {
  root <- local_discharge_tree()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  expect_identical(names(cat), c("dataset", "scenario", "forcing", "source", "code", "drainage",
                                 "key", "href", "rows", "bytes", "md5"))
  expect_identical(nrow(cat), 5L)
  expect_setequal(cat$dataset, c("discharge/fwa/v1/segment_monthly", "discharge/fwa/v1/watershed_monthly",
                                 "discharge/fwa/v1/segment_daily"))
  r <- cat[cat$source == "pcic_routed" & cat$dataset == "discharge/fwa/v1/segment_monthly", ]
  expect_identical(c(r$scenario, r$forcing, r$code, r$drainage), c("historical", "PNWNAmet", "100", "Fraser River"))
  expect_identical(r$rows, 26)
  expect_true(all(file.exists(cat$href)))
  expect_identical(unname(tools::md5sum(cat$href)), cat$md5)
  expect_identical(attr(cat, "id"), "discharge/fwa/v1")
  expect_setequal(attr(cat, "sources")$source, c("pcic_routed", "wet_balance"))
  expect_identical(attr(cat, "source_provenance")$pcic_routed$routed_table, "fixture")
  expect_identical(cat$href, file.path(normalizePath(root), cat$key))
})

test_that("the manifest names each dataset's crate schema at its release", {
  root <- local_discharge_tree()
  m <- jsonlite::read_json(file.path(root, "manifest.json"))
  sch <- m$datasets[[1]]$schema
  expect_identical(sch$file_name, m$datasets[[1]]$dataset)
  expect_identical(sch$url, paste0("https://github.com/NewGraphEnvironment/crate/blob/v0.0.0/inst/extdata/schemas/nge/",
                                   m$datasets[[1]]$dataset, ".yaml"))
})

test_that("a URL manifest resolves hrefs against the URL's directory", {
  local_mocked_bindings(curl_fetch_memory = function(url, ...) {
    list(status_code = 200L, content = readBin(shipped_manifest(), "raw", 1e6))
  }, .package = "curl")
  cat <- wet_catalog("https://example.org/discharge/fwa/v1/manifest.json")
  expect_true(all(startsWith(cat$href, "https://example.org/discharge/fwa/v1/")))
  expect_true(all(endsWith(cat$href, cat$key)))
})

test_that("an HTTP failure names its status", {
  local_mocked_bindings(curl_fetch_memory = function(url, ...) {
    list(status_code = 403L, content = charToRaw("<Error/>"))
  }, .package = "curl")
  expect_error(wet_catalog("https://example.org/m.json"), "HTTP 403")
})

test_that("a part field that disagrees with its key cannot arise: fields come from the key", {
  root <- local_discharge_tree()
  p <- edit_manifest(root, function(m) {
    m$parts[[1]]$scenario <- "ssp245"
    m
  })
  cat <- wet_catalog(p)
  expect_false("ssp245" %in% cat$scenario)
})

test_that("malformed manifests are refused", {
  root <- local_discharge_tree()
  expect_error(wet_catalog(edit_manifest(root, function(m) {
    m$parts[[1]]$key <- "segment_monthly/historical/part-100.parquet"
    m
  })), "not a part key")
  root <- local_discharge_tree()
  expect_error(wet_catalog(edit_manifest(root, function(m) {
    m$parts[[1]]$md5 <- "nope"
    m
  })), "md5")
  root <- local_discharge_tree()
  expect_error(wet_catalog(edit_manifest(root, function(m) {
    m$parts <- list()
    m
  })), "no parts")
  root <- local_discharge_tree()
  expect_error(wet_catalog(edit_manifest(root, function(m) {
    m$sources <- m$sources[1]
    m
  })), "does not describe source wet_balance")
  root <- local_discharge_tree()
  expect_error(wet_catalog(edit_manifest(root, function(m) {
    m$manifest_version <- 2L
    m
  })), "manifest_version")
  root <- local_discharge_tree()
  expect_error(wet_catalog(edit_manifest(root, function(m) {
    m$parts[[2]]$key <- m$parts[[1]]$key
    m
  })), "twice")
  expect_error(wet_catalog(file.path(tempdir(), "absent.json")), "no manifest")
})

test_that("the writer refuses a tree it cannot describe", {
  root <- local_discharge_tree()
  srcs <- discharge_fixture_sources()
  w <- function(...) {
    # replaced, not merged: modifyList() would merge a shorter `sources` into the default
    args <- list(root = root, id = "discharge/fwa/v1", drainage = c("100" = "x", SALR = "y"),
                 sources = srcs, provenance = list(), crate_version = "0.0.0")
    args[names(list(...))] <- list(...)
    do.call(wet_manifest_write, args)
  }
  expect_error(w(drainage = c("200" = "x", SALR = "y")), "no drainage label for code 100")
  # a daily part's code is its watershed group, which needs a label too
  expect_error(w(drainage = c("100" = "x")), "no drainage label for code SALR")
  d <- wet_catalog(file.path(root, "manifest.json"))
  d <- d[d$dataset == "discharge/fwa/v1/segment_daily", ]
  expect_identical(unique(c(d$code, d$drainage)), c("SALR", "Salmon River"))
  expect_identical(d$rows, c(730, 730))
  expect_error(w(sources = srcs[1]), "describe each source")
  expect_error(w(id = "discharge/fwa"), "tree ID")
  file.create(file.path(root, "segment_monthly", "stray.parquet"))
  expect_error(w(), "not a part key")
})

test_that("verify passes a matching tree and names what differs", {
  root <- local_discharge_tree()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  expect_true(all(wet_catalog_verify(cat)$ok))
  cat$md5[1] <- strrep("0", 32)
  cat$bytes[2] <- 1
  unlink(cat$href[3])
  expect_identical(wet_catalog_verify(cat)$reason, c("md5 differs", "size differs", "missing", "", ""))
})

test_that("verify reads a URL part's size and ETag from an anonymous HEAD", {
  cat <- wet_catalog(shipped_manifest())[1:2, ]
  cat$href <- paste0("https://example.org/", cat$key)
  heads <- list(
    sprintf('HTTP/1.1 200 OK\r\nContent-Length: %.0f\r\nETag: "%s"\r\n\r\n', cat$bytes[1], cat$md5[1]),
    sprintf('HTTP/1.1 200 OK\r\nContent-Length: %.0f\r\nETag: "%s-3"\r\n\r\n', cat$bytes[2], cat$md5[2])
  )
  i <- 0L
  local_mocked_bindings(curl_fetch_memory = function(url, handle, ...) {
    i <<- i + 1L
    list(status_code = 200L, headers = charToRaw(heads[[i]]))
  }, .package = "curl")
  v <- wet_catalog_verify(cat)
  expect_identical(v$ok, c(TRUE, FALSE))
  expect_match(v$reason[2], "is not the md5")
})

test_that("the digest names the parts and their bytes, not their order", {
  cat <- wet_catalog(shipped_manifest())
  d <- wet_catalog_digest(cat)
  expect_match(d, "^[0-9a-f]{32}$")
  expect_identical(wet_catalog_digest(cat[rev(seq_len(nrow(cat))), ]), d)
  # the lines it hashes, so the value is pinned to its definition
  f <- withr::local_tempfile()
  writeBin(charToRaw(paste0(sort(paste(cat$key, cat$md5), method = "radix"), "\n", collapse = "")), f)
  expect_identical(d, unname(tools::md5sum(f)))
  other <- cat
  other$md5[2] <- sprintf("%032d", 0)
  expect_false(wet_catalog_digest(other) == d)
  other <- cat
  other$key[2] <- sub("part-", "part-x", other$key[2])
  expect_false(wet_catalog_digest(other) == d)
  expect_false(wet_catalog_digest(cat[-1, ]) == d)
})

test_that("a manifest without a fit or receipt still reads, with neither attribute (#161)", {
  root <- local_discharge_tree()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  expect_null(attr(cat, "receipt"))
  expect_null(attr(cat, "fit"))
  expect_identical(wet_catalog_files(cat)$key, cat$key)
})

test_that("the fit and receipt are listed beside the parts, verified, and leave the parts' digest (#160, #161)", {
  base <- wet_catalog(file.path(local_discharge_tree(), "manifest.json"))
  root <- local_discharge_tree_fit()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  # the fit's parquet is not a part, and the parts' digest is the build without a fit's
  expect_identical(cat$key, base$key)
  expect_identical(wet_catalog_digest(cat), wet_catalog_digest(base))
  fit <- attr(cat, "fit")
  expect_identical(fit$release, "fixture")
  expect_identical(fit$files$role, c("fits", "sample"))
  expect_identical(fit$files$key, c("fit/fits.rds", "fit/sample/part-SALR.parquet"))
  rc <- attr(cat, "receipt")
  expect_identical(rc$key, "receipt.json")
  expect_match(rc$recipe_id, "^[0-9a-f]{64}$")
  files <- wet_catalog_files(cat)
  expect_identical(nrow(files), nrow(cat) + 3L)
  expect_true(all(wet_catalog_verify(files)$ok))
  saveRDS(list(aet = "pt"), file.path(root, "fit", "fits.rds"))
  v <- wet_catalog_verify(files)
  expect_identical(v$key[!v$ok], "fit/fits.rds")
  # an older reader's field set is all still there
  m <- jsonlite::read_json(file.path(root, "manifest.json"))
  expect_identical(m$manifest_version, 1L)
  expect_true(all(c("id", "built", "provenance", "sources", "datasets", "parts") %in% names(m)))
})

test_that("the receipt is crate's, names every part and fit file, and a rebuild compares identical (#161)", {
  root <- local_discharge_tree_fit()
  cat <- wet_catalog(file.path(root, "manifest.json"))
  r <- crate::crt_receipt_read(file.path(root, "receipt.json"))
  expect_identical(r$recipe$recipe_id, attr(cat, "receipt")$recipe_id)
  expect_identical(r$output$name, "discharge/fwa/v1")
  expect_setequal(names(r$result$parts), wet_catalog_files(cat)$key[-nrow(wet_catalog_files(cat))])
  expect_identical(r$result$summary$rows_segment_daily, 1460L)
  expect_null(r$context$host)
  # the same tree written again: the same recipe and the same bytes
  again <- file.path(withr::local_tempdir(), "receipt.json")
  file.copy(file.path(root, "receipt.json"), again)
  wet_receipt_write(root, "discharge/fwa/v1", strrep("a", 40), "fixture", discharge_fixture_inputs(),
                    list(crate_version = "0.0.0"), wet_catalog_files(cat)$key[-nrow(wet_catalog_files(cat))],
                    built = as.POSIXct("2026-10-12 00:00:00", tz = "UTC"))
  expect_identical(crate::crt_receipt_compare(again, file.path(root, "receipt.json"))$verdict, "identical")
  # another input is another recipe
  inp <- discharge_fixture_inputs()
  inp$province_run <- "other"
  wet_receipt_write(root, "discharge/fwa/v1", strrep("a", 40), "fixture", inp, list(crate_version = "0.0.0"),
                    wet_catalog_files(cat)$key[-nrow(wet_catalog_files(cat))])
  expect_identical(crate::crt_receipt_compare(again, file.path(root, "receipt.json"))$verdict, "different")
  # an input the declaration does not name is refused
  inp$extra <- "x"
  expect_error(wet_receipt_write(root, "discharge/fwa/v1", strrep("a", 40), "fixture", inp,
                                 list(crate_version = "0.0.0"), "fit/fits.rds"))
})

test_that("a manifest's receipt and fit entries are checked (#160, #161)", {
  root <- local_discharge_tree_fit()
  f <- file.path(root, "manifest.json")
  bad <- function(edit) {
    m <- jsonlite::read_json(f)
    m <- edit(m)
    g <- file.path(withr::local_tempdir(.local_envir = parent.frame()), "manifest.json")
    jsonlite::write_json(m, g, auto_unbox = TRUE, digits = NA)
    g
  }
  expect_error(wet_catalog(bad(function(m) {
    m$receipt$recipe_id <- "x"
    m
  })), "recipe_id")
  expect_error(wet_catalog(bad(function(m) {
    m$receipt$key <- "../receipt.json"
    m
  })), "not a receipt key")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$files[[1]]$key <- "fits.rds"
    m
  })), "not a fit key")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$files[[1]]$key <- "fit/../x"
    m
  })), "not a fit key")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$files[[1]]$md5 <- "x"
    m
  })), "malformed")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$release <- NULL
    m
  })), "release")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$province_run <- "../../x"
    m
  })), "malformed")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$citation <- NULL
    m
  })), "citation")
  expect_error(wet_catalog(bad(function(m) {
    m$fit$files[[2]]$key <- m$fit$files[[1]]$key
    m
  })), "twice")
})

test_that("the bundled air temperature tree reads as a catalog of its two datasets (#216)", {
  cat <- wet_catalog(system.file("air", "manifest.json", package = "wet"))
  expect_identical(attr(cat, "id"), "air_temperature/fwa/v1")
  expect_setequal(unique(cat$dataset), c("air_temperature/fwa/v1/segment_cell", "air_temperature/fwa/v1/cell_daily"))
  expect_setequal(cat$code, c("AAAA", "BBBB", "2002"))
  expect_identical(unique(cat$forcing), "ERA5-Land")
  expect_identical(unique(cat$source), "cd_daily")
  expect_true(all(wet_catalog_verify(cat)$ok))
})

# the three published trees by name (#363)
tree_urls <- function() {
  c(discharge = wet_catalog_url, air_temperature = wet_air_catalog_url, catchment = wet_traits_catalog_url)
}
tree_opts <- c(discharge = "wet.catalog_url", air_temperature = "wet.air_catalog_url",
               catchment = "wet.traits_catalog_url")
# a served manifest: the shipped one under another tree's ID
served <- function(id) {
  m <- jsonlite::read_json(shipped_manifest())
  m$id <- id
  charToRaw(jsonlite::toJSON(m, auto_unbox = TRUE, digits = NA, null = "null"))
}
local_no_tree_options <- function(env = parent.frame()) {
  withr::local_options(list(wet.catalog_url = NULL, wet.air_catalog_url = NULL, wet.traits_catalog_url = NULL),
                       .local_envir = env)
}

test_that("a named tree reads its own published manifest (#363)", {
  local_no_tree_options()
  asked <- character()
  local_mocked_bindings(curl_fetch_memory = function(url, ...) {
    asked <<- c(asked, url)
    list(status_code = 200L, content = served(sub("^https://[^/]+/(.*)/manifest\\.json$", "\\1", url)))
  }, .package = "curl")
  for (tree in names(tree_urls())) {
    cat <- wet_catalog(tree = tree)
    expect_identical(attr(cat, "manifest"), tree_urls()[[tree]])
    expect_identical(attr(cat, "id"), paste0(tree, "/fwa/v1"))
  }
  expect_identical(asked, unname(tree_urls()))
})

test_that("a named tree reads its own option first, and only its own (#363)", {
  for (tree in names(tree_opts)) {
    local_no_tree_options()
    f <- withr::local_tempfile(fileext = ".json")
    writeBin(served(paste0(tree, "/fwa/v1")), f)
    withr::local_options(stats::setNames(as.list(rep("https://example.org/not-asked.json", 3)), tree_opts))
    withr::local_options(stats::setNames(list(f), tree_opts[[tree]]))
    expect_identical(attr(wet_catalog(tree = tree), "manifest"), f)
  }
})

test_that("an unknown tree, a tree beside a manifest and another tree's manifest are refused (#363)", {
  local_no_tree_options()
  local_mocked_bindings(curl_fetch_memory = function(url, ...) stop("the network was asked"), .package = "curl")
  for (bad in list("water_temperature", "discharge/fwa/v1", "", NA_character_, 1, character(),
                   c("discharge", "catchment"))) {
    expect_error(wet_catalog(tree = bad), "`tree` must be one of")
  }
  # no partial match: a tree is a name others will write in their code
  expect_error(wet_catalog(tree = "catch"), "`tree` must be one of")
  expect_error(wet_catalog(shipped_manifest(), tree = "discharge"), "not both")
  withr::local_options(wet.traits_catalog_url = shipped_manifest())
  expect_error(wet_catalog(tree = "catchment"), "discharge/fwa/v1, not the catchment tree")
})

test_that("a call that names no tree reads any tree's manifest as before (#363)", {
  local_no_tree_options()
  expect_identical(names(formals(wet_catalog))[1], "manifest")
  air <- system.file("air", "manifest.json", package = "wet")
  expect_identical(attr(wet_catalog(air), "id"), "air_temperature/fwa/v1")
  expect_identical(attr(wet_catalog(air), "manifest"), air)
  withr::local_options(wet.catalog_url = air)
  expect_identical(attr(wet_catalog(), "id"), "air_temperature/fwa/v1")
  asked <- NULL
  withr::local_options(wet.catalog_url = NULL)
  local_mocked_bindings(curl_fetch_memory = function(url, ...) {
    asked <<- url
    list(status_code = 200L, content = served("discharge/fwa/v1"))
  }, .package = "curl")
  expect_identical(attr(wet_catalog(), "manifest"), wet_catalog_url)
  expect_identical(asked, wet_catalog_url)
})

test_that("the readers take their default catalogue by the tree's name (#363)", {
  skip_if_not_installed("duckdb")
  local_no_tree_options()
  local_mocked_bindings(curl_fetch_memory = function(url, ...) stop("the network was asked"), .package = "curl")
  withr::local_options(
    wet.traits_catalog_url = wet_traits_example(file.path(withr::local_tempdir(), "tree")),
    wet.air_catalog_url = system.file("air", "manifest.json", package = "wet")
  )
  expect_identical(wet_segment_traits(1, groups = "AAAA")$trait_status, "own")
  expect_identical(nrow(wet_air_daily(1, "2002-07-01", "2002-07-02", groups = "AAAA")), 2L)
})

test_that("the catalogue checks are exported (#363)", {
  expect_true(all(c("wet_catalog", "wet_catalog_verify", "wet_catalog_digest") %in% getNamespaceExports("wet")))
})

test_that("the scenario tree reads by its name, from its option or its own address (#398)", {
  local_no_tree_options()
  withr::local_options(wet.scenario_catalog_url = NULL)
  asked <- character()
  local_mocked_bindings(curl_fetch_memory = function(url, ...) {
    asked <<- c(asked, url)
    list(status_code = 404L, content = raw())
  }, .package = "curl")
  # not published: the address is asked, and says so
  expect_error(wet_catalog(tree = "discharge_scenario"), "discharge_scenario/fwa/v1/manifest.json: HTTP 404")
  expect_identical(asked, wet_scenario_catalog_url)
  f <- file.path(local_scenario_tree(), "manifest.json")
  withr::local_options(wet.scenario_catalog_url = f)
  cat <- wet_catalog(tree = "discharge_scenario")
  expect_identical(attr(cat, "id"), wet_scenario_id)
  expect_identical(nrow(cat), 6L)
  expect_setequal(cat$scenario, wet_scenario_names)
  expect_true(all(wet_catalog_verify(cat)$ok))
  withr::local_options(wet.scenario_catalog_url = shipped_manifest())
  expect_error(wet_catalog(tree = "discharge_scenario"), "not the discharge_scenario tree")
  expect_length(asked, 1L)
})

test_that("one tree at either of its addresses is one source, and nothing else is (#409)", {
  s3 <- "https://fresh-bc.s3.us-west-2.amazonaws.com/"
  cdn <- "https://fresh-bc.data.a11s.one/"
  ids <- c("discharge/fwa/v1", wet_air_id, wet_traits_id, wet_scenario_id)
  for (id in ids) {
    m <- paste0(id, "/manifest.json")
    at <- paste0(c(s3, cdn), m)
    for (x in at) for (y in at) expect_true(wet_catalog_same(x, y), info = paste(x, y))
    other <- paste0(setdiff(ids, id)[1], "/manifest.json")
    not <- list(paste0(s3, other), paste0(cdn, other), file.path("data/publish", m), m,
                paste0("https://other.s3.us-west-2.amazonaws.com/", m),
                paste0("https://fresh-bc.s3.us-west-2.amazonaws.com.example.org/", m),
                paste0("https://fresh-bc.data.a11s.one.example.org/", m),
                # the dots of the host are dots
                paste0("https://fresh-bcxs3.us-west-2.amazonaws.com/", m),
                paste0("http://fresh-bc.s3.us-west-2.amazonaws.com/", m),
                # the bucket's address inside another
                paste0("https://example.org/?u=", s3, m),
                NULL, NA_character_, NA, 1, character(), at, list(at[1]))
    for (x in at) {
      for (y in not) {
        expect_false(wet_catalog_same(x, y), info = paste(x, deparse(y)))
        expect_false(wet_catalog_same(y, x), info = paste(deparse(y), x))
      }
    }
  }
  # no address is not the same source as no address
  expect_false(wet_catalog_same(NULL, NULL))
  expect_false(wet_catalog_same(NA_character_, NA_character_))
  # a local manifest is itself
  expect_true(wet_catalog_same("data/manifest.json", "data/manifest.json"))
})

test_that("a reader starts at the address that serves the bucket's files, for every tree (#409)", {
  # written out: every other check takes either address, so none would see a default left behind
  expect_identical(
    c(wet_catalog_url, wet_air_catalog_url, wet_traits_catalog_url, wet_scenario_catalog_url),
    paste0("https://fresh-bc.data.a11s.one/",
           c("discharge", "air_temperature", "catchment", "discharge_scenario"), "/fwa/v1/manifest.json")
  )
})

test_that("each tree's option still takes the bucket's own address (#409)", {
  local_no_tree_options()
  withr::local_options(wet.scenario_catalog_url = NULL)
  asked <- character()
  local_mocked_bindings(curl_fetch_memory = function(url, ...) {
    asked <<- c(asked, url)
    list(status_code = 200L, content = served(sub("^https://[^/]+/(.*)/manifest\\.json$", "\\1", url)))
  }, .package = "curl")
  opts <- c(tree_opts, discharge_scenario = "wet.scenario_catalog_url")
  for (tree in names(opts)) {
    at <- paste0("https://fresh-bc.s3.us-west-2.amazonaws.com/", tree, "/fwa/v1/manifest.json")
    withr::local_options(stats::setNames(list(at), opts[[tree]]))
    cat <- wet_catalog(tree = tree)
    expect_identical(attr(cat, "manifest"), at)
    # and the parts are fetched from where the manifest was read
    expect_true(all(startsWith(cat$href, sub("manifest[.]json$", "", at))))
  }
  expect_length(asked, 4L)
})
