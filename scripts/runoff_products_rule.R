# Runoff products no report scored before (#243, #225): the rule, registered
# in this file before scripts/runoff_products_compare.R existed and before any
# value of either product was read, and the functions that apply it.
# scripts/runoff_products_compare.R sources this file and refuses to run when
# it differs from its registering commit. No database, no download: the
# script supplies every input. The thresholds are the owner's (2026-11-27).
#
# ---- question --------------------------------------------------------------------------------
#
# Where do TerraClimate's runoff and the BC 1961-1990 runoff isolines disagree
# materially with the held-out balance about mean annual runoff at the gauges,
# and is each disagreement ours, theirs or unresolved?
#
# ---- products --------------------------------------------------------------------------------
#
# TerraClimate runoff: the 1981-2010 climatology TerraClimate_19812010_q.nc
# (variable q, 12 monthly layers, mm per month), read at its own 1/24 degree
# lattice with no resampling. Annual runoff is the sum of the 12 months. Its
# coverage at a gauge is the share of the basin's area on a TerraClimate cell
# with a value.
#
# Runoff isolines: WHSE_WATER_MANAGEMENT.HYDZ_ANNUAL_RUNOFF_LINE (Normal
# Annual Runoff Isolines, 1961-1990; OGL-BC), annual runoff in mm, gridded to
# two surfaces on one fixed 1 km BC Albers grid: a TIN (linear, no
# extrapolation beyond the triangulation) and inverse distance (power 2,
# radius 50 km, at most 12 points). The verdict is the TIN's. Its coverage at
# a gauge is the share of the basin's area on a cell where both surfaces have
# a value.
#
# ---- gauges and scores -----------------------------------------------------------------------
#
# The shipped fit's 315 calibration gauges (HYDAT 20260717, cv_aet-cfu.rds).
# Observed annual runoff and the held-out balance (cv_ann) come from
# inst/vignette-data/monthly_values.rds, held equal to cv_aet-cfu.rds. A
# product is scored at a gauge where its coverage is at least rp_coverage. A
# gauge's product value is the area-weighted mean over the covered part of its
# basin (wet_ws_sample(), wet_upstream_means()).
#
# Error at a gauge (rp_error()): 100 * (modelled / observed - 1), in %. Within
# means |error| <= rp_within. A zone is the gauge's hydrologic zone (cal$zone,
# the zone holding most of its basin).
#
# For each product, on the gauges it scores: the product's median error and
# the held-out balance's median error over the same gauges.
#
# ---- verdict ---------------------------------------------------------------------------------
#
# Per hydrologic zone, and once over every scored gauge (province-wide), by
# rp_verdict():
#   - fewer than rp_min_gauges scored gauges: "too few" (the province-wide
#     test has no minimum);
#   - the two medians differ by rp_material points or less (exactly
#     rp_material included): "not material";
#   - otherwise, both inside +-rp_within: "not material";
#   - product outside and balance inside: "theirs";
#   - product inside and balance outside: "ours";
#   - both outside: "unresolved".
#
# Isolines only, the period (1961-1990 against observed years in 1981-2010):
# where the verdict would be "theirs", the isoline values are multiplied by
# the zone's period ratio (rp_period_ratio(); province-wide, the median over
# every period gauge). When the median error of the scaled values is within
# +-rp_within, the verdict is "unresolved (period)". A zone without a ratio
# keeps "theirs", printed "theirs (period untested)".
#
# Period gauges: natural BC HYDAT gauges (wet_station_select(), REGULATED =
# 0) with at least rp_period_years complete years (all 12 months with at
# least 20 days) in 1961-1990 and again in 1981-2010. A gauge's ratio is its
# mean annual flow over its complete 1981-2010 years divided by that over its
# complete 1961-1990 years (wet_station_monthly(), month 0). Its zone is the
# hydrologic zone its HYDAT location falls in. A zone's ratio is the median
# over its period gauges, when it has at least rp_period_min; otherwise it has
# none.
#
# Stability (rp_judge()): the verdict is recomputed with each scored gauge
# left out in turn (no minimum count on the subsets); a verdict any subset
# changes is printed "unstable (<verdict>)". The isolines' verdict on the
# inverse-distance surface is printed beside the TIN's; where it differs, the
# TIN verdict is marked "surface-dependent".
#
# ---- reported, deciding nothing --------------------------------------------------------------
#
#   - Per product, province-wide and by zone: n, median error and middle half,
#     share within +-rp_within, beside the balance and routed PCIC (routed
#     over those gauges that are also among its 283 shared gauges).
#   - TerraClimate's monthly NSE and share NSE (twelve monthly shares, so
#     volume does not enter), beside the balance's and routed PCIC's.
#   - The gauges each product does not score, by zone and reason.
#   - The isolines' TIN against inverse distance at each gauge, and each
#     gauge's share of basin area on flat triangles (all three vertices at one
#     level), which both surfaces share and their spread cannot show.
#   - For TerraClimate, the four-term split of its gap to the balance at each
#     gauge: precipitation, AET, TerraClimate's storage and fill, and the
#     zone adjustment, summing to the gap.
#   - A plumbing check, not a finding: TerraClimate's annual runoff against
#     the province run's ppt_tc - aet_tc at gauges TerraClimate fully covers;
#     a median absolute difference above 5 % stops the run.
#
# ---- as seen before registration -------------------------------------------------------------
#
# 2026-11-27. Public before this file: TerraClimate precipitation beside ours
# and PCIC's at the dry-zone gauges (data/checks/wb_term_diagnose_20260717.txt,
# data/checks/wb_small_basin_20260717.txt, research/water_balance_method.md);
# climr precipitation minus TerraClimate AET scored as the AET variant "tc"
# (data/checks/wb_aet_compare_20260717.txt); the province run's ppt_tc and
# aet_tc at the calibration gauges, never compared with observed as
# ppt_tc - aet_tc. The isolines' line count and levels (66 lines; 50 to 4,000
# mm at nine levels), read while planning. No value of TerraClimate's runoff
# or of an isoline surface at a gauge had been read.
#
# ---- what it does not decide -----------------------------------------------------------------
#
# Nothing the balance or the published product uses: both products are
# references here (CLAUDE.md, "Own estimates first"). Later products (#244,
# #245) are scored under this rule and appended to the same log.
#
# ---- amendments ------------------------------------------------------------------------------
#
# Any change to this file after its registering commit is an amendment:
# dated, appended below with its reason and what had been seen, never an edit
# of the text above; the script's rule_commit moves to it; and the report gives
# the verdict under each version since the first score existed.
#
# (none)

