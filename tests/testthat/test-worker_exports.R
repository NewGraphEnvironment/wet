# A function sent to parallel workers reads nothing of the script's own that the script did not send:
# a PSOCK worker gets no global environment, and a missing name stops a run after the old output is
# gone (#374). scripts/ is not shipped to R CMD check, so this runs under devtools::test() only.

# The names a script assigns at its top level and reads in a function it gives to clusterApplyLB(),
# directly or through its own functions, without exporting them
worker_missing <- function(exprs) {
  is_assign <- function(e) is.call(e) && identical(e[[1]], as.name("<-")) && is.name(e[[2]])
  top <- Filter(is_assign, as.list(exprs))
  own <- unique(vapply(top, function(e) as.character(e[[2]]), ""))
  fns <- Filter(function(e) is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function")), top)
  fns <- stats::setNames(lapply(fns, function(e) eval(e[[3]])), vapply(fns, function(e) as.character(e[[2]]), ""))
  sent <- character()
  given <- list()
  walk <- function(e) {
    if (!is.call(e)) return(invisible())
    head <- sub("^parallel::", "", paste(deparse(e[[1]]), collapse = ""))
    if (head == "clusterExport") sent <<- union(sent, eval(e[[3]]))
    if (head == "clusterApplyLB") given[[length(given) + 1L]] <<- e[[4]]
    for (x in as.list(e)) if (!missing(x)) walk(x)
  }
  # calls at the top level alone: a call inside a function sends that function's own frame
  for (e in as.list(exprs)) if (!(is_assign(e) && as.character(e[[2]]) %in% names(fns))) walk(e)
  reads <- function(f, seen = character()) {
    g <- intersect(codetools::findGlobals(f), own)
    for (k in setdiff(intersect(g, names(fns)), seen)) g <- union(g, reads(fns[[k]], c(seen, k)))
    g
  }
  out <- lapply(given, function(f) if (is.name(f)) reads(fns[[as.character(f)]]) else reads(eval(f)))
  list(calls = length(given), missing = setdiff(unlist(out), sent))
}

test_that("each script sends its workers what they read", {
  skip_if_not_installed("codetools")
  d <- test_path("..", "..", "scripts")
  skip_if_not(dir.exists(d), "scripts/ is not in the installed package")
  calls <- c(segment_daily_output.R = 2L, discharge_publish.R = 2L, segment_flow_compare.R = 1L, segment_lut_area.R = 3L)
  for (f in names(calls)) {
    r <- worker_missing(parse(file.path(d, f), keep.source = FALSE))
    expect_identical(r$calls, calls[[f]], info = f)
    # what a worker makes for itself in clusterEvalQ()
    expect_identical(setdiff(r$missing, "duck"), character(), info = f)
  }
  # the export this found missing in review, taken out again
  x <- readLines(file.path(d, "segment_daily_output.R"))
  expect_identical(worker_missing(parse(text = sub('c("build_code", "wd"', 'c("wd"', x, fixed = TRUE)))$missing,
                   "build_code")
})
