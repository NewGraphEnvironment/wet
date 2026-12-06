# Does a refit on the release already shipped ship? (#263, #266) The rule is
# scripts/wb_refit_accept_rule.R, registered before the province run it judges:
# the fit as built is the candidate move 16 judged (R1), the decisions are made
# again on the new run by their own rules (R2), and the later-release margin of
# scripts/wb_fit_accept.R is reported beside them (R3).
#
#   Rscript scripts/wb_refit_accept.R [--run | --changes] <old run dir> <candidates' sample dir>
#
# <old run dir> is the province run the shipped fit was made on (768876badf,
# with its fit_<release>/); the new run is the one complete run under data/wb
# (wb_key_dir()). <candidates' sample dir> is scripts/wb_zone_candidates.R's
# stage-3 cache, <WET_DATA_ROOT>/wb_zone_candidates/sample/<key>/, whose
# w<band>_z<k> and w<band>_zp<k> columns are the shares move 16 scored.
#
#   --run      (after the province run) the run checks of R1 (a) and (b): every
#              sample and upstream file's columns other than z<k> and zp<k>
#              identical() to the old run's, layers.tif, in_bc.tif, lc_ratios.csv
#              and ex_filled_cells.txt holding the same values, each row's z and
#              zp sums within the rule's tolerance of the old run's in every
#              group, the shares within it of move 16's in every group it
#              sampled, and zone_dist.tif identical to move 16's distances (its
#              dist_<key>.tif, two levels above the sample dir), which every
#              group's shares and the map's grid are made from. Prints; writes
#              no tracked report.
#   (none)     (after the refit) the run checks again, R1 (c) from the fit's
#              stored scores (cv_aet-cfu.rds) and the step statistic rebuilt as
#              scripts/wb_zone_candidates.R built it (its cell_adj() and
#              width_adj() taken by parse()), R2 from aet_winner.txt and
#              pooled_test.txt, R3 from both fits' stored scores, and the
#              verdict. Writes data/checks/wb_refit_accept_<release>.txt.
#   --changes  (after the outputs and the segment table) what moved against the
#              old fit: watersheds whose annual runoff changed, the major
#              rivers' ratios beside the old wb_output report's, and segments
#              whose pick moved, by watershed group (fwapg, WET_PG*). Writes
#              data/checks/wb_refit_changes_<release>.txt.
#
# Each mode refuses an uncommitted R/, scripts/, data-raw/ or DESCRIPTION, and
# lists every difference, not the first. It refuses a fit whose scores or AET
# winner are stale: the new fit's by scripts/wb_score_md5.R, the old fit's by
# the same file list with the old fit directory's decision files (the recipe
# finds decision files through wb_key_dir(), which names the new run).

args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args) && args[1] %in% c("--run", "--changes")) sub("^--", "", args[1]) else "accept"
if (mode != "accept") args <- args[-1]
if (length(args) != 2L || !all(dir.exists(args))) {
  stop("usage: Rscript scripts/wb_refit_accept.R [--run | --changes] <old run dir> <candidates' sample dir>")
}
devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
source("scripts/wb_refit_accept_rule.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
# a git call that stops when git fails, so a failed read never passes as an empty answer
git <- function(...) {
  out <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE))
  if (!is.null(attr(out, "status"))) stop("git ", paste(c(...), collapse = " "), " failed", call. = FALSE)
  out
}
# untracked files count: load_all() reads an untracked R/*.R too
dirty <- git("status", "--porcelain", "--untracked-files=all", "--", "R", "scripts", "data-raw", "DESCRIPTION")
if (length(dirty)) stop("uncommitted code: ", paste(dirty, collapse = "; "), call. = FALSE)
# the rule as registered: held to its registering commit, as scripts/wb_zone_candidates.R holds its own
rule_commit <- "0d696b2858f0a94735d12d37ba77b62408ae83a9"
rule_reg <- git("show", paste0(rule_commit, ":scripts/wb_refit_accept_rule.R"))
if (!identical(rule_reg, readLines("scripts/wb_refit_accept_rule.R"))) {
  stop("scripts/wb_refit_accept_rule.R is not the rule registered at ", substr(rule_commit, 1, 8),
       ": an amendment made after numbers were seen is recorded apart, with the verdict as registered", call. = FALSE)
}
code_commit <- substr(git("log", "-1", "--format=%H", "--", "R", "scripts", "data-raw", "DESCRIPTION"), 1, 8)
release <- wb_release()
if (!identical(release, rf_release)) stop("the rule is for release ", rf_release, ", not ", release, call. = FALSE)
old_run <- normalizePath(args[1])
cand_dir <- normalizePath(args[2])
new_run <- normalizePath(wb_key_dir())
if (!identical(basename(old_run), rf_old_run)) stop("the old run must be ", rf_old_run, call. = FALSE)
if (identical(old_run, new_run) || identical(basename(new_run), rf_old_run)) {
  stop("the new run under data/wb is the old run", call. = FALSE)
}
old_fit <- file.path(old_run, paste0("fit_", release))
new_fit <- wb_fit_dir(new_run, release)