# ---- constants ---------------------------------------------------------------------------------

rp_release <- "20260717"
rp_coverage <- 0.95      # basin share a product must cover to be scored at a gauge
rp_min_gauges <- 5       # scored gauges a zone needs for a verdict
rp_within <- 20          # |error| <= this, in %, is within
rp_material <- 20        # medians further apart than this, in points, are material
rp_period_years <- 20    # complete years in each of 1961-1990 and 1981-2010
rp_period_min <- 3       # period gauges a zone needs for a ratio
rp_plumbing <- 5         # %: median |q - (ppt_tc - aet_tc)| / (ppt_tc - aet_tc) at full cover

# ---- functions ---------------------------------------------------------------------------------

rp_error <- function(mod, obs) {
  stopifnot(length(mod) == length(obs), all(is.finite(obs) & obs > 0))
  100 * (mod / obs - 1)
}

rp_inside <- function(e) abs(e) <= rp_within

# The verdict on one set of gauges. err_p, err_b: the product's and the balance's
# errors (%) at the same gauges. err_period: the product's errors after the period
# ratio, or NULL where no period test applies; NA (one value) where it applies but
# the zone has no ratio. check_n: apply the minimum count.
rp_verdict <- function(err_p, err_b, err_period = NULL, check_n = TRUE) {
  stopifnot(length(err_p) == length(err_b), !anyNA(err_p), !anyNA(err_b))
  if (check_n && length(err_p) < rp_min_gauges) return("too few")
  if (!length(err_p)) return("too few")
  mp <- stats::median(err_p)
  mb <- stats::median(err_b)
  if (abs(mp - mb) <= rp_material) return("not material")
  if (rp_inside(mp) && rp_inside(mb)) return("not material")
  if (rp_inside(mp)) return("ours")
  if (!rp_inside(mb)) return("unresolved")
  if (is.null(err_period)) return("theirs")
  if (length(err_period) == 1 && is.na(err_period)) return("theirs (period untested)")
  stopifnot(length(err_period) == length(err_p), !anyNA(err_period))
  if (rp_inside(stats::median(err_period))) "unresolved (period)" else "theirs"
}

# The verdict with leave-one-gauge-out stability. The minimum count applies to the
# whole set, not to the subsets.
rp_judge <- function(err_p, err_b, err_period = NULL, check_n = TRUE) {
  v <- rp_verdict(err_p, err_b, err_period, check_n)
  if (v == "too few" || length(err_p) < 2) return(v)
  sub_period <- function(i) {
    if (is.null(err_period) || (length(err_period) == 1 && is.na(err_period))) err_period else err_period[-i]
  }
  loo <- vapply(seq_along(err_p), function(i) {
    rp_verdict(err_p[-i], err_b[-i], sub_period(i), check_n = FALSE)
  }, "")
  if (any(loo != v)) sprintf("unstable (%s)", v) else v
}

