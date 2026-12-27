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

# What an expression uses: `names`, every name in it, a function's default arguments and the name
# after `$` included (all.names() leaves the first out), and every string, since a function can be
# called by its name in quotes; `loads`, the scripts it loads; `named`, every path under scripts/ or
# R/ written whole as a string, or joined from strings by file.path(), whatever is done with it.
#
# `loads` are the scripts whose own code is followed: a loader, one of `walk_loaders`, called with
# its file written out as one string. Any other use of one of those names stops the walk (its file
# in a variable, the loader handed on or renamed, code parsed from text or evaluated). `x$source`,
# an argument called `source` and a loader's name in quotes do not; a variable called `source` does,
# for want of a way to tell. A script loaded by a function not in `walk_loaders` is seen only through
# `named`: the file counts, what it goes on to reach does not. With no `loaders`, as for the package's
# own functions, nothing is followed or stopped on, and a script they load is seen through `named`.
walk_loaders <- c("source", "sys.source", "tb_take", "parse", "eval", "evalq")
walk_uses <- function(ex, where, loaders = walk_loaders) {
  nms <- loads <- named <- character()
  refuse <- function(e) {
    stop(where, " loads code in a way the trace cannot follow, or has a variable named for a loader: ",
         paste(deparse(e), collapse = " "), call. = FALSE)
  }
  # scripts//a, ./scripts/a, scripts/./a and scripts/../scripts/a are scripts/a
  bare <- function(x) {
    x <- gsub("/([.]?/)+", "/", sub("^([.]/+)+", "", x))
    while (any(grepl("(^|/)(?![.][.]/)[^/]+/[.][.]/", x, perl = TRUE))) {
      x <- sub("(^|/)(?![.][.]/)[^/]+/[.][.]/", "\\1", x, perl = TRUE)
    }
    x
  }
  paths <- function(x) grep("^(scripts|R)/[^ ]+$", bare(x), value = TRUE)
  is_empty <- function(x) identical(x, quote(expr = ))
  walk <- function(e) {
    if (is.name(e)) {
      if (as.character(e) %in% loaders) refuse(e)
      nms <<- c(nms, as.character(e))
    } else if (is.character(e)) {
      nms <<- c(nms, e)
      named <<- c(named, paths(e))
    } else if (is.call(e)) {
      f <- e[[1]]
      if (is.call(f) && as.character(f[[1]])[1] %in% c("::", ":::")) f <- f[[3]]  # as in base::source()
      f <- if (is.name(f) || is.character(f)) as.character(f) else ""
      args <- as.list(e)[-1]
      if (f %in% c("$", "@")) {
        nms <<- c(nms, all.names(e[[3]]), if (is.character(e[[3]])) e[[3]])
        return(walk(e[[2]]))
      }
      if (f %in% loaders) {
        at <- if (is.null(names(args))) rep("", length(args)) else names(args)
        file <- if ("file" %in% at) args[["file"]] else if (any(at == "")) args[[which(at == "")[1]]]
        if (f %in% c("eval", "evalq") || !is.character(file) || length(file) != 1L) refuse(e)
        loads <<- c(loads, bare(file))
        e <- as.call(c(quote(list), args))  # its other arguments are read below
      } else if (f %in% c("do.call", "match.fun", "get", "get0", "mget", "getFunction", "getExportedValue") &&
                   any(vapply(args, function(a) is.character(a) && any(a %in% loaders), NA))) {
        refuse(e)
      } else if (f == "file.path" && length(args) && all(vapply(args, is.character, NA))) {
        named <<- c(named, paths(do.call(file.path, args)))
      }
      if (f %in% c("<-", "=", "<<-") && is.call(e[[2]])) {  # `f(x) <- v` calls `f<-`()
        nms <<- c(nms, paste0(all.names(e[[2]]), "<-"))
      }
      for (i in seq_along(e)) if (!is_empty(e[[i]])) walk(e[[i]])
    } else if (is.expression(e) || is.list(e) || is.pairlist(e)) {
      for (i in seq_along(e)) if (!is_empty(e[[i]])) walk(e[[i]])
    }
  }
  walk(ex)
  list(names = unique(nms), loads = unique(loads), named = unique(named))
}

# Each top-level object of the package, read from R/ under `root`: the expression it is given and the
# file that defines it.
walk_package <- function(root) {
  out <- list()
  for (f in list.files(file.path(root, "R"), "[.]R$")) {
    for (e in as.list(parse(file.path(root, "R", f), keep.source = FALSE))) {
      if (!is.call(e) || !as.character(e[[1]])[1] %in% c("<-", "=") || !is.name(e[[2]])) next
      out[[as.character(e[[2]])]] <- list(file = file.path("R", f), value = e[[3]])
    }
  }
  out
}

# Every file the scripts in `entry` run code from or name, as paths below `root`: the scripts they
# load, each in turn, the R/ files defining an object of the package that code reaches, directly or
# through another, and the files under scripts/ and R/ whose path any of that code writes whole. A
# function a sourced script defines counts only once something reached names it, so a library's
# other functions bring nothing in. `lists` are the scripts whose strings are a list of files and
# not files they use.
#
# Not seen: a path or a function's name put together at run time (paste0(), a list.files(), a
# file.path() with a variable in it), taken from another directory (after a setwd()) or written in
# another case; a method R picks by class (S3, S4); what code held in a string goes on to use, unless
# a script runs it with a known loader; what a script goes on to use when a function of the package,
# or one not in `walk_loaders`, loads it; an object of the package made otherwise than by
# `name <- value`, and code of R/ that runs as the package loads; and a script run as a process of
# its own.
walk_reach <- function(entry, root, lists = character()) {
  scripts <- named <- character()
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
    todo <- c(todo, uses$loads)
    if (!f %in% lists) named <- c(named, uses$named)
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
  pkg <- walk_package(root)
  reached <- character()
  todo <- intersect(seen, names(pkg))
  while (length(todo)) {
    n <- todo[1]
    todo <- todo[-1]
    if (n %in% reached) next
    reached <- c(reached, n)
    uses <- walk_uses(pkg[[n]]$value, pkg[[n]]$file, loaders = character())
    named <- c(named, uses$named)
    todo <- c(todo, setdiff(intersect(uses$names, names(pkg)), reached))
  }
  unique(c(scripts, named, vapply(pkg[reached], `[[`, "", "file", USE.NAMES = FALSE)))
}
