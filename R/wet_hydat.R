# The path to a pinned HYDAT release (#46): `<cache_dir>/hydat/<release>/Hydat.sqlite3`.
#
# tidyhydat's own directory holds whatever release download_hydat() last
# fetched, the user's "latest HYDAT", and wet never writes there. A script that
# must give the same numbers on every machine names its release instead and
# reads it from this per-user cache, one copy shared by every checkout.
#
# wet downloads no release (#405). ECCC serves HYDAT from a folder its robots.txt
# asks every script to leave alone, so a person fetches a new release in a
# browser, and the error for a missing one says how. ECCC keeps only its newest
# release: an older one is copied in from the private backup at
# s3://fresh-bc/hydat/<release>/ or any other copy. Every call checks that the file
# is whole by its size and holds the release named; `integrity = TRUE` also has
# SQLite read every page, about half a minute, for the first use of a new file. It
# finds a broken page; a changed value only the backup's md5 would show.
# Internal, because that backup is not reachable outside NGE.
wet_hydat <- function(release, cache_dir = tools::R_user_dir("wet", "cache"), integrity = FALSE) {
  if (!is.character(release) || length(release) != 1L || is.na(release) || !grepl("^[0-9]{8}$", release)) {
    stop("`release` must be one HYDAT release as YYYYMMDD", call. = FALSE)
  }
  f <- file.path(cache_dir, "hydat", release, "Hydat.sqlite3")
  if (!file.exists(f)) wet_hydat_missing(release, f, cache_dir)
  wet_hydat_check(f, release, integrity)
  f
}

# What a person does about a release that is not in the cache. The page is the one
# tidyhydat's own message names; a person opens it, no script does.
wet_hydat_missing <- function(release, f, cache_dir) {
  own <- identical(cache_dir, tools::R_user_dir("wet", "cache"))
  wet_hydat_unavailable(
    "HYDAT ", release, " is not in the cache, and wet does not download it: ECCC asks scripts to leave its ",
    "folder alone.\n",
    "If it is ECCC's newest release, download Hydat_sqlite3_", release, ".zip in a browser from\n",
    "  https://collaboration.cmc.ec.gc.ca/cmc/hydrometrics/www/\n",
    "make the folder\n  ", dirname(f), "\nunzip the download, and put its .sqlite3 file there as\n  ", f, "\n",
    "Then check the new file once, in R (about half a minute):\n",
    "  wet:::wet_hydat(\"", release, "\"", if (!own) paste0(", cache_dir = ", deparse(cache_dir)),
    ", integrity = TRUE)\n",
    "ECCC keeps only its newest release: copy an older one from the backup at s3://fresh-bc/hydat/", release,
    "/ (check its md5), or from any other copy."
  )
}

# A cached file must be whole and hold `release`. SQLite refuses most
# truncated files itself, as "malformed"; the size check covers one it reads.
wet_hydat_check <- function(f, release, integrity = FALSE) {
  got <- tryCatch({
    con <- suppressWarnings(wet_hydat_connect(f))
    on.exit(DBI::dbDisconnect(con), add = TRUE)
    # as doubles: both come back as integers, whose product overflows past 2 GiB
    bytes <- as.numeric(DBI::dbGetQuery(con, "PRAGMA page_count")[[1]]) *
      as.numeric(DBI::dbGetQuery(con, "PRAGMA page_size")[[1]])
    if (!isTRUE(bytes == file.size(f))) stop("its pages make ", bytes, " bytes, the file ", file.size(f))
    if (integrity) {
      qc <- DBI::dbGetQuery(con, "PRAGMA quick_check")[[1]]
      if (!identical(qc, "ok")) stop("quick_check: ", paste(utils::head(qc, 3), collapse = "; "))
    }
    wet_hydat_release(f)
  }, error = function(e) {
    stop(f, " is not a whole HYDAT (", conditionMessage(e), "); copy it again", call. = FALSE)
  })
  if (!identical(got, release)) stop(f, " holds HYDAT ", got, ", not ", release, call. = FALSE)
  invisible(f)
}

# The release cannot be had here, as opposed to a cache holding the wrong file:
# a classed error, so a live test can skip on this and on nothing else.
wet_hydat_unavailable <- function(...) {
  stop(structure(class = c("wet_hydat_unavailable", "error", "condition"),
                 list(message = paste0(...), call = NULL)))
}
