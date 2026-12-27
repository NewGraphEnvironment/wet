# The whole-station temperature baseline read on the small-stream logger sites (#253, move 38):
# the rule, its thresholds and its verdict, as pure functions. Sourced by
# scripts/temp_baseline_loggers.R after scripts/temp_baseline_rule.R, whose tb_verdict() it calls
# unchanged, and tested by tests/testthat/test-temp_baseline_loggers_rule.R. Needs no data.
#
# Registered in a commit of its own, with its test, before any logger site was predicted or
# scored. The script names that commit, writes it into its report and refuses any other version
# of this file; an amendment is dated here and the commit the script names moves with it.
#
# ---- The rule --------------------------------------------------------------------------------
# The thresholds and the pool are the owner's (move 31's plan gate, 2026-12-04, #253; the
# wording of outcome 2 at move 38's, 2026-12-17, #295).
#
# Inputs, fixed here and held by the script; a run on any other is an amendment.
#   - The series in tbl_series. Every file wet tracks of them (manifest, which holds each of the
#     holders' files by md5, site registry, placement, clock table) is held by the one md5
#     tbl_series_md5. Their kept days are wet_temp_daily()'s, at its defaults, over tbl_window,
#     the gauges' window.
#   - Each site's air: cd::cd_extract_daily()'s `tmean` over the same window at the registry's
#     coordinates (not the segment's), by cd tbl_cd and from the cube build the gauges' own air
#     was read from: each year's checksum is the one that year carries in the gauges' air cache,
#     whose md5 is tbl_gauge_air_md5.
#   - The gauge frame tbl_gauge_frame, which names the province run and the glacier and lake
#     caches the traits come from, and the scores data/checks/temp_baseline.txt reports for it.
#   - gsdd tbl_gsdd, which computed the gauges' GSDD.
#   Each site's segment is read against the Freshwater Atlas fwapg holds. The code that reads and
#   runs all of this is named by md5 in the report, not fixed here.
# Sites. Every site of those series that its placement file places (the placement's
#   registry_md5 equal to the current registry's), on the placement's linear_feature_id, less a
#   site within tbl_near_km of a station the gauge frame keeps: that place is already scored as
#   the gauge. The distance is in BC Albers from the registry's coordinates to the frame's, and
#   exactly tbl_near_km is within. Of those left a site is kept when:
#   - its segment has a fundamental watershed (fwa_streams_watersheds_lut) and is on that
#     watershed's own line (routed_own_line_sql of scripts/pcic_routed_lib.R), so the basin is
#     the segment's and not another stream's. The own-line test is this pool's alone: the gauge
#     frame makes none, a gauge's placement being held to its drainage area instead;
#   and, as a gauge is kept (scripts/temp_baseline_traits.R):
#   - at least 95 % of the basin is inside BC and on the trait grids;
#   - every trait is present;
#   - it has enough record for wet:::wet_fill_prepare() to fit it: 365 kept days with air. One
#     dropped for a hole in its air is reported under that reason;
#   - it has at least one truth year.
#   A logger has no drainage area to hold its placement to, so the leg that placed it is
#   reported. Every other site is listed with the first reason it meets, in this order. Two sites
#   on one segment both enter.
# Truth. The gauge frame's truth-year filter on the site's kept days: 1 March - 30 November
#   observed with no gap longer than 2 days (truth_years() of scripts/temp_fill_validate.R), less
#   a season whose daily means have a standard deviation under 0.1 degC (truth_split() of
#   scripts/temp_baseline_traits.R).
# Held out. A logger site never trains. Each candidate (tb_methods: mean, regression, donor) is
#   fitted to the gauge frame's stations, their own fits as the frame holds them, and predicts
#   the site in two pools:
#   blocked     without the gauges of the WSC sub-sub-drainage of the site's nearest HYDAT
#               station (the first four characters of the registry's nearest_hydat). Where the
#               frame keeps no gauge there, every gauge trains
#   leak-free   without those, and without the gauges upstream or downstream of the site, or on
#               its own fundamental watershed, by the FWA codes of their fundamental watersheds
# Run, benchmark, scores, statistic. The gauge rule's (scripts/temp_baseline.R): open-loop
#   air2stream on the site's own daily air, over the calendar wet:::wet_fill_prepare() gives it,
#   from that calendar's first day; the benchmark is the same run with the site's own parameters
#   from that preparation, with no screen. The statistic, for each candidate and pool and for the
#   benchmark, is the mean over sites of the site's mean absolute GSDD error over its truth
#   years (degC-days), on the site-years in which the observed year and every run have a GSDD.
#   A scored site is one with at least one such site-year.
#
# 1. The gauge rule on the logger pool. tb_verdict(), with its 10 and 50 degC-days, on the logger
#    pool's scores and the logger benchmark: reported. The baseline stays the one the gauge pool
#    names.
# 2. Transfer. The gauge score holds at sites outside the gauge network when the absolute
#    difference, unrounded, between the gauge baseline's logger-pool statistic and its gauge-pool
#    statistic is at most tbl_transfer in both pools. Exactly tbl_transfer holds. In one pool
#    only is reported as that, and does not hold.
# 3. With fewer than tbl_min_sites scored sites the report prints the scores and neither outcome.
#
# Printed beside the rule and deciding nothing:
#   - the scores by series, by stream order (1 to 4, 5 and over), by tercile of the scored
#     sites' upstream area, and by site;
#   - the gauge pool's statistic at the gauges whose upstream area is inside the scored sites'
#     range;
#   - a 90 % bootstrap interval (percentiles of tbl_boot_n resamples of the scored sites, the
#     gauge statistic held fixed) on the transfer difference;
#   - how many scored sites have a nearest frame gauge neither upstream nor downstream of them,
#     nor on their watershed;
#   - the mean over the shoulders-only seasons of each season's daily RMSE on its observed days,
#     at the kept sites and at those whose only reason is having no truth year. A
#     shoulders-only season has an observed day, is not a truth year nor one dropped for reading
#     one value, and its every missing day of 1 March - 30 November falls in 1 March - 15 May or
#     1 October - 30 November.
#
# What was seen before this was registered. The gauge pool's scores (data/checks/
# temp_baseline.txt: regression 293.9 blocked and 298.0 leak-free, benchmark 97.5). Of the
# logger sites: the placements (44 of 50, 36 of them on stream order 5 to 8, 8 on order 3 or 4
# and none on order 1 or 2, which is why outcome 2 says "outside the gauge network" and not "on
# small streams"). Two rows were corrected before this was registered, each having been placed on
# an order 1 trickle that is not its stream (`checked`, scripts/temp_loggers.R): NHG_01FW006 was
# moved to Glacier Creek, and NHG_01FW014, whose stream its point does not settle and whose
# record is too short to fit, was left unplaced. Also seen: the two sites beside kept gauges; the kept days and the complete and
# shoulders-only seasons per site (data/checks/temp_loggers_*.txt); from a run of truth_years()
# on the days of the 45 sites then placed, that at least 16 sites hold a truth year, 1 to 6 each, and at least
# 15 of them past the distance test; that every placed segment is on its own
# watershed's line and wholly inside BC and the grids; and the frame's gauges in each site's
# fold (1 to 6, and none in 08KE, which is why the blocked pool says what it does there). No
# logger site had been fitted, predicted or scored.

