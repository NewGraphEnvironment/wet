# A function sent to parallel workers finds there only what the script sent, what the workers made or
# sourced for themselves, and the package: a PSOCK worker gets no global environment, and a missing
# name stops a run after the old output is gone (#374). scripts/ is not shipped to R CMD check, so
# this runs under devtools::test() only.
worker_find <- utils::getFromNamespace("findGlobals", "codetools")

# What a file assigns at its top level, and what the files it sources there assign: list(names, fns)
worker_defs <- function(ex, root) {
  is_set <- function(e) is.call(e) && identical(e[[1]], as.name("<-")) && is.name(e[[2]])
  out <- list(names = character(), fns = list())
  for (e in as.list(ex)) {
    if (is_set(e)) {
      n <- as.character(e[[2]])
      out$names <- c(out$names, n)
      if (is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) out$fns[[n]] <- eval(e[[3]])
    }
  }
  for (f in walk_scripts(ex)) {
    d <- worker_defs(parse(file.path(root, f), keep.source = FALSE), root)
    out <- list(names = c(out$names, d$names), fns = utils::modifyList(d$fns, out$fns))
  }
  out
}

# Every call to clusterApplyLB() a script makes, at its top level or in a function of its own or of a
# file it sources, taken in the order it runs: what its worker function reads, through the script's
# functions, that is not yet on the workers, and what a clusterEvalQ() block reads that is not. A
# worker function that reaches an object of the package needs a block that loads it, or `wet:::`.
# list(calls, missing)
worker_missing <- function(ex, root) {
  own <- worker_defs(ex, root)
  pkg <- setdiff(names(walk_wet_files(root)), own$names)
  there <- character()
  calls <- 0L
  missing <- character()
  reads <- function(f, seen = character()) {
    g <- intersect(worker_find(f), c(own$names, pkg))
    for (k in setdiff(intersect(g, names(own$fns)), seen)) {
      seen <- c(seen, k)
      g <- union(g, reads(own$fns[[k]], seen))
    }
    g
  }
  # `local`: the names of the frame a worker function is made in, which goes with it
  walk <- function(e, local = character()) {
    if (!is.call(e)) return(invisible())
    head <- sub("^parallel::", "", paste(deparse(e[[1]]), collapse = ""))
    if (head == "function") return(invisible())
    if (head == "makeCluster") there <<- character()
    if (head == "clusterExport") there <<- union(there, eval(e[[3]]))
    if (head == "clusterEvalQ") {
      block <- as.list(e[[3]])[-1]
      made <- worker_defs(block, root)$names
      f <- eval(call("function", NULL, e[[3]]))
      missing <<- union(missing, setdiff(intersect(all.names(body(f)), own$names), c(there, made)))
      if ("load_all" %in% all.names(body(f))) made <- c(made, pkg)
      there <<- union(there, made)
    }
    if (head == "clusterApplyLB") {
      calls <<- calls + 1L
      f <- e[[4]]
      g <- if (is.name(f)) reads(own$fns[[as.character(f)]]) else setdiff(reads(eval(f)), local)
      missing <<- union(missing, setdiff(g, there))
    }
    if (is.name(e[[1]]) && head %in% names(own$fns)) {
      b <- own$fns[[head]]
      if ("clusterApplyLB" %in% all.names(body(b))) {
        walk(body(b), c(names(formals(b)), codetools_locals(b)))
      }
    }
    a <- as.list(e)[-1]
    for (i in seq_along(a)) if (!identical(a[[i]], quote(expr = ))) walk(a[[i]], local)
  }
  for (e in as.list(ex)) walk(e)
  list(calls = calls, missing = missing)
}
codetools_locals <- function(f) utils::getFromNamespace("findFuncLocals", "codetools")(formals(f), body(f))

test_that("each script's workers have what they read, when they read it", {
  root <- test_path("..", "..")
  skip_if_not(dir.exists(file.path(root, "scripts")), "scripts/ is not in the installed package")
  src <- function(f) readLines(file.path(root, "scripts", f))
  look <- function(x) worker_missing(parse(text = x, keep.source = FALSE), root)
  # the calls at the top level, in verify() each time it is called, and in the libraries' readers
  calls <- c(segment_output.R = 1L, segment_daily_output.R = 3L, discharge_publish.R = 3L,
             segment_flow_compare.R = 4L, segment_lut_area.R = 3L, scenario_output.R = 4L,
             segment_depth.R = 3L, scenario_publish.R = 4L, temp_kriging_recover.R = 4L,
             temp_kriging.R = 3L, temp_retrain_inputs.R = 1L, temp_retrain.R = 4L)
  for (f in names(calls)) {
    r <- look(src(f))
    expect_identical(r$calls, calls[[f]], info = f)
    expect_identical(r$missing, character(), info = f)
  }
  # ways a name can fail to be there, put in: not sent, a library not sourced, sent too late, not
  # sent for the workers' own set-up, and the package not loaded
  planted <- function(f, from, to) {
    x <- src(f)
    i <- grep(from, x, fixed = TRUE)
    stopifnot(length(i) > 0)
    x[i[length(i)]] <- sub(from, to, x[i[length(i)]], fixed = TRUE)
    look(x)$missing
  }
  expect_identical(planted("segment_daily_output.R", 'c("build_code", ', "c("), "build_code")
  expect_true("sfl_ratio" %in% planted("segment_daily_output.R", 'source("scripts/segment_flow_lib.R")', "NULL"))
  expect_true("sfc_sql" %in% planted("segment_lut_area.R", 'source("scripts/segment_flow_check_lib.R")', "NULL"))
  expect_true("sd_read_sample" %in% planted("segment_depth.R", 'source("scripts/segment_depth_lib.R")', "NULL"))
  x <- src("discharge_publish.R")
  x <- sub('"ds_day", "cols_day", ', '"ds_day", ', x, fixed = TRUE)
  x <- sub('c("day_fold", ', 'c("day_fold", "cols_day", ', x, fixed = TRUE)
  expect_identical(look(x)$missing, "cols_day")
  expect_identical(planted("segment_daily_output.R", 'c("build_code", "wd", ', 'c("build_code", '), "wd")
  expect_identical(planted("segment_flow_compare.R", 'c("wd", "rule", ', 'c("wd", '), "rule")
  expect_true("wet_shape_daily" %in% planted("segment_daily_output.R",
                                             "suppressMessages(devtools::load_all(quiet = TRUE))",
                                             "NULL"))
})