# A zone's period ratio: the median of its gauges' 1981-2010 / 1961-1990 mean annual
# flow ratios, NA with fewer than rp_period_min gauges.
rp_period_ratio <- function(ratios) {
  ratios <- ratios[!is.na(ratios)]
  stopifnot(all(is.finite(ratios) & ratios > 0))
  if (length(ratios) < rp_period_min) NA_real_ else stats::median(ratios)
}

# ---- amendment 1, 2026-12-06: GEOGLOWS v2 (#244, #267) -----------------------------------------
#
# Registered before any GEOGLOWS discharge value or any TDX-Hydro reach in BC
# was read. The text and code above are unchanged, byte for byte (lines 1-186
# are the file at a5e867c), and every name defined below begins rp_ and is
# none defined above.
# The "(none)" above was true at registration. The thresholds are the owner's
# (2026-12-06, #267's plan gate).
#
# Reason: GEOGLOWS v2, a global per-reach flow product covering BC, is the
# first of the later products "what it does not decide" names (#244). It is a
# reach product, not a grid, so it needs a crosswalk from each gauge to one
# reach before it can be scored. It is a reference only, as the other two.
#
# Versions: GEOGLOWS has no verdict under the rule as first registered, which
# has no way to score a reach product; the report says so. On any one fit,
# TerraClimate's and the isolines' verdicts are the same under the first
# version and this one, so the report gives them once and says so.
#
# Product: GEOGLOWS v2's retrospective simulation in the public bucket
# s3://geoglows-v2/ (model output CC BY 4.0), uncorrected, as inferred from
# GEOGLOWS's statement that its bias correction "is not currently being
# applied to the data accessed by the end-users" (no page names the yearly
# store). Read from retrospective/yearly-timeseries.zarr, variable Q (each
# year's mean discharge, m3/s). An array's .zarray and .zattrs are read from
# its store's consolidated .zmetadata (the copy GDAL's Zarr driver decodes
# from), parsed by rp_geo_json() from the fetched local copy the decoder
# opens (jsonlite::fromJSON(simplifyVector = FALSE),
# and the run stops if any JSON object in it repeats a name, where jsonlite
# reads the first and GDAL the last); for each such
# entry of Q and river_id the standalone object (Q/.zarray, river_id/.zattrs,
# ...) is fetched too, and the run stops if it is not in the bucket or,
# parsed the same way, is not the same as the entry (rp_geo_meta_same():
# identical() once every JSON object's names are sorted, since JSON objects
# are unordered; arrays keep their order), so the guard and the
# decoder read one description. Every check that reads no GEOGLOWS
# discharge value (the metadata below, time's stamps and calendar, river_id's
# ids and their order, the daily store's stamps and river_id, the provenance
# md5s, the crosswalk table's md5 included) passes, and every Q chunk the run
# reads in either store has been fetched with a 200, before any Q value of
# either store is decoded. In both stores the run
# stops unless Q's pass rp_geo_zarray() and
# rp_geo_zattrs(): zarr_format 2, the shape named, dtype float32
# (rp_geo_dtype), order "C", no filters, compressor null or blosc, chunk keys
# by the declared separator; dimensions ["time", "river_id"] in that order,
# and no attribute but rp_geo_q_attrs (so no scale_factor, add_offset,
# missing_value or _FillValue lets a decoder rescale or mask a value), units
# "m3 s-1" where given; and river_id's pass rp_geo_zarray(dtype =
# rp_geo_rid_dtype) (a whole-number dtype) and rp_geo_zattrs(dims =
# "river_id", attrs = rp_geo_rid_attrs), with every river_id chunk fetched
# whole and present. The run stops unless
# Q is [85, 6,838,900] and the decoded time stamps are 1 January of each year
# 1940-2024, in order; the value at index t along Q's time dimension is
# paired with time's stamp at index t (time read as its own array, the same
# length, never re-sorted); a value's year is the calendar year of its stamp, the
# start of the year it averages; stamps are read in UTC, and time's calendar
# attribute must be absent, "standard", "gregorian" or "proleptic_gregorian"
# (in both stores), else the run stops. Reaches are found by
# the store's own river_id coordinate, which must hold no id twice, else the
# run stops; the value at index j along Q's river_id dimension is paired with
# river_id's value at index j (river_id read as its own array, never
# re-sorted). Q's fill_value is read from its .zarray as rp_geo_fill() reads
# it (a JSON number, null, or the strings "NaN", "Infinity" and "-Infinity"
# as those numbers), parsed by jsonlite::fromJSON(), rounded to float32 (so a
# parser's last digit cannot move it) and printed in the report. Before any Q
# chunk is read, the run stops unless each store's fill value is NaN or a
# finite negative number (rp_geo_fill() refuses any other: a null fill, so
# no decoder chooses what a chunk it lacks holds, as GDAL's 0; and a fill of
# 0, so a flow of 0 is never a missing value; it rounds first and tests the
# rounded value). Every Q chunk holding a reach the run reads, in either
# store, is fetched whole by its key and must exist in the bucket (a fetch
# that does not answer 200 stops the run), and Q is decoded from those
# fetched copies, so no reader supplies an absent chunk's values. A value
# that is NA, NaN or infinite, or that equals a finite fill value once both
# are rounded to float32 (rp_geo_missing()), is missing. A reach's value is
# the unweighted mean of its 30 yearly values in rp_geo_years (rp_geo_mean():
# all 30 present, not missing and not negative, else the run stops: a
# negative discharge is a sentinel no fill names), as runoff depth over the
# reach's own DSContArea
# (rp_depth_mm()), so the crosswalk's area mismatch enters only through the
# depth of the up-to-10 % of area that differs.
#
# Crosswalk (scripts/geoglows_crosswalk.R), per calibration gauge:
#   - location: LATITUDE and LONGITUDE in STATIONS of HYDAT rp_release (taken
#     as NAD83, EPSG:4269; a gauge without one stops the run), not the FWA
#     snap; distances in metres on BC Albers
#     (EPSG:3005's projection). A streams file must declare EPSG:4326, whose
#     coordinates are lon/lat as read, or EPSG:3857 (WGS 84 /
#     Pseudo-Mercator), whose coordinates are taken to lon/lat by
#     rp_xwalk_merc_lonlat() (the spherical Mercator inverse on a sphere of
#     radius 6,378,137 m, in closed form, so no library chooses the step);
#     any other stops the run. The gauge and the reach lines in lon/lat are
#     projected by sf::sf_project() from rp_xwalk_lonlat to rp_xwalk_albers, longitude
#     first: two CRSs on one unnamed GRS80 datum, so the operation is the
#     projection alone and no PROJ, sf or GDAL version chooses a datum step.
#     It takes NAD83 and WGS 84 as one datum (EPSG:1188's no shift, as #283
#     pinned);
#   - units read: the processing units of hydrography-global/vpu-boundaries.gpkg
#     (which must declare EPSG:4326, else the run stops; projected as the
#     lines are, below) whose polygon lies within rp_xwalk_unit_m of a gauge
#     (the distance from the gauge to the polygon, 0 inside it, by
#     sf::st_is_within_distance() on the projected polygons as read, none
#     repaired: no sf::st_make_valid() or buffer), a margin ten
#     times the radius, not every unit covering BC; a line of an unread unit
#     is not a candidate. A unit's number <n> is its feature's value in the
#     layer's one field named VPUCode or vpu (case aside); the run stops if
#     the file has more than one layer, neither or both fields, a number twice,
#     or a unit within the margin whose hydrography/vpu=<n>/streams_<n>.gpkg is
#     not in the bucket. Each streams_<n>.gpkg read must hold one layer, else
#     the run stops;
#   - candidates: the lines of hydrography/vpu=<n>/streams_<n>.gpkg in those
#     units whose distance from the location, sf::st_distance() between the
#     projected point and the projected line, is at most rp_xwalk_radius_m,
#     the radius included; a script may narrow the lines it measures only by
#     a test that keeps every line within the radius (as
#     sf::st_is_within_distance() at a larger radius); a candidate's river_id
#     is its LINKNO;
#   - area: DSContArea of tables/v2-model-table.parquet, joined by LINKNO, in
#     m2 (km2 = DSContArea / 1e6 against A_FWA), the reach's drainage area at
#     its outlet, where Q is reported; A_FWA is the gauge's accumulated FWA
#     area (cal$area_km2, the area the other products and observed runoff
#     use). The run stops if a candidate's LINKNO is missing from the model
#     table or from the store's river_id, if the model table holds a LINKNO
#     twice, or if a LINKNO is more than one feature across the streams files
#     read (a reach is one line);
#   - eligible (rp_xwalk_eligible()): |DSContArea - A_FWA| <= rp_xwalk_area *
#     A_FWA, the bound included;
#   - pick (rp_xwalk_pick()): the eligible reach with the smallest
#     |log(DSContArea / A_FWA)|, then the nearest, then the smallest river_id
#     (numeric);
#   - a gauge with no candidate, or with candidates and none eligible, is not
#     scored; the second is reported with the area ratio and distance of its
#     candidate nearest in area, by the pick's order;
#   - one reach may serve two gauges: each gauge is scored.
#
# Scores and verdicts: on the shipped fit the report runs on, named in it by
# province run and scoring md5 (the blended fit, province run 042b51cc4a, when
# this was registered), with its calibration gauges and cal$zone. On a fit
# whose zone shares are blended (#263), "the zone holding most of its basin"
# (line 41) is read as cal$zone computes it, for all three products: the zone
# with the largest upstream blended share (scripts/wb_cv_lib.R, ties to the
# first zone column); on an indicator fit the two readings are one. rp_error(),
# rp_verdict() and rp_judge() as above, per hydrologic zone (cal$zone) and
# province-wide, on the matched gauges, with err_period = NULL. For GEOGLOWS
# the crosswalk replaces the coverage threshold and area-weighted basin mean
# of lines 35-37 (a matched reach covers the gauge's basin by construction),
# the period test and its gauges (lines 59-73) do not apply, and lines 39-58 and 75-79
# apply as written. Of the items reported in lines 83-97, only the first
# applies (with the balance and routed PCIC beside it); no NSE is computed.
#
# Reported, deciding nothing:
#   - the unmatched gauges by zone and reason;
#   - each matched gauge's area ratio (DSContArea / A_FWA) and distance;
#   - per matched gauge and as each zone's median, the error over the gauge's
#     own complete years (those behind cal$obs: each 1981-2010 year with all
#     12 months holding at least 20 days of flow): rp_error() of the
#     unweighted mean of the reach's yearly values over those years, as depth
#     over DSContArea, against cal$obs (a day-weighted mean of the same years'
#     months, so the two weight leap years slightly differently);
#   - a plumbing check, not a finding: at the reaches rp_geo_plumbing_pick()
#     takes from the distinct matched reaches, 100 * |y - d| / d above
#     rp_geo_plumbing at any of them stops the run, where y is the reach's
#     rp_geo_mean() from the yearly store and d its rp_geo_daily_mean() from
#     retrospective/daily.zarr (the mean over rp_geo_years of each calendar
#     year's mean of the daily values). The daily store has the yearly
#     store's guards: the run stops unless its Q is [days, 6,838,900] with
#     dimensions ["time", "river_id"], float32, each chunk read fetched whole
#     and present, values paired with stamps by index, the
#     same river_id coordinate as the yearly store's, its decoded stamps are
#     consecutive days from 1940-01-01 at 00:00 UTC, and every day of
#     1981-2010 at a checked reach is present, not missing by its own
#     fill_value and not negative (no day is dropped); its river_id is the
#     yearly store's, the same values in the same order; d of 0 or less
#     stops it too.
#
# Provenance: every bucket object a run reads is named in its report with
# its md5, except a store's chunks of one array, given by their count and the
# md5 of their keys and md5s (one line per chunk, its full bucket key, a
# space and its md5, each line ending in a newline, keys sorted by radix),
# each chunk's md5 being in the fetch log. The
# scoring run takes each matched reach's river_id and
# DSContArea from the crosswalk's table, held to the canonical text md5 the
# committed crosswalk report prints. Every object the scoring run, or a run
# made to compare its report, reads from either store (.zmetadata, each
# standalone .zgroup, .zattrs and .zarray, and every chunk of time, river_id
# and Q it decodes) is fetched from the bucket in that run, none read from an
# earlier copy; and the run stops unless the yearly store's .zmetadata and
# river_id chunks so fetched have the md5s the crosswalk report prints, so the
# reaches matched and the store scored are one version.
#
# Code: the scripts applying this amendment source this file into an
# environment of its own whose parent is the base environment
# (sys.source(file, envir = new.env(parent = baseenv()))) and call its
# functions and constants from there, so nothing a script defines changes
# what they compute.
#
# As seen before registration. On 2026-12-05, while planning: the bucket's
# layout (hydrography/ by processing unit, hydrography-global/,
# retrospective/, tables/, licenses.md) and the names and sizes of the North
# American units' files, none opened, nor vpu-boundaries.gpkg, so which units
# cover BC was not known; the Zarr metadata of retrospective/yearly-
# timeseries.zarr (Q's shape [85, 6,838,900], chunks 85 x 5000, float32,
# blosc lz4; time's units "days since 1940-01-01") and of
# retrospective/daily.zarr (long_name "Discharge at catchment outlet", mean,
# m3 s-1; time's units "seconds since 1940-01-01"), no coordinate values
# decoded; licenses.md (model CC BY 4.0, TDX-Hydro CC BY-SA 4.0, ECMWF IFS
# and ERA5 CC BY 4.0 with five statements); the schema of
# tables/v2-model-table.parquet and three rows of processing unit 102, outside
# BC, every column, DSContArea taken to be m2 from their size. On 2026-12-06,
# through a fetch subagent (URLs and quotes in this move's findings.md):
# GEOGLOWS's own pages (no assimilation of observed flow, ERA5 runoff from
# 1940, RAPID routing on TDX-Hydro, yearly values are means in m3/s); no skill
# number on any page read; the three papers on its publications page not read
# (doi:10.1111/jfr3.12859 answered 403). Already public: the first version's
# report (data/checks/runoff_products_compare_20260717.txt, on province run
# 768876badf: each gauge's observed runoff and held-out balance error, the
# zone medians and verdicts) and research/runoff_products.md; move 28's
# acceptance report of the blended fit
# (data/checks/wb_refit_accept_20260717.txt, its summary scores); and
# research/runoff_prior_art.md's GEOGLOWS row ("coarse forcing in mountains",
# inferred). The blended fit's per-gauge held-out values were not read in
# this move. On 2026-12-06 at 17:47 UTC the crosswalk's first run, under
# the text registered at 885ae549, fetched the yearly store's .zmetadata and
# river_id/.zarray (fill "NaN" and dtype "<f4" for Q, river_id "<i4" in one
# chunk, time's calendar "proleptic_gregorian") and stopped: the two copies
# of river_id's .zarray hold the same object with its names in another
# order, which identical() refused; that comparison is rp_geo_meta_same()
# since. Its third run, from 17:48 UTC under the text registered at
# a2984324, decoded river_id (one chunk), read vpu-boundaries.gpkg (one layer,
# EPSG:4326, 125 units; within the margin of a gauge: 704, 705, 706, 801 and
# 804), and fetched and read streams_704.gpkg, which declares EPSG:3857
# (61,697 features, 12 fields), and stopped there, before any distance from
# a gauge to a reach, any area or any pick was computed; the EPSG:3857 branch
# above was added after. No discharge value had been read.

