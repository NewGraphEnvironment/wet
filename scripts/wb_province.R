# Province topology, sampling and upstream accumulation for the open water
# balance (#11, Phase 3).
#
#   caffeinate -i Rscript scripts/wb_province.R [WORKERS]   # default 4
#
# Reads the Phase 1 inputs (scripts/wb_inputs.R, the #16 snow normals among
# them) and writes, keyed on those
# inputs (gitignored):
#   data/wb/<key>/sample/<WSG>.rds   per-polygon layer means and cover
#   data/wb/<key>/upstream/<CODE>.rds upstream means for every watershed
#   data/wb/<key>/zone_dist.tif        each hydrologic zone's distance, km (#263)
# Zone shares are blended across a band at zone lines (#263, #44): each zone's
# weight falls linearly from 1 at its edge to 0 at half of wet_zone_band_km
# beyond it, and its share is its weight over the sum of weights, from the
# distances in zone_dist.tif (wet_zone_dist() on the unmasked zone raster,
# capped at wet_zone_cap_km, 8-byte floats), computed per group's crop by
# wet_zone_soft() and masked to the analysis mask, as move 16 scored them
# (scripts/wb_zone_candidates.R). The columns keep their names, z<k> (share)
# and zp<k> (share * p_yr). scripts/segment_group.R holds a copy of
# sample_group(), held equal by tests/testthat/test-sample_group_copy.R.
# The run log (stdout/stderr, e.g. data/wb/province_run.log) is gitignored;
# scripts/wb_validate.R's report is the tracked record.
# Connection from WET_PG* env vars.

devtools::load_all(quiet = TRUE)
workers <- as.integer(commandArgs(trailingOnly = TRUE)[1])
if (is.na(workers)) workers <- 4L
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
pg <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 host = Sys.getenv("WET_PGHOST", "localhost"),
                 port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                 dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                 user = Sys.getenv("WET_PGUSER", "postgres"),
                 password = Sys.getenv("WET_PGPASSWORD", "postgres"))
}
one <- function(d, pattern) {
  f <- list.files(d, pattern, full.names = TRUE)
  if (length(f) != 1) stop("expected one ", pattern, " in ", d, ", found ", length(f))
  f
}
# The climr files differ only by a hash of their variables, so pick them by
# the layers they carry.
climr_with <- function(layer) {
  f <- list.files("data/climr", "^climr_.*\\.tif$", full.names = TRUE)
  f <- f[vapply(f, function(x) layer %in% names(terra::rast(x)), TRUE)]
  if (length(f) != 1) stop("expected one climr file with ", layer, ", found ", length(f))
  f
}
f_in <- c(aet = one("data/cgiar", "^cgiar_aet_c.*\\.tif$"), clim = climr_with("PPT_01"),
          dem = one("data/dem", "^glo90_.*\\.tif$"), hz = one("data/hydz", "^hydz_.*\\.tif$"),
          tx = climr_with("Tmax_01"), tc = one("data/terraclimate", "^tc_19812010_.*\\.tif$"),
          lc = one("data/landcover", "^lc2020_frac_.*\\.tif$"),
          m16 = one("data/mod16", "^mod16_.*\\.tif$"),
          snow = one("data/snow", "^snow_19812010_.*\\.tif$"))
# Each input's name already encodes its content and, since #19, its builder's
# method version, so a builder change reaches the key through basename(f_in).
# The key adds this script's own md5 and that of every package file it calls,
# so a code change never reuses old samples. (The builder files listed below
# are redundant with their method versions but harmless; wet_climr_normals.R
# also holds the hash helpers the key itself uses.)
code_files <- c("scripts/wb_province.R", "R/wet_ws_sample.R", "R/wet_upstream_means.R",
                "R/wet_upstream_sums.R", "R/wet_ws_fetch.R", "R/wet_climr_normals.R",
                "R/wet_pet_hargreaves.R", "R/wet_aet_budyko.R", "R/wet_aet_landcover.R",
                "R/wet_terraclimate_aet.R", "R/wet_landcover_nrcan.R", "R/wet_mod16_aet.R",
                "R/wet_snow_normals.R", "R/wet_mm_to_m3s.R", "R/wet_zone_soft.R",
                "inst/extdata/chapman_table3.csv")