tbl_series <- c(nhg = "15053907", ubr = "20261204")
tbl_series_md5 <- "556bfc4d330e9a70d67243c5b672434f"
tbl_gauge_frame <- "df0de9be8a"
tbl_gauge_air_md5 <- "b2456462ae805a8527e9a98172f8bb27"
tbl_gsdd <- "0.3.0.9007"
tbl_window <- c("2002-01-01", "2025-12-31")
tbl_cd <- "0.6.13"
tbl_near_km <- 0.5     # km from a kept gauge, inclusive: the place is already scored
tbl_transfer <- 50     # degC-days: the gauge score holds when the logger pool's is within this of it
tbl_min_sites <- 10    # scored sites a verdict needs
tbl_boot_n <- 10000    # resamples of the scored sites behind the printed interval
tbl_boot_seed <- 253

# `logger_scores` and `gauge_scores`: one row per candidate and pool with `candidate`, `pool` and
# `gsdd_mae`, as tb_verdict() takes them; `logger_benchmark` and `gauge_benchmark` each pool's
# own-parameter statistic; `n_sites` the scored logger sites. Returns the gauge pool's verdict,
# whether there are enough sites for one here, and where there are, the logger pool's verdict and
# the transfer (`diff`, logger less gauge, per pool; `within`; `holds`), with the report's text.
tbl_verdict <- function(logger_scores, logger_benchmark, gauge_scores, gauge_benchmark, n_sites) {
  if (length(n_sites) != 1L || !is.finite(n_sites) || n_sites < 0 || n_sites != round(n_sites)) {
    stop("n_sites must be one count", call. = FALSE)
  }
  gauge <- tb_verdict(gauge_scores, gauge_benchmark)
  logger <- tb_verdict(logger_scores, logger_benchmark)  # refuses scores it cannot read, however few the sites
  out <- list(n_sites = n_sites, enough = n_sites >= tbl_min_sites, baseline = gauge$baseline, gauge = gauge,
              logger = NULL, transfer = NULL)
  if (!out$enough) {
    out$text <- sprintf("No verdict: %d scored sites, under the %d the rule needs", n_sites, tbl_min_sites)
    return(out)
  }
  of <- function(s) s$gsdd_mae[match(paste(gauge$baseline, tb_pools), paste(s$candidate, s$pool))]
  diff <- stats::setNames(of(logger_scores) - of(gauge_scores), tb_pools)
  within <- abs(diff) <= tbl_transfer
  out$logger <- logger
  out$transfer <- list(diff = diff, within = within, holds = all(within))
  out$text <- tbl_verdict_text(out)
  out
}

# The outcomes in the rule's own words, for the report.
tbl_verdict_text <- function(v) {
  f <- function(x) formatC(x, format = "f", digits = tb_digits, flag = "+")
  tr <- v$transfer
  said <- if (tr$holds) {
    "holds"
  } else if (any(tr$within)) {
    paste0("does not hold (within ", tbl_transfer, " in the ", names(tr$within)[tr$within], " pool only)")
  } else {
    "does not hold"
  }
  c(paste0("1. The gauge rule read on the logger pool (the baseline stays the gauge pool's, ", v$baseline, "):"),
    paste0("  ", v$logger$text),
    sprintf("2. Transfer, %s, logger pool less gauge pool: %s blocked, %s leak-free degC-days", v$baseline,
            f(tr$diff[["blocked"]]), f(tr$diff[["leakfree"]])),
    sprintf("  The gauge score at sites outside the gauge network (within %d degC-days in both pools): %s",
            tbl_transfer, said))
}