rp_geo_years <- 1981:2010
rp_xwalk_radius_m <- 1000  # m on EPSG:3005, from the gauge's HYDAT location to a reach's line
rp_xwalk_area <- 0.10      # |DSContArea - A_FWA| <= this * A_FWA is eligible
rp_xwalk_unit_m <- 10 * rp_xwalk_radius_m  # m: units read, from a gauge to a unit's polygon (0 inside it)
rp_geo_plumbing <- 0.5     # %: 100 * |yearly - daily| / daily, 1981-2010 mean, at each checked reach
rp_geo_plumbing_p <- c(0, 0.25, 0.5, 0.75, 1)  # positions by DSContArea of the reaches checked
rp_geo_dtype <- c("<f4", ">f4")  # Q's dtype in both stores' .zarray, else the run stops
# the only attributes Q's .zattrs may carry, in either store
rp_geo_q_attrs <- c("_ARRAY_DIMENSIONS", "long_name", "standard_name", "units", "aggregation_method")
rp_geo_rid_dtype <- c("<i8", ">i8", "<i4", ">i4", "<u8", ">u8", "<u4", ">u4")  # river_id's, in both stores
rp_geo_rid_attrs <- c("_ARRAY_DIMENSIONS", "long_name", "standard_name")       # river_id's .zattrs, at most
# lon/lat in degrees (NAD83 or WGS 84, one datum) to BC Albers metres, no datum step
rp_xwalk_lonlat <- "+proj=longlat +ellps=GRS80 +no_defs"
rp_xwalk_albers <- paste("+proj=aea +lat_0=45 +lon_0=-126 +lat_1=50 +lat_2=58.5",
                         "+x_0=1000000 +y_0=0 +ellps=GRS80 +units=m +no_defs")