# a missing file would hash as NA and leave the key unchanged
if (!all(file.exists(code_files))) stop("missing: ", paste(code_files[!file.exists(code_files)], collapse = ", "))
code_md5 <- unname(tools::md5sum(code_files))
key <- substr(wet:::wet_md5_text(paste(c(basename(f_in), code_md5), collapse = "|")), 1, 10)
out_dir <- file.path("data", "wb", key)
dir.create(file.path(out_dir, "sample"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "upstream"), recursive = TRUE, showWarnings = FALSE)
stamp("run key ", key)

# ---- derived layers, on the input grid ------------------------------------------------
# in-BC indicator, over whole polygons (not masked)
bc_file <- file.path(out_dir, "in_bc.tif")
if (!file.exists(bc_file)) {
  conn <- pg()
  # in id order: the dissolve's last bits can follow the pieces' order (#76)
  wkt <- DBI::dbGetQuery(conn, "SELECT ST_AsText(geom) wkt FROM whse_basemapping.fwa_bcboundary
                                ORDER BY bcboundary_id")$wkt
  DBI::dbDisconnect(conn)
  g <- terra::rast(f_in[["aet"]])[[1]]
  # stored as ~28,000 subdivided pieces: dissolve first, so a cell split
  # between pieces gets its whole cover
  bc <- terra::project(terra::aggregate(terra::vect(wkt, crs = "EPSG:3005")), "EPSG:4326")
  inbc <- terra::rasterize(bc, g, cover = TRUE, background = 0)
  tmp <- tempfile(fileext = ".tif", tmpdir = out_dir)
  terra::writeRaster(inbc, tmp, datatype = "FLT4S")
  file.rename(tmp, bc_file)
}

lay_file <- file.path(out_dir, "layers.tif")
if (!file.exists(lay_file)) {
  aet <- terra::rast(f_in[["aet"]])
  cl <- terra::rast(f_in[["clim"]])
  dem <- terra::rast(f_in[["dem"]])
  hz <- terra::rast(f_in[["hz"]])
  tx <- terra::rast(f_in[["tx"]])
  tc <- terra::rast(f_in[["tc"]])
  lc <- terra::rast(f_in[["lc"]])
  m16 <- terra::rast(f_in[["m16"]])
  sn <- terra::rast(f_in[["snow"]])
  inbc <- terra::rast(bc_file)
  stopifnot(terra::compareGeom(aet, cl, dem, hz, tx, tc, lc, m16, sn, inbc))
  p_yr <- sum(cl[[sprintf("PPT_%02d", 1:12)]])
  t_yr <- terra::mean(cl[[sprintf("Tave_%02d", 1:12)]])
  xy <- terra::project(terra::vect(terra::crds(aet[[1]], na.rm = FALSE), crs = "EPSG:4326"), "EPSG:3005")
  en <- terra::crds(xy)
  e_km <- aet[[1]]
  terra::values(e_km) <- en[, 1] / 1000
  n_km <- aet[[1]]
  terra::values(n_km) <- en[, 2] / 1000
  lay <- c(p_yr, aet[["aet_yr"]], p_yr - aet[["aet_yr"]], t_yr, dem, e_km, n_km,
           cl[[sprintf("PPT_%02d", 1:12)]], cl[[sprintf("Tave_%02d", 1:12)]],
           aet[[sprintf("aet_%02d", 1:12)]], hz)
  names(lay) <- c("p_yr", "aet_yr", "ro_raw", "t_yr", "elev", "e_km", "n_km",
                  sprintf("ppt_%02d", 1:12), sprintf("tave_%02d", 1:12), sprintf("aet_%02d", 1:12), "zone")
  # one analysis mask: a cell counts only where every one of these layers has a
  # value. It is taken from the #11 layers alone, so the ET-experiment layers
  # below cannot move it (and with it the cgiar baseline).
  bad <- sum(is.na(lay)) > 0
  lay <- terra::mask(lay, bad, maskvalues = TRUE)

  # ET experiment (#15): alternative annual AET, each filled onto the mask
  lat <- terra::init(aet[[1]], "y")
  pet <- lapply(1:12, function(m) {
    wet_pet_hargreaves(tx[[sprintf("Tmax_%02d", m)]], tx[[sprintf("Tmin_%02d", m)]], lat, m)
  })
  pet_yr <- sum(terra::rast(pet))
  fu <- lapply(c(2.6, 1.5, 2.0, 3.5), function(w) wet_aet_budyko(lay[["p_yr"]], pet_yr, w))
  lcv <- wet_aet_landcover(lay[["aet_yr"]], lc, domain = inbc >= 0.5, min_cells = 100, clamp = c(0.25, 4))
  utils::write.csv(lcv$ratio, file.path(out_dir, "lc_ratios.csv"), row.names = FALSE)
  ex <- c(pet_yr, lcv$aet, tc[["aet_tc"]], tc[["ppt_tc"]], fu[[1]], max(lay[["aet_yr"]], fu[[1]]),
          fu[[2]], fu[[3]], fu[[4]])
  names(ex) <- c("pet_yr", "aet_lc", "aet_tc", "ppt_tc", "aet_fu", "aet_cfu", "aet_fu15", "aet_fu20", "aet_fu35")
  ex <- terra::mask(ex, bad, maskvalues = TRUE)
  # TerraClimate has no cell on some coastal ground the 30" grid has: CGIAR
  # AET there (and climr P for the diagnostic TerraClimate P), counted
  n_fill <- unlist(terra::global(is.na(ex) & !bad, "sum"))
  ex[["aet_tc"]] <- terra::cover(ex[["aet_tc"]], lay[["aet_yr"]])
  ex[["ppt_tc"]] <- terra::cover(ex[["ppt_tc"]], lay[["p_yr"]])
  # MOD16 (#18): each cell is its MOD16 mean over its valid part, and the shipped
  # AET (cfu) over the rest, by area. Built from the masked cfu, so it carries
  # the mask. Counted apart: cells MOD16 covers wholly, cells cfu fills wholly
  # (no MOD16) or in part, and the cfu fill in cell-equivalents.
  fr <- terra::mask(terra::ifel(is.na(m16[["frac_mod16"]]), 0, m16[["frac_mod16"]]), bad, maskvalues = TRUE)
  aet_m16 <- terra::ifel(fr > 0, fr * m16[["et_mod16"]] + (1 - fr) * ex[["aet_cfu"]], ex[["aet_cfu"]])
  m16x <- c(aet_m16, max(lay[["aet_yr"]], aet_m16), fr)
  names(m16x) <- c("aet_mod16", "aet_cmod16", "frac_mod16")
  m16x <- terra::mask(m16x, bad, maskvalues = TRUE)
  n_m16 <- unlist(terra::global(c(fr == 1, fr == 0, fr > 0 & fr < 1, 1 - fr), "sum", na.rm = TRUE))
  writeLines(c(sprintf("%s %d", names(ex), n_fill),
               sprintf("aet_mod16 mod16_whole %d", n_m16[[1]]), sprintf("aet_mod16 cfu_whole %d", n_m16[[2]]),
               sprintf("aet_mod16 cfu_part %d", n_m16[[3]]),
               sprintf("aet_mod16 cfu_cell_equivalents %.1f", n_m16[[4]])),
             file.path(out_dir, "ex_filled_cells.txt"))
  # Snow normals (#16), predictors for the monthly shares. ERA5-Land has no
  # cell over the sea, so mask cells it leaves empty are filled from their
  # neighbours, one 3 x 3 mean of the cells already filled per pass, until none
  # is left; counted per layer.
  gap <- is.na(sn) & !bad
  n_snow <- unlist(terra::global(gap, "sum", na.rm = TRUE))
  snf <- sn
  for (k in 0:200) {
    left <- unlist(terra::global(is.na(snf) & !bad, "sum", na.rm = TRUE))
    if (all(left == 0)) break
    if (k == 200) stop("snow normals still missing on ", max(left), " mask cells after 200 fill passes")
    snf <- terra::focal(snf, 3, "mean", na.policy = "only", na.rm = TRUE)
  }
  snx <- terra::mask(snf, bad, maskvalues = TRUE)
  names(snx) <- names(sn)
  write(c(sprintf("%s filled_from_neighbours %d", names(sn), n_snow), sprintf("snow fill_passes %d", k)),
        file.path(out_dir, "ex_filled_cells.txt"), append = TRUE)
  lay <- c(lay, ex, m16x, snx)
  # the mask must not have moved: every layer has a value exactly where the
  # #11 layers all do
  moved <- unlist(terra::global(is.na(lay) != bad, "sum"))
  if (any(moved > 0)) stop("layers off the analysis mask: ", paste(names(lay)[moved > 0], collapse = ", "))
  tmp <- tempfile(fileext = ".tif", tmpdir = out_dir)
  terra::writeRaster(lay, tmp, datatype = "FLT4S")
  file.rename(tmp, lay_file)
}
stamp("layers ", lay_file)

# each zone's distance, from the unmasked zone raster, for the blended shares (#263),
# with the band, cap and share code beside it (zone_dist.txt, read by later scripts)
dist_file <- file.path(out_dir, "zone_dist.tif")
dist_stamp <- file.path(out_dir, "zone_dist.txt")
if (!file.exists(dist_file)) {
  hz <- terra::rast(f_in[["hz"]])
  stopifnot(terra::compareGeom(hz, terra::rast(lay_file)))
  stamp("distances to each zone, capped at ", wet:::wet_zone_cap_km, " km")
  tmp <- tempfile(fileext = ".tif", tmpdir = out_dir)
  wet:::wet_zone_dist(hz, wet:::wet_zone_cap_km, filename = tmp)  # written as 8-byte floats
  if (!file.rename(tmp, dist_file)) stop("could not move ", tmp, " to ", dist_file)
  writeLines(wet:::wet_zone_stamp(), dist_stamp)
}
if (!file.exists(dist_stamp) || !identical(readLines(dist_stamp), wet:::wet_zone_stamp())) {
  stop(dist_stamp, " is missing or names other shares than this tree's wet:::wet_zone_stamp(): the run under ",
       out_dir, " was made with other zone shares; set it aside and run again")
}
stamp("zone distances ", dist_file)

# ---- sampling, one watershed group at a time, in parallel --------------------------------
conn <- pg()
groups <- DBI::dbGetQuery(conn, "
  SELECT watershed_group_code wsg,
         ST_XMin(e) xmin, ST_YMin(e) ymin, ST_XMax(e) xmax, ST_YMax(e) ymax
  FROM (SELECT watershed_group_code, ST_Extent(ST_Transform(geom, 4326)) e
        FROM whse_basemapping.fwa_watershed_groups_poly GROUP BY 1) x
  ORDER BY 1")
DBI::dbDisconnect(conn)
# WET_WB_GROUPS="BULK,SALR" samples only those groups and stops before the
# accumulation: a smoke test that finds a bug in minutes, not an hour in.
only <- strsplit(Sys.getenv("WET_WB_GROUPS"), ",")[[1]]
if (length(only)) groups <- groups[groups$wsg %in% only, ]
todo <- groups[!file.exists(file.path(out_dir, "sample", paste0(groups$wsg, ".rds"))), ]
stamp(nrow(groups), " groups, ", nrow(todo), " to sample with ", workers, " workers")

sample_group <- function(g, lay_file, bc_file, dist_file, out_dir, pg) {
  terra::setGDALconfig("GDAL_CACHEMAX", "256")
  conn <- pg()
  on.exit(DBI::dbDisconnect(conn), add = TRUE)
  t0 <- Sys.time()
  ws <- wet_ws_geom(conn, g$wsg)
  e <- terra::ext(g$xmin - 0.05, g$xmax + 0.05, g$ymin - 0.05, g$ymax + 0.05)
  lay <- terra::crop(terra::rast(lay_file), e, snap = "out")
  base <- lay[[setdiff(names(lay), "zone")]]
  # blended zone shares (#263): every zone with weight in the crop, masked to the
  # analysis mask, zp = share * p_yr. A crop with no cell on the mask has no
  # zone, as the indicator had none, and samples the base layers alone.
  bad <- is.na(lay[["p_yr"]])
  zl <- NULL
  if (isTRUE(unlist(terra::global(!bad, "max")) > 0)) {
    dist <- terra::crop(terra::rast(dist_file), e, snap = "out")
    sh <- terra::mask(wet:::wet_zone_soft(dist, wet:::wet_zone_band_km), bad, maskvalues = TRUE)
    off <- unlist(terra::global(is.na(sh) != bad, "sum"))
    if (any(off > 0)) stop(g$wsg, ": zone shares off the analysis mask at ", max(off), " cells")
    zp <- sh * lay[["p_yr"]]
    names(zp) <- sub("^z", "zp", names(sh))
    zl <- lapply(seq_len(terra::nlyr(sh)), function(i) c(sh[[i]], zp[[i]]))
  }
  st <- if (length(zl)) c(base, terra::rast(zl)) else base
  v <- wet_ws_sample(st, ws, "area")
  inbc <- wet_ws_sample(terra::crop(terra::rast(bc_file), e, snap = "out"), ws, "area")
  v$in_bc <- inbc$value
  v$watershed_group_code <- g$wsg
  f <- file.path(out_dir, "sample", paste0(g$wsg, ".rds"))
  tmp <- tempfile(fileext = ".rds", tmpdir = dirname(f))
  saveRDS(v, tmp)
  file.rename(tmp, f)
  sprintf("%s %d polygons %.0f s", g$wsg, nrow(ws), as.numeric(Sys.time() - t0, units = "secs"))
}

if (nrow(todo)) {
  cl <- parallel::makePSOCKcluster(workers)
  here <- normalizePath(".")
  parallel::clusterCall(cl, function(p) {
    setwd(p)
    suppressMessages(devtools::load_all(quiet = TRUE))
    NULL
  }, here)
  # largest groups first, so the tail is short
  todo <- todo[order(-(todo$xmax - todo$xmin) * (todo$ymax - todo$ymin)), ]
  msgs <- parallel::clusterApplyLB(cl, split(todo, seq_len(nrow(todo))), sample_group,
                                   lay_file = lay_file, bc_file = bc_file, dist_file = dist_file,
                                   out_dir = out_dir, pg = pg)
  parallel::stopCluster(cl)
  writeLines(unlist(msgs), file.path(out_dir, "sample_times.txt"))
}
stamp("sampling done")
if (length(only)) {
  stamp("WET_WB_GROUPS set: stopping before accumulation")
  quit(save = "no")
}

# ---- accumulation, one top-level basin at a time ---------------------------------------------
conn <- pg()
codes <- DBI::dbGetQuery(conn, "
  SELECT DISTINCT subltree(wscode_ltree, 0, 1)::text AS code
  FROM whse_basemapping.fwa_watersheds_poly WHERE nlevel(wscode_ltree) > 0 ORDER BY 1")$code
smp <- NULL
for (code in codes) {
  f <- file.path(out_dir, "upstream", paste0(code, ".rds"))
  if (file.exists(f)) next
  t0 <- Sys.time()
  ws <- wet_ws_fetch(conn, code)
  irr <- wet_upstream_irregular(conn, code)
  # sorted, so the zone columns come in one order whatever the rows' order
  need <- sort(unique(ws$watershed_group_code))
  vals <- lapply(need, function(g) readRDS(file.path(out_dir, "sample", paste0(g, ".rds"))))
  cols <- unique(unlist(lapply(vals, names)))
  vals <- do.call(rbind, lapply(vals, function(v) {
    for (k in setdiff(cols, names(v))) v[[k]] <- 0  # a zone absent from a group has share 0
    v[, cols]
  }))
  vals <- vals[vals$watershed_feature_id %in% ws$watershed_feature_id, ]
  ws$in_bc <- vals$in_bc[match(ws$watershed_feature_id, vals$watershed_feature_id)]
  ws$in_bc[is.na(ws$in_bc)] <- 0
  keep <- setdiff(cols, c("in_bc", "watershed_group_code"))
  up <- wet_upstream_means(ws, vals[, keep], irregular_pairs = irr, extra = "in_bc")
  names(up)[names(up) == "in_bc"] <- "bc_fraction"
  up$wscode <- ws$wscode
  up$localcode <- ws$localcode
  up$area_m2 <- ws$area_m2
  tmp <- tempfile(fileext = ".rds", tmpdir = dirname(f))
  saveRDS(up, tmp)
  file.rename(tmp, f)
  stamp(code, ": ", nrow(ws), " watersheds in ", round(as.numeric(Sys.time() - t0, units = "secs")), " s")
}
DBI::dbDisconnect(conn)
# the marker later scripts require: every basin accumulated
if (all(file.exists(file.path(out_dir, "upstream", paste0(codes, ".rds"))))) {
  writeLines(codes, file.path(out_dir, "upstream", "_complete"))
}
stamp("accumulation done")
