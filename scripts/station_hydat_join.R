# A HYDAT gauge continued by the provincial station at its site (#227, move 26's batch 30): which
# candidate pairs measure the same flow, under the rule registered in
# scripts/station_hydat_join_rule.R before this script existed.
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/station_hydat_join.R
#
# Reads HYDAT at the release (wb_hydat(), wet's cache) and the provincial registry and days of
# wet_bcenv_snapshot from wet's cache through wet:::wet_bcenv_daily(); makes no
# download, so run it on a machine whose wet cache holds that snapshot. Writes
#   inst/extdata/station_sources/hydat_join_<snapshot>.csv (tracked; read by wet_station_daily()
#     and wet_station_list() through wet:::wet_hydat_joins()), one row per candidate pair;
#   data/checks/station_hydat_join_<snapshot>.txt (tracked), each pair's reference, years,
#     ratios and verdict.
# Neither carries a time, so a rerun writes the same bytes. Refuses unless the rule file is its
# registering commit's (and scripts/station_sources_lib.R, whose albers() the rule names) and
# the code it sources and inst/extdata/station_sources/ are committed, and stops on a candidate with no
# provincial day. Rerun it after any rewrite of the provincial registry, the stored provincial
# days (manifest or reader version), the read-time day rules (wet_bcenv_bound, the hours a day
# needs, wet_bcenv_faults) or the regulation status: wet refuses a join table built from others than the package
# holds. Other changes to the code the verdict runs are not recorded in the table.

# An interactive session does not halt on a stop() in code it reads at top level (stdin, or
# lines run one at a time), so none of the refusals below would stop it: this script runs
# only non-interactively, under Rscript. A source()d run halts on stop(), keeping the session.
if (interactive()) {
  if (sys.nframe() > 0L) stop("run scripts/station_hydat_join.R with Rscript, not interactively", call. = FALSE)
  message("run scripts/station_hydat_join.R with Rscript, not interactively")
  quit(save = "no", status = 1)
}
# Refused before load_all() runs anything, as the check below does not hold them: what
# makes load_all() compile (src/, inst/include/, a configure or cleanup
# script) or read translations (inst/po/), and what R reads at startup from the working
# directory before this script starts (?Startup: .Rprofile, .Renviron or an architecture's
# .Renviron.<arch>, and .RData, which the
# R front end restores without --no-restore)
unheld <- c("src", "inst/include", "inst/po", "configure", "configure.win", "cleanup", ".Rprofile", ".Renviron",
            ".RData")
unheld <- c(unheld[file.exists(unheld)], dir(".", "^[.]Renviron[.]", all.files = TRUE, ignore.case = TRUE))  # .Renviron.<arch> first
if (length(unheld)) {
  stop("this check does not hold ", paste(unheld, collapse = ", "), "; run without them", call. = FALSE)
}
# The file R is running must be this tracked script, not a copy of another version, named by
# the literal path (R decodes a path itself: "-" is stdin, "~+~" a space). R's own
# arguments (before the first --args; the rest is the caller's) are held to a closed set
# rather than to R's grammar: the R binary, exactly one --file=, and flags that take no
# value. Any other option is refused (-f, -e, --interactive, and options that read the next
# word as their value, which could swallow --args), whatever it would do.
args <- commandArgs(FALSE)
if ("--args" %in% args) args <- args[seq_len(match("--args", args) - 1L)]
flags <- c("--no-echo", "--no-restore", "--no-restore-data", "--no-restore-history", "--no-save", "--vanilla",
           "--no-site-file", "--no-init-file", "--no-environ", "-q", "--quiet", "--silent", "--slave")