rp_xwalk_merc_r <- 6378137  # m: EPSG:3857's sphere

# EPSG:3857 metres to lon/lat in degrees: the spherical Mercator inverse,
# lon = x / R, lat = 2 atan(exp(y / R)) - pi / 2, in radians. xy: a two-column
# matrix, x first; returns one, longitude first.
rp_xwalk_merc_lonlat <- function(xy) {
  stopifnot(is.matrix(xy), ncol(xy) == 2, is.numeric(xy), all(is.finite(xy)))
  cbind(xy[, 1] / rp_xwalk_merc_r * 180 / pi, (2 * atan(exp(xy[, 2] / rp_xwalk_merc_r)) - pi / 2) * 180 / pi)
}

rp_xwalk_eligible <- function(area_reach, area_fwa) {
  stopifnot(length(area_fwa) == 1, is.finite(area_fwa), area_fwa > 0,
            all(is.finite(area_reach) & area_reach > 0))
  abs(area_reach - area_fwa) <= rp_xwalk_area * area_fwa
}

# One gauge's pick among the reaches near it. river_id (numeric), dist_m,
# area_reach: one entry per reach the script found near the gauge, in any order;
# area_reach in the units of area_fwa. Returns river_id (NA when none), the
# reach's area ratio and distance, and status: "matched", "no candidate" or "no
# eligible reach"; for the last, ratio and dist_m are those of the candidate
# first in the pick's order.
rp_xwalk_pick <- function(river_id, dist_m, area_reach, area_fwa) {
  stopifnot(is.numeric(river_id), length(river_id) == length(dist_m), length(dist_m) == length(area_reach),
            !anyNA(river_id), !anyDuplicated(river_id), all(is.finite(dist_m) & dist_m >= 0))
  none <- function(status, k = integer()) {
    list(river_id = river_id[0][NA_integer_],
         ratio = if (length(k)) area_reach[k] / area_fwa else NA_real_,
         dist_m = if (length(k)) dist_m[k] else NA_real_, status = status)
  }
  cand <- which(dist_m <= rp_xwalk_radius_m)
  if (!length(cand)) return(none("no candidate"))
  off <- abs(log(area_reach[cand] / area_fwa))
  ok <- rp_xwalk_eligible(area_reach[cand], area_fwa)
  ord <- order(off, dist_m[cand], river_id[cand], method = "radix")
  if (!any(ok)) return(none("no eligible reach", cand[ord[1]]))
  k <- cand[ord[ok[ord]][1]]
  list(river_id = river_id[k], ratio = area_reach[k] / area_fwa, dist_m = dist_m[k], status = "matched")
}

