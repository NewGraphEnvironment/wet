# The walks that derive a code list from the code itself, for the gauge baseline's tb_code_files
# (test-temp_baseline_lib.R), the logger pool's tbl_code_files (test-temp_baseline_loggers_lib.R)
# and the segment tables' code (test-publish_own.R). They read the source tree's scripts/ and R/.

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

# What an expression uses: `names`, every name in it, a function's default arguments included
# (all.names() leaves those out), and every string, since a function can be called by its name in
# quotes; `files`, the scripts it loads and the other files under scripts/ it names.
#
# A loader, one of `walk_loaders`, is followed in one form: called, its file written out as one
# string. Any other mention of one stops the walk (its file in a variable, the loader handed to
# another function or given another name, code parsed from text or evaluated), since what it loads
# cannot be read from the code. `x$source`, an argument called `source` and the string "source" are
# not mentions; a variable called `source` is, and stops the walk for want of a way to tell.
walk_loaders <- c("source", "sys.source", "tb_take", "parse", "eval", "evalq")
walk_uses <- function(ex, where) {
  nms <- files <- character()
  refuse <- function(e) {
    stop(where, " loads code in a way the trace cannot follow, or has a variable named for a loader: ",
         paste(deparse(e), collapse = " "), call. = FALSE)
  }
  bare <- function(x) sub("^([.]/)+", "", x)
  data_file <- function(x) grep("^scripts/[^ ]+$", grep("[.]R$", bare(x), value = TRUE, invert = TRUE), value = TRUE)
  is_empty <- function(x) identical(x, quote(expr = ))
  walk <- function(e) {
    if (is.name(e)) {
      if (as.character(e) %in% walk_loaders) refuse(e)
      nms <<- c(nms, as.character(e))
    } else if (is.character(e)) {
      nms <<- c(nms, e)
      files <<- c(files, data_file(e))
    } else if (is.call(e)) {
      f <- e[[1]]
      if (is.call(f) && as.character(f[[1]])[1] %in% c("::", ":::")) f <- f[[3]]  # as in base::source()
      f <- if (is.name(f) || is.character(f)) as.character(f) else ""
      args <- as.list(e)[-1]
      if (f %in% c("$", "@")) return(walk(e[[2]]))
      if (f %in% walk_loaders) {
        at <- if (is.null(names(args))) rep("", length(args)) else names(args)
        file <- if ("file" %in% at) args[["file"]] else if (any(at == "")) args[[which(at == "")[1]]]
        if (f %in% c("eval", "evalq") || !is.character(file) || length(file) != 1L) refuse(e)
        files <<- c(files, bare(file))
        e <- as.call(c(quote(list), args))  # its other arguments are read below
      } else if (f %in% c("do.call", "match.fun", "get", "get0", "mget", "getFunction", "getExportedValue") &&
                   any(vapply(args, function(a) is.character(a) && any(a %in% walk_loaders), NA))) {
        refuse(e)
      } else if (f == "file.path" && length(args) && is.character(args[[1]]) && bare(args[[1]])[1] == "scripts") {
        if (!all(vapply(args, is.character, NA))) refuse(e)
        files <<- c(files, data_file(do.call(file.path, args)))
      }
      for (i in seq_along(e)) if (!is_empty(e[[i]])) walk(e[[i]])
    } else if (is.expression(e) || is.list(e) || is.pairlist(e)) {
      for (i in seq_along(e)) if (!is_empty(e[[i]])) walk(e[[i]])
    }
  }
  walk(ex)
  list(names = unique(nms), files = unique(files))
}

# Every file the scripts in `entry` run code from or read, as paths below `root`: the scripts they
# source or parse, each in turn, the other files under scripts/ they name, and the R/ files defining
# an object of the package that code reaches. A function a sourced script defines counts only once
# something reached names it, so a library's other functions bring nothing in. Not seen: a function
# whose name is put together at run time, and a script run as a process of its own. `lists` are the
# scripts whose strings are a list of files and not files they read.
walk_reach <- function(entry, root, lists = character()) {
  scripts <- data <- character()
  todo <- entry
  top <- character()     # the names in code that runs when a script is run or sourced
  body <- list()         # the names in each function a script defines
  while (length(todo)) {
    f <- todo[1]
    todo <- todo[-1]
    if (f %in% scripts) next
    scripts <- c(scripts, f)
    ex <- parse(file.path(root, f), keep.source = FALSE)
    uses <- walk_uses(ex, f)
    code <- grepl("[.]R$", uses$files)
    todo <- c(todo, uses$files[code])
    if (!f %in% lists) data <- c(data, uses$files[!code])
    for (e in as.list(ex)) {
      if (is.call(e) && as.character(e[[1]])[1] %in% c("<-", "=") && is.name(e[[2]]) &&
            is.call(e[[3]]) && identical(e[[3]][[1]], as.name("function"))) {
        n <- as.character(e[[2]])
        body[[n]] <- c(body[[n]], walk_uses(e[[3]], f)$names)  # two scripts may each define one of a name
      } else {
        top <- c(top, walk_uses(e, f)$names)
      }
    }
  }
  seen <- character()
  todo <- unique(top)
  while (length(todo)) {
    n <- todo[1]
    todo <- todo[-1]
    if (n %in% seen) next
    seen <- c(seen, n)
    if (n %in% names(body)) todo <- c(todo, setdiff(body[[n]], seen))
  }
  file_of <- walk_wet_files(root)
  c(scripts, unique(data),
    unique(file.path("R", unname(file_of[walk_wet(intersect(seen, names(file_of)), file_of)]))))
}