diffs <- character()
n_other <- 0L  # differences other than the zone shares and their sums
note <- function(..., other = TRUE) {
  diffs <<- c(diffs, paste0(...))
  if (other) n_other <<- n_other + 1L
}
zcols <- function(x) grep("^zp?[0-9]+$", names(x), value = TRUE)
zsum <- function(x, p) {
  k <- grep(paste0("^", p, "[0-9]+$"), names(x), value = TRUE)
  if (length(k)) rowSums(as.matrix(x[k])) else rep(0, nrow(x))
}
# the largest absolute difference of two vectors that must be NA in the same places; NA in other
# places (or other lengths) reads as the largest finite double, so it fails any tolerance
na_diff <- function(x, y) {
  if (length(x) != length(y) || !identical(is.na(x), is.na(y))) return(.Machine$double.xmax)
  if (all(is.na(x))) 0 else max(abs(x - y), na.rm = TRUE)
}

# What move 16 scored, as its tracked report names it at its record's tag ("Caches:" line): the
# distance key, the sample key and how many groups; the sample dir passed must be that cache, whole.
cand_line <- grep("^Caches: ", git("show", paste0("zone-candidates-record:", wb_report("wb_zone_candidates", release))),
                  value = TRUE)
cand_re <- "^Caches: distances ([0-9a-f]{10}) .*samples ([0-9a-f]{10}) over ([0-9]+) watershed groups.*$"
if (length(cand_line) != 1L || !grepl(cand_re, cand_line)) stop("no Caches: line in move 16's report", call. = FALSE)
cand_keys <- list(dist = sub(cand_re, "\\1", cand_line), sample = sub(cand_re, "\\2", cand_line),
                  groups = as.integer(sub(cand_re, "\\3", cand_line)))
if (!identical(basename(cand_dir), cand_keys$sample)) {
  stop(cand_dir, " is not move 16's sample cache ", cand_keys$sample, call. = FALSE)
}

