# The functions scripts/runoff_products_compare.R reads GEOGLOWS with (#244, #299),
# taken from the script by parse(), so nothing of the script runs. scripts/ is not
# shipped, so these run under devtools::test() only.
take <- function(file, names, env = new.env()) {
  path <- testthat::test_path("..", "..", "scripts", file)
  testthat::skip_if_not(file.exists(path), "scripts/ is not in the installed package")
  for (e in parse(path)) {
    if (is.call(e) && identical(e[[1]], as.name("<-")) && is.name(e[[2]]) && as.character(e[[2]]) %in% names) {
      eval(e, env)
    }
  }
  testthat::expect_true(all(names %in% ls(env)))
  env
}
compare_fns <- c("md5", "xwalk_text", "gauges_text", "chunk_digest", "report_value", "hold_md5", "hold_crosswalk",
                 "decode", "q_keys", "read_q")
table1 <- function() {
  data.frame(station_number = c("08AA001", "08AA002", "08AA003"), area_km2 = c(100 / 3, 250, 12.5),
             lon = c(-125.1, -126.2, -127.3), lat = c(54.1, 55.2, 56.3),
             status = c("matched", "no eligible reach", "no candidate"), river_id = c(820000001, NA, NA),
             area_reach_km2 = c(34, NA, NA), ratio = c(1.02, 0.8, NA), dist_m = c(12.25, 900, NA),
             unit = c("820", NA, NA))
}
gauges1 <- function() table1()[c("station_number", "area_km2", "lon", "lat")]

test_that("the copies of the crosswalk script's canonical text and chunk digest agree with it", {
  a <- take("runoff_products_compare.R", compare_fns)
  b <- take("geoglows_crosswalk.R", c("md5", "xwalk_text", "chunk_digest"))
  expect_identical(a$xwalk_text(table1()), b$xwalk_text(table1()))
  d <- withr::local_tempdir()
  keys <- paste0("store.zarr/river_id/", c(10, 2, 0))
  dir.create(file.path(d, "store.zarr", "river_id"), recursive = TRUE)
  for (k in keys) writeLines(k, file.path(d, k))
  a$mirror <- b$mirror <- d
  expect_identical(a$chunk_digest(keys), b$chunk_digest(rev(keys)))
  # the crosswalk makes its gauges' text inline
  b$g <- gauges1()
  take("geoglows_crosswalk.R", "gauges_text", b)
  expect_identical(a$gauges_text(gauges1()), b$gauges_text)
})

test_that("the crosswalk table is held to its report and to the fit's gauges", {
  e <- take("runoff_products_compare.R", compare_fns)
  xw <- table1()
  text_md5 <- wet:::wet_md5_text(e$xwalk_text(xw))
  g_md5 <- substr(wet:::wet_md5_text(e$gauges_text(xw)), 1, 8)
  expect_true(e$hold_crosswalk(xw, text_md5, g_md5, gauges1()))
  expect_error(e$hold_crosswalk(xw, sub("^.", "x", text_md5), g_md5, gauges1()), "canonical text has md5")
  expect_error(e$hold_crosswalk(xw, text_md5, sub("^.", "x", g_md5), gauges1()), "gauges has md5")
  moved <- xw
  moved$river_id[1] <- 820000002
  expect_error(e$hold_crosswalk(moved, text_md5, g_md5, gauges1()), "canonical text has md5")
  for (col in c("area_km2", "lon", "lat")) {
    now <- gauges1()
    now[[col]][2] <- now[[col]][2] * (1 + 1e-12)
    expect_error(e$hold_crosswalk(xw, text_md5, g_md5, now), "locations are not .*: 08AA002$")
  }
  expect_error(e$hold_crosswalk(xw, text_md5, g_md5, gauges1()[-3, ]), "08AA003$")
})

test_that("a value is read from the report's one line, and a missing or repeated line stops", {
  e <- take("runoff_products_compare.R", compare_fns)
  x <- c("  zmetadata    abc1", "  yearly/zmetadata    abc2", "other")
  expect_identical(e$report_value(x, "^  zmetadata +([0-9a-f]+)$"), "abc1")
  expect_error(e$report_value(x, "^  river_id +([0-9a-f]+)$"), "0 lines")
  expect_error(e$report_value(c(x, x), "^  zmetadata +([0-9a-f]+)$"), "2 lines")
  expect_true(e$hold_md5("a", "abc1", "abc1"))
  expect_error(e$hold_md5("a", "abc1", "abc2"), "a has md5 abc1; the crosswalk report prints abc2")
})

test_that("q_keys names every chunk holding the reaches and times, once", {
  e <- take("runoff_products_compare.R", compare_fns)
  z <- list(zs = "s.zarr", chunks = c(85, 5000), sep = ".")
  expect_identical(e$q_keys(z, 41:70, c(4999, 5000, 5001, 1500000)), paste0("s.zarr/Q/0.", c(0, 1, 300)))
  z <- list(zs = "s.zarr", chunks = c(10, 50), sep = "/")
  expect_setequal(e$q_keys(z, 5:14, c(0, 120)), paste0("s.zarr/Q/", c("0/0", "1/0", "0/2", "1/2")))
})

test_that("decode reads the window asked for, and a chunk that does not decompress stops it", {
  skip_if(Sys.which("gdalmdimtranslate") == "", "gdalmdimtranslate is not installed")
  e <- take("runoff_products_compare.R", compare_fns)
  d <- withr::local_tempdir()
  q <- matrix(as.numeric(1:(120 * 300)), 120, 300)   # reach x time
  dims <- list(ncdf4::ncdim_def("river_id", "", 1:120, create_dimvar = FALSE),
               ncdf4::ncdim_def("time", "", 1:300, create_dimvar = FALSE))
  v <- ncdf4::ncvar_def("Q", "", dims, prec = "float", missval = NULL)
  nc <- ncdf4::nc_create(file.path(d, "q.nc"), v, force_v4 = TRUE)
  ncdf4::ncvar_put(nc, v, q)
  ncdf4::nc_close(nc)
  # chunks and compressor as the daily store's Q: blosc zstd, shuffle -1
  out <- suppressWarnings(system2("gdalmdimtranslate", c(
    "-of", "Zarr", "-co", "FORMAT=ZARR_V2", "-co", "ARRAY:COMPRESS=BLOSC", "-co", "ARRAY:BLOSC_CNAME=zstd",
    "-co", "ARRAY:BLOCKSIZE=200,50", file.path(d, "q.nc"), file.path(d, "s.zarr")), stdout = TRUE, stderr = TRUE))
  skip_if_not(file.exists(file.path(d, "s.zarr", "Q", "0.2")), paste("no Zarr writer:", paste(out, collapse = " ")))
  for (f in file.path(d, "s.zarr", c("Q/.zarray", ".zmetadata"))) {
    writeLines(sub("\"shuffle\":1", "\"shuffle\":-1", readLines(f, warn = FALSE)), f)
  }
  e$mirror <- d
  z <- list(zs = "s.zarr", chunks = c(200, 50), sep = ".")
  expect_identical(e$read_q(z, 20:199, 73), q[74, 21:200])
  expect_error(e$decode("s.zarr", "Q", "20:200,73:74", dims = c(1, 99)), "decoded to 1 x 180, not 1 x 99")
  writeBin(as.raw(1:50), file.path(d, "s.zarr", "Q", "0.2"))
  expect_error(e$read_q(z, 20:199, 110), "gdalmdimtranslate .*Decompression")
})
