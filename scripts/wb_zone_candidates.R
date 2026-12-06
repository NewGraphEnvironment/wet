# The zone adjustment candidates (#199, #209): zone-line blending (#44) and a trait regression
# (#178's fourth item), scored beside the shipped fit at its calibration gauges under the rule
# registered in scripts/wb_zone_candidates_rule.R before this script or any candidate value existed.
# Nothing here changes what the shipped fit is made from: a candidate that passes opens its own
# issue for the refit and republish.
#
# Blending at 20 km passed and ships (#263): its two helpers moved to R/wet_zone_soft.R as
# wet:::wet_zone_dist() and wet:::wet_zone_soft(), bodies unchanged. The report is move 16's
# record and reproduces byte for byte at tag zone-candidates-record, on run 768876badf, with the
# caches that run made; at a later commit the stage keys below hash R/wet_zone_soft.R, so the caches
# rekey and are rebuilt.
#
#   WET_DATA_ROOT=<main checkout>/data WET_HYDAT_RELEASE=20260717 Rscript scripts/wb_zone_candidates.R [workers]
#
# Runs where the full province run is (data/wb/768876badf/ with layers.tif, sample/ and upstream/),
# with the DEM (data/dem/glo90_*.tif) and the zone raster (data/hydz/hydz_*.tif) that run read,
# fwapg (WET_PG*), and scripts/runoff_products_compare.R's isoline surface
# (<WET_DATA_ROOT>/runoff_products/isolines_*.tif). WET_ZC_GROUPS=BULK,SALR samples those watershed
# groups and stops: a smoke test.
#
# Stages, cached under <WET_DATA_ROOT>/wb_zone_candidates/, each named for what it depends on and
# written through a .part file:
#   1. each zone's distance layer (km, capped at zc_cap_km), from the zone raster (wet_zone_dist());
#   2. slope and solar exposure from the DEM, masked and filled (zc_terrain(), zc_fill_mask());
#   3. each watershed group sampled once (wet_ws_sample(..., "area")): the indicator shares as the
#      province run builds them, every width's soft shares (wet_zone_soft()), slope and solar;
#   4. upstream means per first-level code holding a calibration gauge, as the province run
#      accumulates.
# Stages 1 and 2 are keyed on their input's md5, their parameters and the md5s of this lib and
# R/wet_zone_soft.R (`lib_md5`); 3 on the md5s
# of what it samples, the widths, the lib and the sampling code, and `sample_version`; 4 on 3's key
# and the accumulation code. After changing stage 3 or 4's code here, bump `sample_version`. fwapg
# and installed packages are in no key. Everything after is recomputed on every run.
#
# Before any score: parity 1 (the fit's held-out balance, MAEs and in-sample coefficients
# reproduced), parity 2 (this script's indicator shares equal the fit's at every calibration gauge),
# the candidate path's assertions (a) and (b), and parity 3 (check B's seven-trait line reproduced
# from scripts/wb_small_basin.R's own code, taken by parse()).
#
# Report: data/checks/wb_zone_candidates_<release>.txt, byte-identical on a rerun from the caches.
# It refuses an uncommitted file under `code_paths` or data/checks/, and records the last commit to
# `code_paths`.

source("scripts/wb_cv_lib.R")  # load_all(), cal (with `fold`), cv_annual(), mae(), long(), groups, fixed_variant
source("scripts/wb_zone_candidates_rule.R")
source("scripts/wb_zone_candidates_lib.R")
source("scripts/wb_small_basin_rule.R")  # sb_verdict_traits(), which check B' reads

# ---- the rule as registered ------------------------------------------------------------------
rule_file <- "scripts/wb_zone_candidates_rule.R"
rule_commit <- "5c9b0174591e585e511a702eddd1c50e8187095d"
git <- function(...) {
  x <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
# a file held to the commit that registered it, by md5
held_md5 <- function(file, commit) {
  tmp <- tempfile()
  st <- system2("git", c("show", paste0(commit, ":", file)), stdout = tmp, stderr = FALSE)
  if (!identical(st, 0L)) stop("cannot read ", file, " at its registering commit ", commit, call. = FALSE)
  reg <- unname(tools::md5sum(tmp))
  now <- unname(tools::md5sum(file))
  if (!identical(reg, now)) {
    stop(file, " differs from its registering commit ", substr(commit, 1, 8),
         ": an amendment is dated in the rule file and this commit moved with it", call. = FALSE)
  }
  now
}
rule_md5 <- held_md5(rule_file, rule_commit)
# check B' enters the trait regression through sb_verdict_traits(), registered with #176's rule
sb_rule_md5 <- held_md5("scripts/wb_small_basin_rule.R", "9f5a0da58569b092cc6673e16c4dce35e194f055")
if (release != zc_release) stop("the rule names HYDAT ", zc_release, ", not ", release, call. = FALSE)
if (basename(key_dir) != zc_run_key) {
  stop("the rule names province run ", zc_run_key, ", not ", basename(key_dir), call. = FALSE)
}

code_paths <- c("R", "scripts", "data-raw", "DESCRIPTION")
only <- strsplit(Sys.getenv("WET_ZC_GROUPS"), ",")[[1]]
# the smoke test too: it writes the caches the full run reuses
dirty <- git("status", "--porcelain", "--", code_paths, "data/checks")
if (length(dirty)) {
  stop("commit these first, so the recorded commit can rebuild the report:\n", paste(dirty, collapse = "\n"),
       call. = FALSE)
}
code_commit <- substr(git("log", "-1", "--format=%H", "--", code_paths), 1, 8)

workers <- as.integer(commandArgs(trailingOnly = TRUE)[1])
if (is.na(workers)) workers <- 4L
root <- Sys.getenv("WET_DATA_ROOT", "data")
zc_dir <- file.path(root, "wb_zone_candidates")
dir.create(zc_dir, recursive = TRUE, showWarnings = FALSE)
report <- file.path("data", "checks", sprintf("wb_zone_candidates_%s.txt", release))
md5 <- function(f) unname(tools::md5sum(f))
key_of <- function(...) substr(wet:::wet_md5_text(paste(c(...), collapse = "|")), 1, 10)
save_atomic <- function(x, path) {
  tmp <- paste0(path, ".part")
  saveRDS(x, tmp)
  if (!file.rename(tmp, path)) stop("could not move ", tmp, " to ", path, call. = FALSE)
}
save_rast <- function(x, path) {
  tmp <- sub("[.]tif$", ".part.tif", path)
  terra::writeRaster(x, tmp, datatype = "FLT8S", overwrite = TRUE)
  if (!file.rename(tmp, path)) stop("could not move ", tmp, " to ", path, call. = FALSE)
}
one <- function(d, pattern) {
  f <- list.files(d, pattern, full.names = TRUE)
  if (length(f) != 1) stop("expected one ", pattern, " in ", d, ", found ", length(f), call. = FALSE)
  f
}
pg <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 host = Sys.getenv("WET_PGHOST", "localhost"),
                 port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                 dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                 user = Sys.getenv("WET_PGUSER", "postgres"),
                 password = Sys.getenv("WET_PGPASSWORD", "postgres"),
                 connect_timeout = 10)
}
lib_md5 <- md5(c("scripts/wb_zone_candidates_lib.R", "R/wet_zone_soft.R"))