# ---- R1 (a) and (b): the run against the old run and against move 16's shares ----------------
run_checks <- function() {
  stamp("the new run ", basename(new_run), " against ", basename(old_run))
  wb_zone_check(new_run)  # its shares are this tree's band, cap and share code
  max_sum <- 0
  for (d in c("sample", "upstream")) {
    fa <- sort(list.files(file.path(old_run, d)), method = "radix")
    fb <- sort(list.files(file.path(new_run, d)), method = "radix")
    for (f in setdiff(fa, fb)) note(d, "/", f, ": only in the old run")
    for (f in setdiff(fb, fa)) note(d, "/", f, ": only in the new run")
    for (f in intersect(fa, fb)) {
      if (!grepl("[.]rds$", f)) {
        if (!identical(readLines(file.path(old_run, d, f)), readLines(file.path(new_run, d, f)))) {
          note(d, "/", f, ": lines differ")
        }
        next
      }
      a <- readRDS(file.path(old_run, d, f))
      b <- readRDS(file.path(new_run, d, f))
      if (!identical(a$watershed_feature_id, b$watershed_feature_id)) {
        note(d, "/", f, ": rows differ")
        next
      }
      oa <- setdiff(names(a), zcols(a))
      ob <- setdiff(names(b), zcols(b))
      if (!identical(oa, ob)) note(d, "/", f, ": columns other than the zones differ")
      for (k in intersect(oa, ob)) if (!identical(a[[k]], b[[k]])) note(d, "/", f, ": ", k, " differs")
      s <- c(na_diff(zsum(a, "z"), zsum(b, "z")), na_diff(zsum(a, "zp"), zsum(b, "zp")))
      if (any(s > rf_share_tol)) note(d, "/", f, sprintf(": zone sums differ by up to %.3g", max(s)), other = FALSE)
      max_sum <- max(max_sum, s)
    }
  }
  for (f in c("layers.tif", "in_bc.tif")) {
    ra <- terra::rast(file.path(old_run, f))
    rb <- terra::rast(file.path(new_run, f))
    same <- identical(names(ra), names(rb)) && terra::compareGeom(ra, rb, stopOnError = FALSE) &&
      identical(terra::values(ra), terra::values(rb))
    if (!same) note(f, ": names, grid or values differ")
  }
  for (f in c("lc_ratios.csv", "ex_filled_cells.txt")) {
    if (!identical(readLines(file.path(old_run, f)), readLines(file.path(new_run, f)))) note(f, ": lines differ")
  }
  # move 16's shares, by name: w<band>_z<k> against z<k>
  pre <- sprintf("w%02d_", rf_band_km)
  fc <- sort(list.files(cand_dir, "[.]rds$"), method = "radix")
  if (length(fc) != cand_keys[["groups"]]) {
    stop(cand_dir, " holds ", length(fc), " samples, not the ", cand_keys[["groups"]], " move 16's report names",
         call. = FALSE)
  }
  max_share <- 0
  for (f in fc) {
    fn <- file.path(new_run, "sample", f)
    if (!file.exists(fn)) {
      note("move 16's ", f, ": no sample in the new run", other = FALSE)
      max_share <- .Machine$double.xmax
      next
    }
    a <- readRDS(file.path(cand_dir, f))
    b <- readRDS(fn)
    ka <- grep(paste0("^", pre, "zp?[0-9]+$"), names(a), value = TRUE)
    kb <- zcols(b)
    if (!setequal(sub(pre, "", ka, fixed = TRUE), kb)) {
      note("move 16's ", f, ": zone columns differ", other = FALSE)
      max_share <- .Machine$double.xmax
    }
    i <- match(b$watershed_feature_id, a$watershed_feature_id)
    if (anyNA(i) || nrow(a) != nrow(b)) {
      note("move 16's ", f, ": rows differ", other = FALSE)
      max_share <- .Machine$double.xmax
      next
    }
    for (k in intersect(sub(pre, "", ka, fixed = TRUE), kb)) {
      dk <- na_diff(a[[paste0(pre, k)]][i], b[[k]])
      if (dk > rf_share_tol) note("move 16's ", f, sprintf(": %s differs by up to %.3g", k, dk), other = FALSE)
      max_share <- max(max_share, dk)
    }
  }
  # the distances every share is made from, in all groups and the map's grid: move 16's own, which
  # sit beside its samples (<cache>/dist_<key>.tif), layer by layer
  fd <- file.path(dirname(dirname(cand_dir)), sprintf("dist_%s.tif", cand_keys[["dist"]]))
  if (!file.exists(fd)) stop("no ", basename(fd), " beside move 16's samples", call. = FALSE)
  da <- terra::rast(fd)
  db <- terra::rast(file.path(new_run, "zone_dist.tif"))
  dist_same <- identical(names(da), names(db)) && terra::compareGeom(da, db, lyrs = FALSE, stopOnError = FALSE) &&
    all(vapply(names(da), function(k) identical(terra::values(da[[k]]), terra::values(db[[k]])), TRUE))
  if (!dist_same) {
    note("zone_dist.tif: not move 16's distances (", basename(fd), ")", other = FALSE)
    max_share <- .Machine$double.xmax
  }
  no_z_old <- sum(vapply(list.files(file.path(old_run, "sample"), "[.]rds$", full.names = TRUE),
                         function(f) !length(zcols(readRDS(f))), TRUE))
  no_z_new <- sum(vapply(list.files(file.path(new_run, "sample"), "[.]rds$", full.names = TRUE),
                         function(f) !length(zcols(readRDS(f))), TRUE))
  n_groups <- length(list.files(file.path(new_run, "sample"), "[.]rds$"))
  list(max_share = max_share, max_sum = max_sum, n_cand = length(fc), n_groups = n_groups, dist = basename(fd),
       dist_same = dist_same,
       no_z = c(old = no_z_old, new = no_z_new), others = n_other == 0L)
}