running <- sub("^--file=", "", grep("^--file=", args[-1], value = TRUE))
other <- setdiff(grep("^--file=", args[-1], value = TRUE, invert = TRUE), flags)
if (!identical(running, "scripts/station_hydat_join.R") || length(other) ||
    !identical(unname(tools::md5sum(running)), unname(tools::md5sum("scripts/station_hydat_join.R")))) {
  stop("run scripts/station_hydat_join.R itself with Rscript, from the package root",
       if (length(other)) paste0(" (not with ", paste(other, collapse = " "), ")"), call. = FALSE)
}
# helpers = FALSE: test helpers would be sourced over the package and are not held below
pkgload::load_all(helpers = FALSE, quiet = TRUE)
source("scripts/wb_fit_lib.R")  # wb_release(), wb_hydat()
source("scripts/station_sources_lib.R")  # albers()
source("scripts/station_hydat_join_rule.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S "), ...)
git <- function(...) {
  out <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", out[1], call. = FALSE)
  out
}

# ---- the rule as registered, and a committed tree ------------------------------------------------
rule_commit <- "d09d7c720cfc5ac350d583848f2680679d30f27a"
rule_file <- "scripts/station_hydat_join_rule.R"
# the rule names albers() in the lib as its distance, so both are held to the registering commit
for (f in c(rule_file, "scripts/station_sources_lib.R")) {
  tmp <- tempfile()
  st <- system2("git", c("show", paste0(rule_commit, ":", f)), stdout = tmp, stderr = FALSE)
  if (!identical(st, 0L)) stop("cannot read ", f, " at the rule's registering commit ", rule_commit, call. = FALSE)
  if (!identical(unname(tools::md5sum(tmp)), unname(tools::md5sum(f)))) {
    stop(f, " differs from the rule's registering commit ", substr(rule_commit, 1, 8),
         ": an amendment is dated in the rule file and this commit moves with it", call. = FALSE)
  }
}
# The files this run reads as code, by construction from what pkgload 1.5's load_all() reads
# (DESCRIPTION, NAMESPACE, R/sysdata.rda, data/*.rda and data/*.R, every R/ file
# tools::list_files_with_type() finds; helpers are off, and the rest is refused above) and the
# scripts sourced here. git's view of untracked or ignored files depends on its config, so
# it is not asked. Each must be tracked and unchanged from HEAD, as must the tracked extdata
# the run reads; the outputs may be new.
code <- c("DESCRIPTION", "NAMESPACE", if (file.exists("R/sysdata.rda")) "R/sysdata.rda",
          if (dir.exists("data")) dir("data", "\\.([rR][dD]a(ta)?|[rR])$", full.names = TRUE),
          tools::list_files_with_type("R", "code"), "scripts/wb_fit_lib.R", "scripts/station_sources_lib.R",
          rule_file, "scripts/station_hydat_join.R")
untracked <- setdiff(code, git("ls-files", "--", code))
changed <- git("diff", "--name-only", "HEAD", "--", code, "inst/extdata/station_sources")
if (length(untracked) || length(changed)) {
  stop("commit the code this run reads first:\n", paste(c(untracked, changed), collapse = "\n"), call. = FALSE)
}

release <- wb_release()
hydat <- wb_hydat(release)
snapshot <- wet_bcenv_snapshot
src <- function(f) {
  p <- wet:::wet_station_sources_path(f)
  if (!nzchar(p)) stop("no ", f, " in the package", call. = FALSE)
  p
}
reg_md5 <- unname(tools::md5sum(src(sprintf("bcenv_%s_hydat.csv", snapshot))))
regulation_md5 <- unname(tools::md5sum(src(sprintf("regulation_%s.csv", snapshot))))
days_key <- wet:::wet_bcenv_days_key(snapshot)
read_key <- wet:::wet_bcenv_read_key()
stamp("HYDAT ", release, ", provincial snapshot ", snapshot, " (days ", days_key, "), rule ", substr(rule_commit, 1, 8))