# ---- the shipped fit -------------------------------------------------------------------------
cv <- readRDS(file.path(fit_dir, "cv_aet-cfu.rds"))
stopifnot(identical(cv$aet, "cfu"), identical(cv$release, release), identical(cv$station_number, cal$station_number),
          isTRUE(all.equal(cv$obs, cal$obs)))
if (!identical(cv$code_md5, score_code_md5)) {
  stop("the fit's code_md5 (", cv$code_md5, ") is not this tree's score_code_md5 (", score_code_md5, ")", call. = FALSE)
}
if (is.na(fixed_variant)) stop("the fit fixes no pooled-zone variant (pooled_variant.txt)", call. = FALSE)
fits <- readRDS(file.path(fit_dir, "fits.rds"))
stopifnot(identical(fits$code_md5, score_code_md5), identical(fits$pooled_variant, fixed_variant))
cal$raw <- wet:::wet_wb_raw(cal, "cfu")
if (!isTRUE(all.equal(cal$raw, cv$raw))) stop("cal$raw for cfu is not the fit's stored raw", call. = FALSE)
small <- cal$area_km2 < zc_small_km2
nofold <- matrix(NA_real_, nrow(cal), 12)
pick <- function(v, g, val) v$summary[v$summary$group == g & v$summary$value == val, ]
score <- function(ann) {
  v <- wet_flow_validate(long(cal, ann, nofold), groups)
  s <- pick(v, "area_class", "<100 km2")
  c(hw = pick(v, "nesting", "headwater")$mae_pct, nes = pick(v, "nesting", "nested")$mae_pct,
    small = s$mae_pct, med_small = s$median_err_pct)
}
# held-out values with the count of predictions floored to 0
cv_both <- function(d) {
  ann <- rep(NA_real_, nrow(d))
  n_fl <- 0L
  for (f in unique(d$fold)) {
    tr <- d$fold != f
    u <- wet_wb_adjust(wet_wb_fit(d[tr, ], pooled_adjust = fixed_variant), d[!tr, ], floor = FALSE)
    n_fl <- n_fl + sum(u < 0)
    ann[!tr] <- pmax(u, 0)
  }
  list(ann = ann, n_floored = n_fl)
}

# ---- parity 1: the fit's held-out balance, MAEs and coefficients -----------------------------
stamp("parity 1")
ann1 <- cv_annual(cal, cal$fold, fixed_variant)
p1_ann <- max(abs(ann1 - cv$cv_ann))
if (!isTRUE(all.equal(ann1, cv$cv_ann))) stop("parity 1: the held-out balance differs from cv_ann by up to ", p1_ann)
base <- score(cv$cv_ann)
raw_s <- score(pmax(cal$raw, 0))
f_val <- file.path("data", "checks", sprintf("wb_validation_%s.txt", release))
gate_line <- grep("^GATE ", readLines(f_val), value = TRUE)
want <- sprintf("nested MAE %.2f %% vs %.2f %%.*MAE %.2f %% vs %.2f %%", base[["nes"]], raw_s[["nes"]], base[["hw"]],
                raw_s[["hw"]])
if (length(gate_line) != 1 || !grepl(want, gate_line)) {
  stop("parity 1: headwater and nested MAEs (", want, ") are not ", f_val, "'s gate line", call. = FALSE)
}
coef_ins <- wet_wb_fit(cal, pooled_adjust = fixed_variant)$coef
if (!isTRUE(all.equal(coef_ins, fits$wb$coef))) stop("parity 1: the in-sample coefficients are not fits.rds$wb$coef")
gate_base <- wb_gate(base[["hw"]], raw_s[["hw"]], base[["nes"]], raw_s[["nes"]])