if (mode == "run") {
  rc <- run_checks()
  r1 <- rf_r1_run(rc$max_share, rc$max_sum, rc$others)
  cat(sprintf("old run: %s\nnew run: %s\n", old_run, new_run))
  cat(sprintf("groups: %d in the new run, %d sampled by move 16; samples with no zone column: old %d, new %d\n",
              rc$n_groups, rc$n_cand, rc$no_z[["old"]], rc$no_z[["new"]]))
  cat(sprintf("zone_dist.tif identical to move 16's %s: %s\n", rc$dist, if (rc$dist_same) "yes" else "NO"))
  cat(sprintf("largest difference from move 16's %g km shares: %.3g; of a row's zone sums from the old run's: %.3g\n",
              rf_band_km, rc$max_share, rc$max_sum))
  if (length(diffs)) cat(sprintf("DIFFER (%d):\n", length(diffs)), paste0("  ", diffs, "\n"), sep = "")
  cat("R1 (a), (b): ", paste(sprintf("%s %s", names(r1), ifelse(r1, "holds", "FAILS")), collapse = "; "), "\n",
      sep = "")
  quit(status = if (all(r1)) 0 else 1)
}

# ---- what moved against the old fit -------------------------------------------------------------
if (mode == "changes") {
  read_ann <- function(f) {
    y <- as.data.frame(arrow::read_parquet(f, col_select = c("watershed_feature_id", "month", "runoff_mm")))
    y[y$month == 0, c("watershed_feature_id", "runoff_mm")]
  }
  ann <- function(fit) {
    fs <- sort(list.files(file.path(fit, "output"), "[.]parquet$", full.names = TRUE), method = "radix")
    x <- do.call(rbind, lapply(fs, read_ann))
    x[order(x$watershed_feature_id), ]
  }
  a <- ann(old_fit)
  b <- ann(new_fit)
  if (!identical(a$watershed_feature_id, b$watershed_feature_id)) stop("the two outputs hold other watersheds")
  both <- !is.na(a$runoff_mm) & !is.na(b$runoff_mm)
  d <- b$runoff_mm[both] - a$runoff_mm[both]
  moved <- d != 0
  rel <- 100 * d[moved] / a$runoff_mm[both][moved]
  rel <- rel[is.finite(rel)]
  # the major rivers: the old report as the base branch holds it, the new as written
  base <- git("merge-base", "HEAD", "origin/main")
  if (length(base) != 1L || !grepl("^[0-9a-f]{40}$", base)) stop("no merge-base with origin/main", call. = FALSE)
  rep_f <- wb_report("wb_output", release)
  rivers <- function(lines) {
    l <- grep("^[0-9]{2}[A-Z]{2}[0-9]{3} ", lines, value = TRUE)
    f <- strsplit(l, " +")
    stats::setNames(vapply(f, function(x) x[length(x) - 1], ""), vapply(f, `[`, "", 1))
  }
  r_old <- rivers(git("show", paste0(base, ":", rep_f)))
  r_new <- rivers(readLines(rep_f))
  if (!identical(names(r_old), names(r_new))) note("the major rivers differ between the two wb_output reports")
  # segments whose month-0 pick moved
  picks <- function(fit) {
    ds <- arrow::open_dataset(file.path(fit, "segment"))
    x <- as.data.frame(dplyr::collect(dplyr::select(dplyr::filter(ds, month == 0L, pick),
                                                    linear_feature_id, source)))
    x[order(x$linear_feature_id, x$source, method = "radix"), ]
  }
  pa <- picks(old_fit)
  pb <- picks(new_fit)
  if (anyDuplicated(pa$linear_feature_id) || anyDuplicated(pb$linear_feature_id)) stop("a segment has two picks")
  if (!setequal(pa$linear_feature_id, pb$linear_feature_id)) note("the two segment tables pick other segments")
  m <- merge(pa, pb, by = "linear_feature_id", suffixes = c("_old", "_new"))
  mv <- m[m$source_old != m$source_new, ]
  by_group <- data.frame(group = character(), to_balance = integer(), to_routed = integer())
  if (nrow(mv)) {
    conn <- DBI::dbConnect(RPostgres::Postgres(),
                           host = Sys.getenv("WET_PGHOST", "localhost"),
                           port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                           dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                           user = Sys.getenv("WET_PGUSER", "postgres"),
                           password = Sys.getenv("WET_PGPASSWORD", "postgres"),
                           connect_timeout = 10)
    q <- sprintf("SELECT linear_feature_id, watershed_group_code FROM whse_basemapping.fwa_stream_networks_sp
                  WHERE linear_feature_id IN (%s) ORDER BY linear_feature_id",
                 paste(mv$linear_feature_id, collapse = ","))
    g <- DBI::dbGetQuery(conn, q)
    DBI::dbDisconnect(conn)
    mv$group <- g$watershed_group_code[match(mv$linear_feature_id, g$linear_feature_id)]
    if (anyNA(mv$group)) stop("a moved segment has no watershed group in fwapg")
    by_group <- do.call(rbind, lapply(sort(unique(mv$group), method = "radix"), function(x) {
      data.frame(group = x, to_balance = sum(mv$group == x & mv$source_new == "wet_balance"),
                 to_routed = sum(mv$group == x & mv$source_new == "pcic_routed"))
    }))
  }
  con <- file(wb_report("wb_refit_changes", release), "w")
  writeLines(c(
    sprintf("# What the blended refit moved against the shipped fit (#263): HYDAT %s", release), "",
    sprintf("old: province run %s; new: province run %s. Code commit %s.", basename(old_run), basename(new_run),
            code_commit),
    "",
    "## Annual runoff per watershed (output/, month 0)",
    sprintf("watersheds: %d; with a value in both: %d; changed: %d (%.1f %%)", nrow(a), sum(both), sum(moved),
            100 * sum(moved) / sum(both)),
    sprintf("change, mm: median %+.2f, median absolute %.2f, largest absolute %.1f",
            if (any(moved)) stats::median(d[moved]) else 0, if (any(moved)) stats::median(abs(d[moved])) else 0,
            if (any(moved)) max(abs(d[moved])) else 0),
    sprintf("change, %% of the old value: median absolute %.2f, largest absolute %.1f",
            if (length(rel)) stats::median(abs(rel)) else 0, if (length(rel)) max(abs(rel)) else 0),
    "",
    "## Major rivers: modelled over observed mean annual discharge (wb_output reports)",
    sprintf("%-8s %6s %6s", "station", "old", "new"),
    sprintf("%-8s %6s %6s", names(r_new), r_old[names(r_new)], r_new),
    "",
    "## Segments whose month-0 pick moved",
    sprintf("segments picked: old %d, new %d; pick moved: %d (to the balance %d, to routed PCIC %d)", nrow(pa),
            nrow(pb), nrow(mv), sum(mv$source_new == "wet_balance"), sum(mv$source_new == "pcic_routed")),
    if (nrow(by_group)) c(sprintf("%-5s %10s %9s", "group", "to_balance", "to_routed"),
                          sprintf("%-5s %10d %9d", by_group$group, by_group$to_balance, by_group$to_routed)),
    if (length(diffs)) c("", sprintf("DIFFER (%d):", length(diffs)), paste0("  ", diffs))
  ), con)
  close(con)
  message("wrote ", wb_report("wb_refit_changes", release))
  quit(status = if (length(diffs)) 1 else 0)
}