# ---- the candidates ------------------------------------------------------------------------------
prov <- wet:::wet_bcenv_stations(snapshot)
status <- wet:::wet_station_regulation(snapshot)
prov$regulation <- wet:::wet_regulation_of(status, prov$station_number, "bcenv")
sites <- sort(unique(stats::na.omit(prov$hydat_site)), method = "radix")
site_days <- wet:::wet_hydat_daily(hydat, sites)
last <- vapply(split(as.numeric(site_days$date), site_days$station_number), max, 0)
prov$hydat_last <- as.Date(unname(last[prov$hydat_site]), origin = "1970-01-01")
base <- wet_station_select(hydat, hj_baseline_years, min_years = hj_baseline_min_years)
prov$baseline <- prov$hydat_site %in% base$station_number
cand <- hj_candidates(prov)
stamp(nrow(cand), " candidate pairs: ", paste(cand$station_number, "->", cand$hydat_site, collapse = ", "))
# Open decision 1a: the pairs #227 measured, and only those
if (!identical(paste(cand$station_number, cand$hydat_site), c("08JC0002 08JC017", "08NH0001 08NJ168"))) {
  stop("the candidates are not the two pairs #227 measured (08JC0002 -> 08JC017, 08NH0001 -> 08NJ168)", call. = FALSE)
}