# A Zarr v2 fill_value as jsonlite::fromJSON() parses it from .zarray (a number,
# NULL for null, or one of the strings the spec uses for non-finite floats) as one
# number rounded to float32; an error unless it is NaN or, once rounded, a
# finite negative number (so null, and a value that rounds to -0 or -Inf, are
# refused). Idempotent: rp_geo_fill(rp_geo_fill(x)) is rp_geo_fill(x).
rp_geo_fill <- function(x) {
  if (is.null(x)) stop("fill_value is null: a decoder would choose what an absent chunk holds", call. = FALSE)
  stopifnot(length(x) == 1)
  if (is.character(x)) {
    v <- c("NaN" = NaN, "Infinity" = Inf, "-Infinity" = -Inf)[x]
    if (is.na(names(v))) stop("fill_value ", x, " is not a number", call. = FALSE)
    x <- unname(v)
  }
  stopifnot(is.numeric(x))
  x <- as.numeric(x)
  if (is.nan(x)) return(x)
  r <- readBin(writeBin(x, raw(), size = 4), "double", size = 4)
  if (!is.finite(r) || r >= 0) {
    stop("fill_value ", format(x, digits = 17), " is not null, NaN or a finite negative number as float32",
         call. = FALSE)
  }
  r
}

# Missing: NA, NaN, infinite, or equal to a finite fill value once q is rounded
# to float32 too (fill as rp_geo_fill() returns it).
rp_geo_missing <- function(q, fill) {
  stopifnot(is.numeric(q), is.numeric(fill), length(fill) == 1)
  if (!identical(rp_geo_fill(fill), fill)) stop("fill is not as rp_geo_fill() returns it", call. = FALSE)
  bad <- !is.finite(q)
  if (is.finite(fill)) {
    q32 <- readBin(writeBin(as.numeric(q), raw(), size = 4), "double", size = 4, n = length(q))
    bad <- bad | (!is.na(q32) & q32 == fill)
  }
  bad
}