# ---- the refit: R1 (c), R2, R3 and the verdict --------------------------------------------------
rc <- run_checks()
source("scripts/wb_cv_lib.R")  # cal, groups, long(), fixed_variant, score_files, aet_code_md5, score_code_md5
stopifnot(identical(normalizePath(key_dir), new_run))
cv <- readRDS(file.path(new_fit, sprintf("cv_aet-%s.rds", rf_aet)))
if (!identical(cv$code_md5, score_code_md5)) {
  stop("the new fit's ", rf_aet, " scores are not current under its code and decision files: complete its chain",
       call. = FALSE)
}
stopifnot(identical(cv$station_number, cal$station_number), isTRUE(all.equal(cv$obs, cal$obs)))
f_winner <- file.path(new_fit, "aet_winner.txt")
winner <- if (file.exists(f_winner)) readLines(f_winner) else NA_character_
if (!is.na(winner[1]) && !identical(winner[2], score_code_md5)) {
  stop(f_winner, " is stale: rerun scripts/wb_aet_compare.R", call. = FALSE)
}
f_test <- file.path(new_fit, "pooled_test.txt")
if (!file.exists(f_test)) stop("the new fit has no pooled-zone test: run scripts/wb_pooled_test.R", call. = FALSE)
tested <- readLines(f_test)[1]
if (!identical(cv$cv_variant, if (identical(tested, "uninformative")) "nested" else tested)) {
  stop("the new fit was scored with pooled variant ", cv$cv_variant, ", not its test's ", tested, call. = FALSE)
}
# the test's tracked report names this release and outcome, and the AET it ran under (#85, as
# scripts/wb_fit_accept.R reads it)
tr <- readLines(wb_report("wb_pooled_test", release))
hydat <- sprintf("HYDAT release %s-%s-%s", substr(release, 1, 4), substr(release, 5, 6), substr(release, 7, 8))
outcome <- if (identical(tested, "uninformative")) "OUTCOME: nothing fixed" else sprintf("OUTCOME: fixed '%s'", tested)
run_line <- sprintf("fit: province run %s,", basename(new_run))
test_ok <- any(grepl(hydat, tr, fixed = TRUE)) && identical(grep("^OUTCOME: ", tr, value = TRUE), outcome) &&
  any(startsWith(tr, run_line))