# ---- inputs on the province grid -------------------------------------------------------------
f_lay <- file.path(key_dir, "layers.tif")
f_hz <- one(file.path("data", "hydz"), "^hydz_.*\\.tif$")
f_dem <- one(file.path("data", "dem"), "^glo90_.*\\.tif$")
f_iso <- one(file.path(root, "runoff_products"), "^isolines_.*\\.tif$")
stamp("md5 of the inputs")
in_md5 <- c(layers = md5(f_lay), hz = md5(f_hz), dem = md5(f_dem), iso = md5(f_iso))
iso_key <- key_of(in_md5[["iso"]], md5(file.path("R", c("wet_ws_sample.R", "wet_ws_fetch.R"))), "2")
if (iso_key != zc_iso_sample_key) {
  stop(f_iso, " gives sample key ", iso_key, ", not the ", zc_iso_sample_key, " the rule names", call. = FALSE)
}
lay <- terra::rast(f_lay)
hz <- terra::rast(f_hz)
dem <- terra::rast(f_dem)
stopifnot(terra::compareGeom(lay, hz, dem))
bad <- is.na(lay[["p_yr"]])
# the DEM the province run read: its elevation on the analysis mask is layers.tif's (stored as 4-byte floats)
dem_m <- terra::mask(dem, bad, maskvalues = TRUE)
dem_na <- unlist(terra::global(is.na(dem_m) != is.na(lay[["elev"]]), "sum"))  # a gap counts, not dropped
dem_off <- unlist(terra::global(abs(dem_m - lay[["elev"]]), "max", na.rm = TRUE))
if (dem_na != 0 || !is.finite(dem_off) || dem_off > 1e-3) {
  stop(f_dem, " is not the DEM layers.tif's elev was made from (", dem_na, " cells where one has a value and the ",
       "other not; up to ", dem_off, " m apart)")
}
rm(dem_m)
hv <- terra::values(terra::mask(hz, bad, maskvalues = TRUE), mat = FALSE)
lv <- terra::values(lay[["zone"]], mat = FALSE)
same_zone <- sum(xor(is.na(hv), is.na(lv)) | (!is.na(hv) & !is.na(lv) & hv != lv))
rm(hv, lv)
if (same_zone != 0) {
  stop("the zone raster masked to the analysis mask differs from layers.tif's zone at ", same_zone, " cells")
}

# ---- 1. each zone's distance ------------------------------------------------------------------
zc_cap_km <- max(max(zc_widths_km) / 2, zc_strip_km) + 5
dist_key <- key_of(in_md5[["hz"]], zc_cap_km, lib_md5)
f_dist <- file.path(zc_dir, sprintf("dist_%s.tif", dist_key))
if (!file.exists(f_dist)) {
  stamp("distances to each zone, capped at ", zc_cap_km, " km")
  save_rast(wet:::wet_zone_dist(hz, zc_cap_km), f_dist)
}
dist <- terra::rast(f_dist)
zone_codes <- as.integer(sub("^d", "", names(dist)))

# ---- 2. slope and solar exposure -------------------------------------------------------------
terr_key <- key_of(in_md5[["dem"]], in_md5[["layers"]], lib_md5)
f_terr <- file.path(zc_dir, sprintf("terrain_%s.tif", terr_key))
f_terr_n <- file.path(zc_dir, sprintf("terrain_%s_filled.rds", terr_key))
if (!file.exists(f_terr)) {
  stamp("slope and solar exposure")
  fl <- zc_fill_mask(zc_terrain(dem), bad)
  save_atomic(list(filled = fl$filled, passes = fl$passes), f_terr_n)
  save_rast(fl$x, f_terr)
}
terr <- terra::rast(f_terr)
terr_fill <- readRDS(f_terr_n)
off <- unlist(terra::global(is.na(terr) != bad, "sum"))
if (any(off > 0)) stop("slope or solar exposure is off the analysis mask at ", max(off), " cells")