# A Zarr metadata file (.zmetadata, .zarray, .zattrs) parsed by
# jsonlite::fromJSON(simplifyVector = FALSE); an error if any JSON object in it,
# at any depth, repeats a name (jsonlite keeps both and $ reads the first, GDAL
# the last).
# Two parsed Zarr metadata objects are the same: identical() once the names of
# every JSON object in each are sorted (radix); arrays (unnamed lists) keep
# their order.
rp_geo_meta_same <- function(a, b) {
  canon <- function(v) {
    if (!is.list(v)) return(v)
    v <- lapply(v, canon)
    n <- names(v)
    if (!is.null(n)) v <- v[order(n, method = "radix")]
    v
  }
  identical(canon(a), canon(b))
}

rp_geo_json <- function(path) {
  x <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  walk <- function(v) {
    if (!is.list(v)) return(invisible())
    n <- names(v)
    if (!is.null(n) && anyDuplicated(n[nzchar(n)])) stop(path, ": a JSON object repeats the name ",
                                                           n[nzchar(n)][anyDuplicated(n[nzchar(n)])], call. = FALSE)
    for (e in v) walk(e)
  }
  walk(x)
  x
}

# A .zarray as rp_geo_json() parses it: an error
# unless zarr_format 2, the shape given (NA in shape matches any length), dtype
# in `dtype`, order "C", no filters, compressor null or blosc, and
# dimension_separator absent, "." or "/". For Q (dtype rp_geo_dtype) returns the
# fill as rp_geo_fill() reads it; for any other array, NULL.
rp_geo_zarray <- function(za, shape, dtype = rp_geo_dtype) {
  bad <- function(what) stop(".zarray: ", what, call. = FALSE)
  if (!identical(za$zarr_format, 2L)) bad("zarr_format is not 2")
  sh <- as.numeric(unlist(za$shape))
  if (length(sh) != length(shape) || any(!is.na(shape) & sh != shape)) bad("shape is not as named")
  if (!is.character(za$dtype) || !za$dtype %in% dtype) bad(paste("dtype is not", paste(dtype, collapse = ", ")))
  if (!identical(za$order, "C")) bad("order is not C")
  if (!is.null(za$filters)) bad("filters are not null")
  if (!is.null(za$compressor) && !identical(za$compressor$id, "blosc")) bad("compressor is not null or blosc")
  if (!is.null(za$dimension_separator) && !za$dimension_separator %in% c(".", "/")) bad("dimension_separator")
  if (identical(dtype, rp_geo_dtype)) rp_geo_fill(za$fill_value) else NULL
}