if (!test_ok) {
  stop(f_test, " does not match ", wb_report("wb_pooled_test", release), ": the test was not run on this fit",
       call. = FALSE)
}
tested_aet <- sub("^fit: .*, annual AET ([A-Za-z0-9]+)$", "\\1", grep("^fit: ", tr, value = TRUE))
if (identical(winner[1], rf_aet) && !identical(tested_aet, rf_aet)) {
  stop("the pooled-zone test ran under AET ", paste(tested_aet, collapse = " "), ", not ", rf_aet,
       ": rerun it, then rescore", call. = FALSE)
}

# R2 first: R1 (c) is defined under cfu with the variant `none`, so on an R2 failure it is not
# evaluated and the decision goes to the owner
r2 <- rf_r2(if (is.na(winner[1])) NA_character_ else winner[1], tested)
r1 <- rf_r1_run(rc$max_share, rc$max_sum, rc$others)
fits_old <- readRDS(file.path(old_fit, "fits.rds"))
# the old fit, current under the scoring code and the old fit directory's decision files
old_dec <- file.path(old_fit, c("pooled_variant.txt", "aet_decision.txt"))
old_dec <- old_dec[file.exists(old_dec)]
old_md5 <- if (length(old_dec)) wet_md5_text(unname(tools::md5sum(c(score_files, old_dec)))) else aet_code_md5
cv_old <- readRDS(file.path(old_fit, sprintf("cv_aet-%s.rds", fits_old$aet)))
w_old <- readLines(file.path(old_fit, "aet_winner.txt"))
old_current <- identical(fits_old$code_md5, old_md5) && identical(cv_old$code_md5, old_md5) &&
  identical(w_old[1:2], c(fits_old$aet, old_md5))
if (!old_current) {
  stop("the old fit is not current under the scoring code and its own decision files", call. = FALSE)
}