# ---- 3. one sample per watershed group --------------------------------------------------------
sample_version <- "1"
sample_code <- md5(file.path("R", c("wet_ws_sample.R", "wet_ws_fetch.R")))
sample_key <- key_of(in_md5[["layers"]], md5(f_dist), md5(f_terr), zc_widths_km, lib_md5, sample_code, sample_version)
smp_dir <- file.path(zc_dir, "sample", sample_key)
dir.create(smp_dir, recursive = TRUE, showWarnings = FALSE)
conn <- pg()
codes <- sort(unique(sub("[.].*$", "", cal$wscode)), method = "radix")
ws_by_code <- lapply(stats::setNames(codes, codes), function(code) wet_ws_fetch(conn, code))
need <- sort(unique(unlist(lapply(ws_by_code, function(w) unique(w$watershed_group_code)))), method = "radix")
# the province run's group extents, so each crop is its crop
ext_g <- DBI::dbGetQuery(conn, "
  SELECT watershed_group_code wsg,
         ST_XMin(e) xmin, ST_YMin(e) ymin, ST_XMax(e) xmax, ST_YMax(e) ymax
  FROM (SELECT watershed_group_code, ST_Extent(ST_Transform(geom, 4326)) e
        FROM whse_basemapping.fwa_watershed_groups_poly GROUP BY 1) x
  ORDER BY 1")
DBI::dbDisconnect(conn)
stopifnot(all(need %in% ext_g$wsg))
ext_g <- ext_g[ext_g$wsg %in% (if (length(only)) only else need), ]
stamp(length(codes), " first-level codes, ", nrow(ext_g), " watershed groups")

sample_group <- function(g, files, widths, pg) {
  terra::setGDALconfig("GDAL_CACHEMAX", "256")
  conn <- pg()
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  t0 <- Sys.time()
  ws <- wet_ws_geom(conn, g$wsg)
  e <- terra::ext(g$xmin - 0.05, g$xmax + 0.05, g$ymin - 0.05, g$ymax + 0.05)
  lay <- terra::crop(terra::rast(files$lay), e, snap = "out")
  # the indicator shares, as scripts/wb_province.R builds them
  zones <- sort(unique(stats::na.omit(terra::values(lay[["zone"]], mat = FALSE))))
  hard <- lapply(zones, function(z) {
    i <- terra::ifel(lay[["zone"]] == z, 1, 0)
    x <- c(i, i * lay[["p_yr"]])
    names(x) <- c(sprintf("z%02d", z), sprintf("zp%02d", z))
    x
  })
  bad <- is.na(lay[["p_yr"]])
  dist <- terra::crop(terra::rast(files$dist), e, snap = "out")
  # every zone with any weight in the crop, not only those whose cells are in it
  soft <- lapply(widths, function(w) {
    sh <- terra::mask(wet:::wet_zone_soft(dist, w), bad, maskvalues = TRUE)
    off <- unlist(terra::global(is.na(sh) != bad, "sum"))
    if (any(off > 0)) stop(g$wsg, ": width ", w, " shares off the analysis mask at ", max(off), " cells")
    k <- sub("^z", "", names(sh))
    zp <- sh * lay[["p_yr"]]
    names(sh) <- sprintf("w%02d_z%s", w, k)
    names(zp) <- sprintf("w%02d_zp%s", w, k)
    c(sh, zp)
  })
  terr <- terra::crop(terra::rast(files$terr), e, snap = "out")
  st <- terra::rast(c(hard, soft, list(terr)))
  v <- wet_ws_sample(st, ws, "area")
  f <- file.path(files$dir, paste0(g$wsg, ".rds"))
  tmp <- tempfile(fileext = ".rds", tmpdir = dirname(f))
  saveRDS(v, tmp)
  if (!file.rename(tmp, f)) stop("could not move ", tmp)
  sprintf("%s %d polygons %d layers %.0f s", g$wsg, nrow(ws), terra::nlyr(st),
          as.numeric(Sys.time() - t0, units = "secs"))
}
files <- list(lay = normalizePath(f_lay), dist = normalizePath(f_dist), terr = normalizePath(f_terr),
              dir = normalizePath(smp_dir))
todo <- ext_g[!file.exists(file.path(smp_dir, paste0(ext_g$wsg, ".rds"))), ]
if (nrow(todo)) {
  stamp(nrow(todo), " groups to sample with ", workers, " workers")
  cl <- parallel::makePSOCKcluster(workers)
  here <- normalizePath(".")
  parallel::clusterCall(cl, function(p) {
    setwd(p)
    suppressMessages(devtools::load_all(quiet = TRUE))
    sys.source("scripts/wb_zone_candidates_lib.R", envir = globalenv())
    NULL
  }, here)
  todo <- todo[order(-(todo$xmax - todo$xmin) * (todo$ymax - todo$ymin)), ]
  msgs <- parallel::clusterApplyLB(cl, split(todo, seq_len(nrow(todo))), sample_group, files = files,
                                   widths = zc_widths_km, pg = pg)
  parallel::stopCluster(cl)
  message(paste(unlist(msgs), collapse = "\n"))
}
stamp("sampling done")
if (length(only)) {
  stamp("WET_ZC_GROUPS set: stopping after sampling ", paste(only, collapse = ", "))
  quit(save = "no")
}

# ---- 4. upstream means per first-level code ---------------------------------------------------
up_code <- md5(file.path("R", c("wet_upstream_means.R", "wet_upstream_sums.R", "wet_ws_fetch.R")))
up_dir <- file.path(zc_dir, "upstream", key_of(sample_key, up_code))
dir.create(up_dir, recursive = TRUE, showWarnings = FALSE)
conn <- pg()
up <- lapply(codes, function(code) {
  f <- file.path(up_dir, paste0(code, ".rds"))
  if (!file.exists(f)) {
    ws <- ws_by_code[[code]]
    irr <- wet_upstream_irregular(conn, code)
    grp <- sort(unique(ws$watershed_group_code), method = "radix")
    vals <- lapply(grp, function(w) readRDS(file.path(smp_dir, paste0(w, ".rds"))))
    cols <- unique(unlist(lapply(vals, names)))
    vals <- do.call(rbind, lapply(vals, function(v) {
      for (k in setdiff(cols, names(v))) v[[k]] <- 0  # a zone with no weight in a group has share 0
      v[, cols]
    }))
    vals <- vals[vals$watershed_feature_id %in% ws$watershed_feature_id, ]
    u <- wet_upstream_means(ws, vals, irregular_pairs = irr)
    save_atomic(u, f)
    stamp(code, ": ", nrow(ws), " watersheds")
  }
  u <- readRDS(f)
  u[u$watershed_feature_id %in% cal$watershed_feature_id, ]
})
DBI::dbDisconnect(conn)
# zone columns differ between first-level codes: a column one lacks is share 0 there
cols_all <- unique(unlist(lapply(up, names)))
up <- do.call(rbind, lapply(up, function(u) {
  for (k in setdiff(cols_all, names(u))) u[[k]] <- 0
  u[cols_all]
}))
up <- up[match(cal$watershed_feature_id, up$watershed_feature_id), ]
if (anyNA(up$watershed_feature_id)) stop("a calibration gauge's watershed has no upstream means")
share_frame <- function(prefix) {
  z <- grep(paste0("^", prefix, "z[0-9]+$"), names(up), value = TRUE)
  k <- sub(paste0("^", prefix, "z"), "", z)
  out <- data.frame(watershed_feature_id = up$watershed_feature_id)
  for (j in k) {
    out[[paste0("z", j)]] <- up[[paste0(prefix, "z", j)]]
    out[[paste0("zp", j)]] <- if (paste0(prefix, "zp", j) %in% names(up)) up[[paste0(prefix, "zp", j)]] else 0
  }
  out[!duplicated(out$watershed_feature_id), ]  # two gauges on one watershed (08NM240, 08NM241) share a row
}
hard <- share_frame("")
soft <- lapply(stats::setNames(zc_widths_km, sprintf("w%02d", zc_widths_km)),
               function(w) share_frame(sprintf("w%02d_", w)))

# ---- parity 2: the indicator shares through this path are the fit's ---------------------------
zc_cal <- grep("^zp?[0-9]+$", names(cal), value = TRUE)
miss <- setdiff(zc_cal, names(hard))
if (length(miss)) stop("parity 2: this path has no ", paste(miss, collapse = ", "))
p2_diff <- max(vapply(zc_cal, function(k) max(abs(up[[k]] - cal[[k]])), 0))  # up: one row per gauge
extra <- setdiff(grep("^zp?[0-9]+$", names(hard), value = TRUE), zc_cal)
p2_extra <- if (length(extra)) max(abs(as.matrix(up[extra]))) else 0
if (p2_diff > 1e-9 || p2_extra > 0) {
  stop(sprintf("parity 2: the indicator shares differ from cal's by up to %.3g (zones cal lacks: up to %.3g)",
               p2_diff, p2_extra), call. = FALSE)
}

# ---- the candidate path, proved before any score ----------------------------------------------
stamp("the candidate path")
hard_d <- zc_frame(cal, hard)
cb <- cv_both(hard_d)
if (!isTRUE(all.equal(cb$ann, cv$cv_ann))) {
  stop("assertion (a): the indicator shares through zc_frame() do not give cv_ann")
}
if (!isTRUE(all.equal(score(cb$ann), base))) stop("assertion (a): the MAEs differ")
zsum <- function(x, p) rowSums(as.matrix(x[grep(paste0("^", p, "[0-9]+$"), names(x))]))
b_diff <- vapply(soft, function(s) max(abs(zsum(s, "z") - zsum(hard, "z")), abs(zsum(s, "zp") - zsum(hard, "zp"))), 0)
if (any(b_diff > 1e-9)) {
  stop("assertion (b): a width's shares do not keep the indicator's sums: ", paste(signif(b_diff, 3), collapse = ", "))
}
whole <- abs(zsum(hard_d, "z") - 1) < 1e-9  # per gauge

# ---- check B by parse() -----------------------------------------------------------------------
# These assignments are taken from scripts/wb_small_basin.R by target name, each found the number of
# times given, and evaluated in order in an environment of their own whose parent is this script's
# (they see cal, fit_dir, mae and sb_verdict_traits, and overwrite nothing here). The statements
# that are not assignments are written again below, each where it stands in that script.
f_sb <- "scripts/wb_small_basin.R"
sb_targets <- c(insample = 1, seed = 1, n_boot = 1, med = 1, cv = 1, d = 1, "d$small" = 1, err = 1, "d$e_raw" = 1,
                "d$e_adj" = 1, known = 1, got = 1, conn = 1, q_glacier = 1, gl_table = 1, gl_dir = 1, gl_key = 1,
                f_gl = 1, gw = 2, "d$glacier" = 1, "d$arid" = 1, "d$log_area" = 1, "d$swe_p" = 1, traits = 1,
                "d$y" = 1, fit_predict = 1, held_out = 1, score_b = 1)
target <- function(x) if (is.call(x) && identical(x[[1]], as.name("<-"))) paste(deparse(x[[2]]), collapse = "") else ""
sb_exprs <- Filter(function(x) target(x) %in% names(sb_targets), as.list(parse(f_sb, keep.source = FALSE)))
n_found <- table(factor(vapply(sb_exprs, target, ""), levels = names(sb_targets)))
if (!identical(as.integer(n_found), unname(as.integer(sb_targets)))) {
  stop(f_sb, " no longer assigns these the expected number of times: ",
       paste(names(sb_targets)[as.integer(n_found) != sb_targets], collapse = ", "), call. = FALSE)
}
sb <- new.env(parent = globalenv())
for (x in sb_exprs) {
  tg <- target(x)
  if (tg == "gw" && !exists("gw", envir = sb, inherits = FALSE)) {
    # written again: the glacier cache's build, as that script builds it, in that script's directory
    if (!file.exists(sb$f_gl)) {
      stamp("glacier area per fundamental watershed")
      dir.create(sb$gl_dir, recursive = TRUE, showWarnings = FALSE)
      save_atomic(DBI::dbGetQuery(sb$conn, sb$q_glacier), sb$f_gl)
    }
    DBI::dbDisconnect(sb$conn)
  }
  eval(x, sb)
  # written again: that script's checks, each after the assignment it follows there
  if (tg == "insample" && !identical(sb$insample, FALSE)) stop("WET_SB_INSAMPLE is set: check B must be held out")
  cv_ok <- tg != "cv" || (identical(sb$cv$station_number, cal$station_number) && isTRUE(all.equal(sb$cv$obs, cal$obs)) &&
                            identical(sb$cv$code_md5, score_code_md5))
  if (!cv_ok) {
    stop("check B: cv_aet-cfu.rds and cal disagree, or the fit is not this scoring code's")
  }
  if (tg == "d") stopifnot(!anyNA(sb$d[setdiff(names(sb$d), c("wscode", "localcode"))]))
  if (tg == "got" && (sum(sb$d$small) != 84 || any(round(sb$got, 1) != sb$known))) {
    stop("check B: the fit does not reproduce the registered medians")
  }
  if (tg == "d$glacier") stopifnot(all(is.finite(sb$d$glacier)), all(sb$d$glacier >= 0), all(sb$d$glacier <= 1.01))
}
stopifnot(identical(sb$d$station_number, cal$station_number))

# ---- parity 3: check B's seven-trait line ------------------------------------------------------
stamp("check B and B'")
b_line <- function(nm, r) {
  sprintf("%-10s %+8.1f %% [%+6.1f, %+6.1f] %%   %5.1f -> %5.1f (%+5.1f)   %5.1f -> %5.1f (%+5.1f)  %s", nm,
          r$med_small, r$ci[1], r$ci[2], r$mae_small[1], r$mae_small[2], r$mae_small[2] - r$mae_small[1],
          r$mae_large[1], r$mae_large[2], r$mae_large[2] - r$mae_large[1], r$verdict$verdict)
}
b7 <- sb$score_b(sb$traits)
f_sbr <- file.path("data", "checks", sprintf("wb_small_basin_%s.txt", release))
want_b <- grep("^full ", readLines(f_sbr), value = TRUE)
if (length(want_b) != 1 || !identical(b_line("full", b7), want_b)) {
  stop("parity 3: check B's seven-trait line is not ", f_sbr, "'s:\n  ", b_line("full", b7), "\n  ", want_b,
       call. = FALSE)
}
# B': the same model with slope and solar exposure added
sb$d$slope <- up$slope
sb$d$solar <- up$solar
stopifnot(!anyNA(sb$d[zc_traits_added]))
traits9 <- c(sb$traits, zc_traits_added)
b9 <- sb$score_b(traits9)
enters <- zc_enters(b9$verdict$verdict)

# ---- blending, per width ----------------------------------------------------------------------
stamp("scoring each width")
wd <- lapply(soft, function(s) zc_frame(cal, s))
res_w <- lapply(names(wd), function(k) {
  r <- cv_both(wd[[k]])
  s <- score(r$ann)
  list(ann = r$ann, n_floored = r$n_floored, score = s,
       gate = wb_gate(s[["hw"]], raw_s[["hw"]], s[["nes"]], raw_s[["nes"]]),
       coef = wet_wb_fit(wd[[k]], pooled_adjust = fixed_variant)$coef,
       pooled = wet_wb_pooled(wd[[k]]))
})
names(res_w) <- names(wd)

# ---- the steps along zone lines ----------------------------------------------------------------
stamp("the steps along zone lines")
zone_m <- terra::as.matrix(lay[["zone"]], wide = TRUE)
p_m <- terra::as.matrix(lay[["p_yr"]], wide = TRUE)
cell_adj <- function(zone, p, coef) {
  a <- stats::setNames(coef$a, as.integer(coef$zone))
  b <- stats::setNames(coef$b, as.integer(coef$zone))
  key <- as.character(zone)
  out <- ifelse(is.na(zone), NA_real_, 0)
  i <- !is.na(zone) & key %in% names(a)
  out[i] <- a[key[i]] + b[key[i]] * p[i]
  out
}
ship_m <- matrix(cell_adj(as.vector(zone_m), as.vector(p_m), fits$wb$coef), nrow(zone_m))
pr <- zc_step_pairs(zone_m, ship_m)
step_ship <- zc_step_stat(ship_m[pr$pairs[, "a"]], ship_m[pr$pairs[, "b"]])
# of the pairs left out, those between two different zones that both carry no adjustment
adj_z <- as.integer(fits$wb$coef$zone[fits$wb$coef$a != 0 | fits$wb$coef$b != 0])
both_none <- function(x, y) !is.na(x) & !is.na(y) & x != y & !(x %in% adj_z) & !(y %in% adj_z)
n_none <- sum(both_none(zone_m[, -ncol(zone_m)], zone_m[, -1])) + sum(both_none(zone_m[-nrow(zone_m), ], zone_m[-1, ]))
# a width's unfloored adjustment: sum over zones of share_k * (a_k + b_k * p_yr), streamed zone by
# zone from the distance layers
width_adj <- function(w, coef) {
  num <- 0
  s <- 0
  a <- stats::setNames(coef$a, as.integer(coef$zone))
  b <- stats::setNames(coef$b, as.integer(coef$zone))
  for (j in seq_along(zone_codes)) {
    dk <- terra::values(dist[[j]], mat = FALSE)
    wk <- ifelse(is.na(dk), 0, pmax(0, 1 - dk / (w / 2)))
    key <- as.character(zone_codes[j])
    ak <- if (key %in% names(a)) a[[key]] + b[[key]] * as.vector(t(p_m)) else 0
    num <- num + wk * ak
    s <- s + wk
  }
  m <- matrix(num / s, nrow(zone_m), byrow = TRUE)
  m[is.na(zone_m)] <- NA
  m
}
steps <- vapply(names(res_w), function(k) {
  m <- width_adj(zc_widths_km[names(res_w) == k], res_w[[k]]$coef)
  zc_step_stat(m[pr$pairs[, "a"]], m[pr$pairs[, "b"]])
}, 0)

# ---- verdicts ----------------------------------------------------------------------------------
base3 <- base[c("hw", "nes", "small")]
v_w <- lapply(names(res_w), function(k) {
  zc_verdict_width(res_w[[k]]$score[c("hw", "nes", "small")], base3, steps[[k]], step_ship, res_w[[k]]$gate$keep)
})
names(v_w) <- names(res_w)
best_w <- zc_pick_width(zc_widths_km, vapply(res_w, function(r) r$score[["hw"]], 0),
                        vapply(v_w, function(v) v$pass, TRUE))
blend_verdict <- if (is.na(best_w)) "blending does not pass" else sprintf("blending passes at %g km", best_w)

trait_res <- NULL
trait_verdict <- "the trait regression does not enter (check B' does not read \"traits explain the small-basin error\")"
both_res <- NULL
add_traits <- function(d) {
  for (v in traits9) d[[v]] <- sb$d[[v]]
  d
}
if (enters) {
  stamp("the nested trait regression")
  tn <- zc_nested(add_traits(hard_d), cal$fold, traits9, fixed_variant, cv_annual, zc_floor_mm)
  ts <- score(tn$value)
  tg <- wb_gate(ts[["hw"]], raw_s[["hw"]], ts[["nes"]], raw_s[["nes"]])
  tv <- zc_verdict_trait(ts[["hw"]], base[["hw"]], ts[["med_small"]], tg$keep)
  trait_res <- list(score = ts, gate = tg, verdict = tv, n_floored = tn$n_floored)
  trait_verdict <- if (tv$pass) "the trait regression passes" else "the trait regression does not pass"
  if (tv$pass && !is.na(best_w)) {
    stamp("both together")
    bn <- zc_nested(add_traits(wd[[sprintf("w%02d", best_w)]]), cal$fold, traits9, fixed_variant, cv_annual,
                    zc_floor_mm)
    bs <- score(bn$value)
    both_res <- list(score = bs, gate = wb_gate(bs[["hw"]], raw_s[["hw"]], bs[["nes"]], raw_s[["nes"]]),
                     n_floored = bn$n_floored)
  }
}

# ---- the isolines across each zone line, described ---------------------------------------------
stamp("the isoline bands")
iso <- terra::rast(f_iso)[["iso_tin"]]
raw_m <- terra::as.matrix(lay[["p_yr"]] - lay[["aet_cfu"]], wide = TRUE)
bal_m <- raw_m + ship_m  # unfloored per cell: the shipped method floors a watershed's value, not a cell's
dist_cell <- function(k) matrix(terra::values(dist[[sprintf("d%02d", k)]], mat = FALSE), nrow(zone_m), byrow = TRUE)
zp <- pr$zones
zp <- zp[order(zp$lo, zp$hi), ]
strip_cells <- lapply(seq_len(nrow(zp)), function(i) {
  list(a = which(zone_m == zp$lo[i] & dist_cell(zp$hi[i]) <= zc_strip_km),
       b = which(zone_m == zp$hi[i] & dist_cell(zp$lo[i]) <= zc_strip_km))
})
cells <- sort(unique(unlist(strip_cells)))
# matrix index (column-major over rows north to south) to terra's cell number (row by row)
rc <- arrayInd(cells, dim(zone_m))
xy <- terra::xyFromCell(lay, terra::cellFromRowCol(lay, rc[, 1], rc[, 2]))
xy_iso <- terra::project(xy, from = "EPSG:4326", to = terra::crs(iso))
iso_v <- terra::extract(iso, xy_iso)[, 1]
iso_at <- function(i) iso_v[match(i, cells)]
bands <- do.call(rbind, lapply(seq_len(nrow(zp)), function(i) {
  a <- strip_cells[[i]]$a
  b <- strip_cells[[i]]$b
  a <- a[!is.na(iso_at(a))]
  b <- b[!is.na(iso_at(b))]
  dm <- function(m) if (length(a) && length(b)) mean(m[a]) - mean(m[b]) else NA_real_
  data.frame(lo = zp$lo[i], hi = zp$hi[i], n_a = length(a), n_b = length(b),
             iso = if (length(a) && length(b)) mean(iso_at(a)) - mean(iso_at(b)) else NA_real_,
             raw = dm(raw_m), bal = dm(bal_m))
}))
bands$read <- zc_band_read(bands$n_a, bands$n_b)

# ---- report ------------------------------------------------------------------------------------
out <- character()
say <- function(...) out <<- c(out, ...)
f2 <- function(x) sprintf("%6.2f", x)
fs <- function(x) sprintf("%+6.1f", x)
say(sprintf("# The zone adjustment candidates at the calibration gauges (#199, #209), HYDAT %s", release),
    "",
    "The rule: scripts/wb_zone_candidates_rule.R, registered before this script or any candidate value existed.",
    sprintf("Check B' reads scripts/wb_small_basin_rule.R as registered at 9f5a0da5 (md5 %s).", sb_rule_md5),
    sprintf("Rule commit %s, md5 %s. Code commit %s (the last commit to %s).", substr(rule_commit, 1, 8), rule_md5,
            code_commit, paste(code_paths, collapse = ", ")),
    sprintf("Fit: %s on province run %s, AET cfu, pooled variant %s, scoring md5 %s (equal to the fit's).", release,
            basename(key_dir), fixed_variant, score_code_md5),
    sprintf("Inputs: layers.tif %s; zone raster %s %s; DEM %s %s; isolines %s %s (sample key %s, the rule's).",
            in_md5[["layers"]], basename(f_hz), in_md5[["hz"]], basename(f_dem), in_md5[["dem"]], basename(f_iso),
            in_md5[["iso"]], iso_key),
    sprintf("Glacier cover from %d FWA glacier polygons (%.0f km2). terra %s, GDAL %s.", sb$gl_table$n,
            sb$gl_table$m2 / 1e6, as.character(utils::packageVersion("terra")), terra::gdal()),
    sprintf("Caches: distances %s (capped at %g km), terrain %s, samples %s over %d watershed groups and %d first-level codes.",
            dist_key, zc_cap_km, terr_key, sample_key, length(need), length(codes)),
    sprintf("Gauges: %d calibration gauges, %d headwater, %d nested, %d small (under %g km2); MAE and median by wet_flow_validate().",
            nrow(cal), sum(cal$nesting == "headwater"), sum(cal$nesting == "nested"), sum(small), zc_small_km2),
    "Nothing ships under this rule: a candidate that passes opens its own issue.",
    "",
    "## 1. Proved before any score",
    "",
    sprintf("parity 1: the held-out balance equals cv_ann (largest difference %.3g mm); headwater MAE %.2f %% (raw %.2f %%), nested %.2f %% (raw %.2f %%), as %s's gate line; the in-sample coefficients equal fits.rds$wb$coef.",
            p1_ann, base[["hw"]], raw_s[["hw"]], base[["nes"]], raw_s[["nes"]], basename(f_val)),
    sprintf("parity 2: the indicator shares through this path equal cal's at every gauge (largest difference %.3g).", p2_diff),
    sprintf("the zone raster equals layers.tif's zone on the analysis mask; the DEM equals its elev there (largest difference %.3g m, no cell where only one has a value).",
            dem_off),
    "assertion (a): those shares through zc_frame() give cv_ann and the same MAEs.",
    sprintf("assertion (b): every width's shares and zp columns keep the indicator's sums at every gauge (largest difference %.3g); %d of %d gauges lie wholly in zoned ground.",
            max(b_diff), sum(whole), nrow(cal)),
    "assertion (c): parity 1's coefficients.",
    sprintf("parity 3: check B's seven-trait line, from %s's own code by parse(), reproduces %s:", f_sb, basename(f_sbr)),
    paste0("  ", b_line("full", b7)),
    sprintf("slope and solar exposure: filled from neighbours on %d and %d mask cells (fill passes: %d).",
            terr_fill$filled[["slope"]], terr_fill$filled[["solar"]], terr_fill$passes),
    "",
    "## 2. The baseline (the held-out balance as shipped)",
    "",
    sprintf("headwater MAE %.2f %%, nested %.2f %%, small %.2f %%; small gauges' median error %+.1f %%; gate: %s.",
            base[["hw"]], base[["nes"]], base[["small"]], base[["med_small"]], gate_base$arm),
    "",
    "## 3. Blending",
    "",
    sprintf("Step pairs: %d edge-sharing cell pairs on the mask across zone lines whose shipped adjustments differ; %d more left out with equal shipped adjustments, %d of them between two zones that both carry no adjustment.",
            nrow(pr$pairs), pr$n_equal, n_none),
    sprintf("Shipped step statistic (median absolute difference in adjustment across a pair): %.2f mm.", step_ship),
    "",
    sprintf("%-6s %7s %7s %7s %8s %8s %6s %-9s %7s  %-4s %-4s %-4s %-4s  %s", "width", "hw MAE", "nes MAE", "sm MAE",
            "sm med", "step mm", "share", "gate", "floored", "A1", "A2", "A3", "A4", "verdict"))
say(sprintf("%-6s %7.2f %7.2f %7.2f %+7.1f%% %8.2f %6s %-9s %7d", "0 km", base[["hw"]], base[["nes"]], base[["small"]],
            base[["med_small"]], step_ship, "1.00", gate_base$arm, 0L))
for (k in names(res_w)) {
  r <- res_w[[k]]
  v <- v_w[[k]]
  say(sprintf("%-6s %7.2f %7.2f %7.2f %+7.1f%% %8.2f %6.2f %-9s %7d  %-4s %-4s %-4s %-4s  %s",
              sprintf("%g km", zc_widths_km[names(res_w) == k]), r$score[["hw"]], r$score[["nes"]], r$score[["small"]],
              r$score[["med_small"]], steps[[k]], v$step_ratio, r$gate$arm, r$n_floored, v$tests[["A1"]], v$tests[["A2"]],
              v$tests[["A3"]], v$tests[["A4"]], if (v$pass) "passes" else "fails"))
}
say("",
    sprintf("Pooled zones (fewer than 8 dominant gauges, no adjustment under '%s'): shipped %s; %s.", fixed_variant,
            paste(sort(fits$wb$pooled), collapse = " "),
            paste(sprintf("%s %s", names(res_w), vapply(res_w, function(r) paste(sort(r$pooled), collapse = " "), "")),
                  collapse = "; ")),
    sprintf("Verdict: %s.", blend_verdict),
    "",
    "## 4. Check B' and the trait regression",
    "",
    sprintf("%-10s %9s %18s   %-21s %-21s  %s", "model", "small med", "90 % interval", "small MAE base->corr",
            "larger MAE base->corr", "verdict"),
    b_line("7 traits", b7),
    b_line("9 traits", b9),
    sprintf("traits: %s", paste(traits9, collapse = ", ")),
    sprintf("Check B' reads \"%s\"; %s.", b9$verdict$verdict, trait_verdict))
if (!is.null(trait_res)) {
  say(sprintf("nested trait regression: headwater MAE %.2f %%, nested %.2f %%, small %.2f %%, small median %+.1f %%; gate %s; floored responses %d; T1 %s, T2 %s, T3 %s.",
              trait_res$score[["hw"]], trait_res$score[["nes"]], trait_res$score[["small"]], trait_res$score[["med_small"]],
              trait_res$gate$arm, trait_res$n_floored, trait_res$verdict$tests[["T1"]], trait_res$verdict$tests[["T2"]],
              trait_res$verdict$tests[["T3"]]))
}
if (!is.null(both_res)) {
  say(sprintf("both together (%g km and the trait stage, deciding nothing): headwater %.2f %%, nested %.2f %%, small %.2f %%, small median %+.1f %%; gate %s.",
              best_w, both_res$score[["hw"]], both_res$score[["nes"]], both_res$score[["small"]],
              both_res$score[["med_small"]], both_res$gate$arm))
}
say("",
    "## 5. The isolines across each zone line (described, deciding nothing)",
    "",
    sprintf("Strips: the cells of each zone within %g km of the other, on the mask, where the isoline TIN has a value; each column is the first zone's strip mean minus the second's (mm). Raw is P - AET (cfu); shipped is raw plus the shipped adjustment, cell by cell and unfloored. * fewer than %d cells in a strip, not read.",
            zc_strip_km, zc_strip_min_cells),
    "",
    sprintf("%-7s %6s %6s %8s %8s %8s", "zones", "n a", "n b", "isoline", "raw", "shipped"))
for (i in seq_len(nrow(bands))) {
  x <- bands[i, ]
  say(sprintf("%02d|%02d%s %6d %6d %8s %8s %8s", x$lo, x$hi, if (x$read) " " else "*", x$n_a, x$n_b,
              ifelse(is.na(x$iso), "-", sprintf("%+8.0f", x$iso)), ifelse(is.na(x$raw), "-", sprintf("%+8.0f", x$raw)),
              ifelse(is.na(x$bal), "-", sprintf("%+8.0f", x$bal))))
}
rd <- bands[bands$read, ]
say("",
    sprintf("Over the %d lines read: median |step| isoline %.0f mm, raw %.0f mm, shipped %.0f mm.", nrow(rd),
            stats::median(abs(rd$iso)), stats::median(abs(rd$raw)), stats::median(abs(rd$bal))),
    "",
    "## Verdicts",
    "",
    sprintf("- Blending: %s.", blend_verdict),
    sprintf("- Trait regression: %s.", trait_verdict))
writeLines(out, report)
message("wrote ", report)