# A .zattrs as rp_geo_json() parses it: an error
# unless its dimensions are `dims`, it holds no attribute outside `attrs`, and
# units, where given, are "m3 s-1". Defaults: Q's.
rp_geo_zattrs <- function(zt, dims = c("time", "river_id"), attrs = rp_geo_q_attrs) {
  bad <- function(what) stop(".zattrs: ", what, call. = FALSE)
  if (!all(names(zt) %in% attrs)) bad(paste("holds", paste(setdiff(names(zt), attrs), collapse = ", ")))
  if (!identical(unlist(zt[["_ARRAY_DIMENSIONS"]]), dims)) bad(paste("dimensions are not", paste(dims, collapse = ", ")))
  if (!is.null(zt$units) && !identical(zt$units, "m3 s-1")) bad("units are not m3 s-1")
  invisible(TRUE)
}

# A reach's 1981-2010 mean: the unweighted mean of its yearly values in
# rp_geo_years, every one present once, not missing and not negative, else an
# error.
rp_geo_mean <- function(q, year, fill) {
  stopifnot(length(q) == length(year), !anyNA(year), !anyDuplicated(year))
  i <- match(rp_geo_years, year)
  if (anyNA(i) || any(rp_geo_missing(q[i], fill))) {
    stop("a reach lacks a value for a year in 1981-2010", call. = FALSE)
  }
  if (any(q[i] < 0)) stop("a reach has a negative yearly discharge in 1981-2010", call. = FALSE)
  mean(q[i])
}

# The daily store's 1981-2010 mean at one reach: each calendar year's mean of its
# daily values, then the mean of the 30; every day of 1981-2010 present once, not
# missing and not negative, else an error. day: Dates.
rp_geo_daily_mean <- function(q, day, fill) {
  stopifnot(inherits(day, "Date"), length(q) == length(day), !anyNA(day), !anyDuplicated(day))
  want <- seq(as.Date(sprintf("%d-01-01", min(rp_geo_years))), as.Date(sprintf("%d-12-31", max(rp_geo_years))), by = "day")
  i <- match(want, day)
  if (anyNA(i) || any(rp_geo_missing(q[i], fill))) {
    stop("a reach lacks a day in 1981-2010", call. = FALSE)
  }
  if (any(q[i] < 0)) stop("a reach has a negative daily discharge in 1981-2010", call. = FALSE)
  yr <- as.integer(format(want, "%Y"))
  mean(vapply(rp_geo_years, function(y) mean(q[i][yr == y]), 0))
}

# The reaches the plumbing check reads: the distinct matched reaches ordered by
# area, then river_id; at each position p in rp_geo_plumbing_p, the one at rank
# floor(1 + (n - 1) * p + 0.5); every reach when there are fewer than
# length(rp_geo_plumbing_p). Returns river_ids, in that order, without repeats.
rp_geo_plumbing_pick <- function(river_id, area) {
  stopifnot(is.numeric(river_id), length(river_id) == length(area), !anyNA(river_id),
            all(is.finite(area) & area > 0))
  d <- !duplicated(river_id)
  river_id <- river_id[d]
  area <- area[d]
  o <- order(area, river_id, method = "radix")
  n <- length(o)
  if (n < length(rp_geo_plumbing_p)) return(river_id[o])
  river_id[o][unique(floor(1 + (n - 1) * rp_geo_plumbing_p + 0.5))]
}

# Mean discharge (m3/s) over an area (m2) as runoff depth in mm per year, on
# 365.25-day years, as observed runoff is (scripts/wb_cv_lib.R).
rp_depth_mm <- function(q_m3s, area_m2) {
  stopifnot(length(area_m2) == length(q_m3s) || length(area_m2) == 1,
            all(is.finite(area_m2) & area_m2 > 0))
  q_m3s * 365.25 * 86400 / area_m2 * 1000
}