if (all(r2)) {
  fits <- readRDS(file.path(new_fit, "fits.rds"))
  fits_ok <- identical(fits$code_md5, score_code_md5) && identical(fits$aet, rf_aet) &&
    identical(fits$pooled_variant, rf_pooled)
  if (!fits_ok) {
    stop("fits.rds is not the current fit under ", rf_aet, " and `", rf_pooled, "`: rerun scripts/wb_validate.R ",
         rf_aet, call. = FALSE)
  }

  # R1 (c): the held-out scores as scripts/wb_zone_candidates.R scores them
  pick_v <- function(v, g, val) v$summary[v$summary$group == g & v$summary$value == val, ]
  v <- wet_flow_validate(long(cal, cv$cv_ann, matrix(NA_real_, nrow(cal), 12)), groups)
  s_small <- pick_v(v, "area_class", "<100 km2")
  score <- c(hw = pick_v(v, "nesting", "headwater")$mae_pct, nes = pick_v(v, "nesting", "nested")$mae_pct,
             small = s_small$mae_pct, small_med = s_small$median_err_pct)

  # the step statistic, by the candidates' own cell_adj() and width_adj(), taken by parse()
  # (the pairs from the candidates' lib, the statistic from their rule)
  source("scripts/wb_zone_candidates_lib.R")
  source("scripts/wb_zone_candidates_rule.R")
  take <- function(file, targets) {
    ex <- as.list(parse(file, keep.source = FALSE))
    for (t in targets) {
      hit <- Filter(function(e) is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(t)), ex)
      if (length(hit) != 1L) stop(file, " holds ", length(hit), " assignments to ", t, call. = FALSE)
      eval(hit[[1]], globalenv())
    }
  }
  take("scripts/wb_zone_candidates.R", c("cell_adj", "width_adj"))
  # the step statistic's four functions as move 16 ran them: each definition, parsed, equals its
  # copy at tag zone-candidates-record
  def_of <- function(lines, t) {
    ex <- as.list(parse(text = lines, keep.source = FALSE))
    hit <- Filter(function(e) is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(t)), ex)
    if (length(hit) != 1L) stop(length(hit), " assignments to ", t, call. = FALSE)
    deparse(hit[[1]])
  }
  held <- c(cell_adj = "scripts/wb_zone_candidates.R", width_adj = "scripts/wb_zone_candidates.R",
            zc_step_pairs = "scripts/wb_zone_candidates_lib.R", zc_step_stat = "scripts/wb_zone_candidates_rule.R")
  for (t in names(held)) {
    at_tag <- git("show", paste0("zone-candidates-record:", held[[t]]))
    if (!identical(def_of(at_tag, t), def_of(readLines(held[[t]]), t))) {
      stop(t, " in ", held[[t]], " is not move 16's (tag zone-candidates-record)", call. = FALSE)
    }
  }
  lay <- terra::rast(file.path(new_run, "layers.tif"))
  dist <- terra::rast(file.path(new_run, "zone_dist.tif"))
  stopifnot(terra::compareGeom(lay, dist))
  zone_codes <- as.integer(sub("^d", "", names(dist)))
  zone_m <- terra::as.matrix(lay[["zone"]], wide = TRUE)
  p_m <- terra::as.matrix(lay[["p_yr"]], wide = TRUE)
  ship_m <- matrix(cell_adj(as.vector(zone_m), as.vector(p_m), fits_old$wb$coef), nrow(zone_m))
  pr <- zc_step_pairs(zone_m, ship_m)
  step_ship <- zc_step_stat(ship_m[pr$pairs[, "a"]], ship_m[pr$pairs[, "b"]])
  adj_m <- width_adj(rf_band_km, fits$wb$coef)
  score[["step"]] <- zc_step_stat(adj_m[pr$pairs[, "a"]], adj_m[pr$pairs[, "b"]])
  arm <- if (is.null(fits$gate_arm)) NA_character_ else fits$gate_arm
  r1 <- c(r1, rf_r1_scores(score, arm))

  # R3, reported: each fit as it ships, on the headwater gauges of both
  as_ships <- function(f, x) {
    e <- (if (isTRUE(f$keep_adjust)) x$cv_v else x$raw_v)$stations
    data.frame(station_number = x$station_number, nesting = x$nesting,
               err = e$err_pct[match(x$station_number, e$station_number)])
  }
  so <- as_ships(fits_old, cv_old)
  sn <- as_ships(fits, cv)
  common <- intersect(so$station_number[so$nesting == "headwater" & !is.na(so$err)],
                      sn$station_number[sn$nesting == "headwater" & !is.na(sn$err)])
  stopifnot(length(common) > 0)
  mae_of <- function(x) mean(abs(x$err[match(common, x$station_number)]))
  m_old <- mae_of(so)
  m_new <- mae_of(sn)
}
verdict <- rf_verdict(r1, r2)

