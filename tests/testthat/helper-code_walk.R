# The two walks that derive a score's code list from the code itself, for the gauge baseline's
# tb_code_files (test-temp_baseline_lib.R) and the logger pool's tbl_code_files
# (test-temp_baseline_loggers_lib.R). They read the source tree's scripts/ and R/.

# Every scripts/ path a call to source(), sys.source() or tb_take() names as its first argument,
# or that is assigned to `lib`, anywhere in the expressions given.
walk_scripts <- function(ex) {
  out <- character()
  walk <- function(e) {
    if (is.call(e)) {
      f <- e[[1]]
      if (is.name(f) && as.character(f) %in% c("source", "sys.source", "tb_take") && length(e) > 1 &&
            is.character(e[[2]])) {
        out <<- c(out, e[[2]])
      }
      if (is.name(f) && as.character(f) %in% c("<-", "=") && identical(e[[2]], as.name("lib")) &&
            is.character(e[[3]])) {
        out <<- c(out, e[[3]])
      }
      args <- as.list(e)[-1]
      for (i in seq_along(args)) if (!identical(args[[i]], quote(expr = ))) walk(args[[i]])
    } else if (is.expression(e) || is.list(e) || is.pairlist(e)) {
      for (i in seq_along(e)) if (!identical(e[[i]], quote(expr = ))) walk(e[[i]])
    }
  }
  walk(ex)
  unique(grep("^scripts/", out, value = TRUE))
}

# Where each object of the package is defined: every top-level assignment in R/, read from the
# files, so a constant counts as much as a function and no source reference is needed. A named
# vector, object to file name.
walk_wet_files <- function(root) {
  defs <- do.call(rbind, lapply(list.files(file.path(root, "R"), "[.]R$", full.names = TRUE), function(f) {
    ex <- parse(f, keep.source = FALSE)
    nm <- unlist(lapply(ex, function(e) {
      if (is.call(e) && (identical(e[[1]], as.name("<-")) || identical(e[[1]], as.name("="))) && is.name(e[[2]])) {
        as.character(e[[2]])
      }
    }))
    if (length(nm)) data.frame(name = nm, file = basename(f))
  }))
  if (anyDuplicated(defs$name)) stop("an object of the package is defined twice")
  stats::setNames(defs$file, defs$name)
}

# Every object of the package the objects in `entry` reach, themselves included.
walk_wet <- function(entry, file_of) {
  find_globals <- utils::getFromNamespace("findGlobals", "codetools")
  ns <- asNamespace("wet")
  reached <- character()
  todo <- entry
  while (length(todo)) {
    n <- todo[1]
    todo <- todo[-1]
    if (n %in% reached) next
    reached <- c(reached, n)
    obj <- get(n, ns)
    if (is.function(obj)) todo <- c(todo, intersect(find_globals(obj, merge = TRUE), names(file_of)))
  }
  reached
}
