# A HYDAT gauge continued by the provincial station at its site (#227, move 26's batch 30): which
# candidate pairs measure the same flow, under the rule registered in
# scripts/station_hydat_join_rule.R before this script existed.
#
#   WET_HYDAT_RELEASE=20260717 Rscript scripts/station_hydat_join.R
#
# Reads HYDAT at the release (wb_hydat(), wet's cache) and the provincial registry and days of
# wet_bcenv_snapshot from wet's cache through wet_station_daily(sources = "bcenv"); makes no
# download, so run it on a machine whose wet cache holds that snapshot. Writes
#   inst/extdata/station_sources/hydat_join_<snapshot>.csv (tracked; read by wet_station_daily()
#     and wet_station_list() through wet:::wet_hydat_joins()), one row per candidate pair;
#   data/checks/station_hydat_join_<snapshot>.txt (tracked), each pair's reference, years,
#     ratios and verdict.
# Neither carries a time, so a rerun writes the same bytes. Refuses unless the rule file is its
# registering commit's and R/, scripts/ and inst/extdata/station_sources/ are committed. Rerun
# it after any rewrite of the provincial registry, the provincial reader or the regulation
# status: wet refuses a join table built from others.

pkgload::load_all(quiet = TRUE)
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
tmp <- tempfile()
st <- system2("git", c("show", paste0(rule_commit, ":", rule_file)), stdout = tmp, stderr = FALSE)
if (!identical(st, 0L)) stop("cannot read ", rule_file, " at its registering commit ", rule_commit, call. = FALSE)
if (!identical(unname(tools::md5sum(tmp)), unname(tools::md5sum(rule_file)))) {
  stop(rule_file, " differs from its registering commit ", substr(rule_commit, 1, 8),
       ": an amendment is dated in the rule file and this commit moves with it", call. = FALSE)
}
dirty <- git("status", "--porcelain", "--untracked-files=no", "--", "R", "scripts", "inst/extdata/station_sources")
if (length(dirty)) stop("commit R/, scripts/ and inst/extdata/station_sources/ first:\n", paste(dirty, collapse = "\n"),
                        call. = FALSE)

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
  pd <- wet_station_daily(p$station_number, from = NULL, to = NULL, sources = "bcenv", snapshot = snapshot)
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
    regulation_md5 = regulation_md5, hydat_release = release, rule_commit = rule_commit)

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
  sprintf("HYDAT %s; provincial snapshot %s, registry md5 %s, days %s; regulation status md5 %s",
          release, snapshot, reg_md5, days_key, regulation_md5),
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