holds <- function(x) paste(sprintf("%s %s", names(x), ifelse(x, "holds", "FAILS")), collapse = "; ")
con <- file(wb_report("wb_refit_accept", release), "w")
writeLines(c(
  sprintf("# Does the blended refit on HYDAT %s ship in place of the shipped fit? (#263)", release), "",
  sprintf("Rule: scripts/wb_refit_accept_rule.R as registered at %s. Code commit %s.", substr(rule_commit, 1, 8),
          code_commit),
  sprintf("old: province run %s, AET %s, pooled variant %s, scoring md5 %s", basename(old_run), fits_old$aet,
          fits_old$pooled_variant, old_md5),
  sprintf("new: province run %s, AET winner %s, pooled-zone test %s, scoring md5 %s", basename(new_run),
          if (is.na(winner[1])) "none" else winner[1], tested, score_code_md5),
  "",
  "## R1 (a), (b): the run",
  sprintf("groups: %d in the new run, %d sampled by move 16 (%s); samples with no zone column: old %d, new %d",
          rc$n_groups, rc$n_cand, basename(cand_dir), rc$no_z[["old"]], rc$no_z[["new"]]),
  sprintf("zone_dist.tif identical to move 16's %s: %s", rc$dist, if (rc$dist_same) "yes" else "NO"),
  sprintf("largest difference from move 16's %g km shares: %.3g (tolerance %g)", rf_band_km, rc$max_share,
          rf_share_tol),
  sprintf("largest difference of a row's zone sums (z, zp) from the old run's: %.3g (tolerance %g)", rc$max_sum,
          rf_share_tol),
  sprintf("every other value of the run identical to the old run's: %s", if (rc$others) "yes" else "NO"),
  if (length(diffs)) c(sprintf("DIFFER (%d):", length(diffs)), paste0("  ", diffs)),
  "",
  sprintf("## R1 (c): the refit's held-out scores (cv_aet-%s.rds) against the candidates' %g km line", rf_aet,
          rf_band_km),
  if (all(r2)) {
    c(sprintf("%-10s %9s %9s", "", "refit", "move 16"),
      sprintf("%-10s %9s %9s", names(rf_reference), rf_print(score)[names(rf_reference)], rf_reference),
      sprintf("%-10s %9s %9s", "gate arm", arm, rf_reference_arm),
      sprintf("shipped fit's step statistic on the same pairs: %.2f mm (%d pairs)", step_ship, nrow(pr$pairs)))
  } else {
    "not evaluated: R2 fails, and R1 (c) is defined under cfu with the pooled variant `none`"
  },
  "",
  "## R2: the decisions on the new run",
  sprintf("AET comparison: %s (rule: %s)", if (is.na(winner[1])) "no winner (DECISION TO USER)" else winner[1],
          rf_aet),
  sprintf("pooled-zone test: %s (rule: %s)", tested, rf_pooled),
  "",
  if (all(r2)) {
    c(sprintf("## R3, reported: each fit as it ships, headwater gauges in both (%d)", length(common)),
      sprintf("MAE %%: old %.2f, new %.2f (%+.2f); within the later-release margin of %.1f point: %s", m_old, m_new,
              m_new - m_old, rf_margin_pts, if (rf_r3(m_old, m_new)) "yes" else "no"))
  } else {
    "## R3: not evaluated (R2 fails)"
  },
  "",
  paste("R1:", holds(r1)),
  paste("R2:", holds(r2)),
  paste("VERDICT:", verdict)
), con)
close(con)
message("refit ", basename(new_run), ": ", verdict)