# ---- the reference pool: BC HYDAT gauges flagged natural, as wet_station_select() reads them ------
con <- wet:::wet_hydat_connect(hydat)
pool <- DBI::dbGetQuery(con, "
  SELECT DISTINCT s.STATION_NUMBER station_number, s.STATION_NAME station_name, s.LONGITUDE lon, s.LATITUDE lat
  FROM STATIONS s JOIN STN_REGULATION r USING (STATION_NUMBER)
  WHERE r.REGULATED = 0 AND s.PROV_TERR_STATE_LOC = 'BC'
  ORDER BY s.STATION_NUMBER")
DBI::dbDisconnect(con)
pool_xy <- albers(pool$lon, pool$lat)
months_of <- local({
  memo <- list()
  function(s) {
    if (is.null(memo[[s]])) memo[[s]] <<- hj_months(wet:::wet_hydat_daily(hydat, s))
    memo[[s]]
  }
})

# ---- each pair -----------------------------------------------------------------------------------
fmt <- function(x, d = 4) ifelse(is.na(x), "", formatC(x, format = "f", digits = d))
rows <- list()
lines <- character()
for (i in seq_len(nrow(cand))) {
  p <- cand[i, ]
  # the reader itself, not wet_station_daily(), which turns a missing cache into a warning and no rows
  pd <- wet:::wet_bcenv_daily(p$station_number, snapshot)
  if (!nrow(pd)) stop("no provincial day for ", p$station_number, ": a failed read is not a verdict", call. = FALSE)
  prov_m <- hj_months(pd)
  hyd_m <- months_of(p$hydat_site)
  xy <- albers(p$lon, p$lat)
  others <- pool$station_number != p$hydat_site
  cands <- data.frame(station_number = pool$station_number[others],
                      distance_km = sqrt((pool_xy[others, 1] - xy[1, 1])^2 + (pool_xy[others, 2] - xy[1, 2])^2))
  values_of <- function(s) {
    ref_m <- months_of(s)
    if (!nrow(ref_m)) return(NULL)
    hj_era_values(hj_pairs(hyd_m, ref_m), hj_pairs(prov_m, ref_m))
  }
  ref <- hj_reference(cands, values_of)
  v <- hj_verdict(ref)
  stamp(p$station_number, " -> ", p$hydat_site, ": ", if (v$joined) "joined" else "not joined", " (", v$reason, ")")
  ref_last <- if (is.null(ref)) NA else max(months_of(ref$station_number)$year)
  rows[[i]] <- data.frame(
    station_number = p$station_number, hydat_number = p$hydat_site,
    reference = if (is.null(ref)) NA_character_ else ref$station_number,
    reference_km = if (is.null(ref)) "" else fmt(ref$distance_km, 2),
    n_hydat_years = v$n_hydat, n_prov_years = v$n_prov,
    prov_median = fmt(v$prov_median), hydat_min = fmt(v$hydat_min), hydat_max = fmt(v$hydat_max),
    joined = v$joined, reason = v$reason, hydat_last = format(p$hydat_last),
    bcenv_snapshot = snapshot, bcenv_registry_md5 = reg_md5, bcenv_days = days_key,
    bcenv_read = read_key, regulation_md5 = regulation_md5, hydat_release = release, rule_commit = rule_commit)

  era <- function(x) {
    if (is.null(x) || !nrow(x)) return("    (none)")
    sprintf("    %d  %2d months  %s", x$year, x$n_months, fmt(x$value))
  }
  lines <- c(lines, "",
    sprintf("%s (%s) continuing %s", p$station_number, p$name, p$hydat_site),
    sprintf("  HYDAT %s: %s to %s; provincial %s: %s to %s (registry first and last), %s",
            p$hydat_site, min(site_days$date[site_days$station_number == p$hydat_site]), p$hydat_last,
            p$station_number, p$first, p$last, "natural in the shipped status"),
    sprintf("  complete months: HYDAT %d, provincial %d", nrow(hyd_m), nrow(prov_m)))
  if (is.null(ref)) {
    lines <- c(lines, sprintf("  reference: none of %d natural BC gauges spans both eras", nrow(cands)))
  } else {
    nm <- pool$station_name[match(ref$station_number, pool$station_number)]
    lines <- c(lines,
      sprintf("  reference: %s (%s), %s km, the nearest of %d read that spans both eras (HYDAT to %d)",
              ref$station_number, nm, fmt(ref$distance_km, 2), ref$tried, ref_last),
      sprintf("  months compared: %s", paste(month.abb[ref$vals$months], collapse = " ")),
      "  HYDAT years (year, compared months, median ratio):", era(ref$vals$hydat),
      "  provincial years:", era(ref$vals$prov))
  }
  lines <- c(lines,
    sprintf("  provincial median %s; HYDAT range %s to %s", fmt(v$prov_median), fmt(v$hydat_min), fmt(v$hydat_max)),
    sprintf("  verdict: %s (%s)", if (v$joined) "JOINED" else "NOT JOINED", v$reason))
}
tab <- do.call(rbind, rows)

# ---- write ---------------------------------------------------------------------------------------
out_csv <- file.path("inst", "extdata", "station_sources", sprintf("hydat_join_%s.csv", snapshot))
utils::write.csv(tab, out_csv, row.names = FALSE, na = "", fileEncoding = "UTF-8")
report <- c(
  sprintf("A HYDAT gauge continued by the provincial station at its site (#227), snapshot %s", snapshot),
  "",
  sprintf("rule: %s at its registering commit %s", rule_file, rule_commit),
  sprintf("HYDAT %s; provincial snapshot %s, registry md5 %s, days %s, day rules %s; regulation status md5 %s",
          release, snapshot, reg_md5, days_key, read_key, regulation_md5),
  sprintf("candidates: %d of %d provincial stations (natural, at a HYDAT gauge with a %d-%d baseline that stopped before",
          nrow(cand), nrow(prov), min(hj_baseline_years), max(hj_baseline_years)),
  "  the provincial record began); the two pairs #227 measured",
  sprintf("reference pool: %d BC HYDAT gauges flagged natural, nearest first; HYDAT's approved days only, so a",
          nrow(pool)),
  "  provincial year after the reference's last HYDAT year is not counted",
  sprintf("a year counts with %d compared months; each era needs %d counted years", hj_min_months, hj_min_years),
  lines,
  "",
  sprintf("written: %s (%d rows, %d joined)", out_csv, nrow(tab), sum(tab$joined)))
out_txt <- file.path("data", "checks", sprintf("station_hydat_join_%s.txt", snapshot))
writeLines(report, out_txt, useBytes = TRUE)
stamp("wrote ", out_csv, " and ", out_txt)
