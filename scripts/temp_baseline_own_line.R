# The baseline frame's gauges that sit off their watershed's own line (#351, move 46): what they
# sit on, what the river's own segment would give them, and how far each pool's scores move.
#
#   Rscript scripts/temp_baseline_own_line.R
#
# A measurement, not a step of the baseline: it changes no frame, no score and no published tree,
# and no code list names it. It is the record of one frame, own_line_frame, and refuses another.
#
# Off its own line: the segment wet_station_snap() gave the gauge fails routed_own_line_sql
#   (scripts/pcic_routed_lib.R), so the stream-to-watershed lookup gives it the polygon of
#   another line. The snap picks by upstream area, so the polygon is the river's; the segment is
#   whichever nearby stream's nearest point falls in it.
# The river's own segment: own_line_pick(), the nearest segment within the snap's distance that
#   is on the stream the gauge's name gives, passes the own-line test, has a lookup polygon and
#   an upstream area within the snap's tolerance of the gauge's.
# Arrangements, each scored in the gauge pool (scripts/temp_baseline.R, whose scoring is top-level
#   code and is restated here) and in the logger pool (tbl_frame() and tbl_score()):
#   as it is; the failing gauges on the river's own segment; the failing gauges dropped.
# First it must reproduce both committed reports' statistics and verdicts, else it stops.
# Moved (the owner's bar, move 46's plan gate, 2026-12-19, set before any score was read here): a
#   rule statistic that prints differently from its committed report, one decimal for the gauges
#   and two for the loggers, or a verdict whose words change.
#
# WET_OWN_LINE_PLANT=1 scores one planted error instead, one trait of one gauge 1 % off, which
# must move that gauge's own error and the unrounded statistics; it writes no report.
#
# Needs what scripts/temp_baseline_loggers.R needs, its cached inputs (never read afresh here),
# the pinned HYDAT release, the published manifest and parts (HTTPS), and the upstream means at
# the river segments' polygons. Writes data/checks/temp_baseline_own_line.txt, byte-identical on
# a rerun against one published build.

tb_lib <- "scripts/temp_baseline_lib.R"
tb_lib_md5 <- tools::md5sum(tb_lib)
source("scripts/temp_baseline_lib.R")
lib <- "scripts/temp_baseline_loggers_lib.R"
lib_md5 <- tools::md5sum(lib)
source(lib)
code <- tbl_code_load(lib_md5, tb_lib_md5)
source("scripts/station_sources_lib.R")         # stream_of()
source("scripts/station_regulation_lib.R")      # rg_sql_snap
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)

own_line_frame <- "df0de9be8a"
own_line_off <- c("08KH006", "08MH141", "08NM050")  # the gauges #351 names, held to the enumeration below
own_line_digits <- c(gauge = 1L, logger = 2L)       # the bar: the decimals each committed report prints
own_line_report <- file.path("data", "checks", "temp_baseline_own_line.txt")
plant <- identical(Sys.getenv("WET_OWN_LINE_PLANT"), "1")

# The river's own segment for one gauge, from the segments near it (`cand`: linear_feature_id,
# gnis_name, distance_m, own_line, watershed_feature_id, upstream_area_km2): the row of the
# nearest one on the stream `name` gives, on its watershed's own line, with a polygon and an
# upstream area within `max_dev` of `area_km2`; ties by linear_feature_id. None is a stop.
own_line_pick <- function(cand, name, area_km2, max_dev) {
  stream <- stream_of(name)
  named <- !is.na(cand$gnis_name)
  on <- rep(FALSE, nrow(cand))
  on[named] <- nzchar(stream) & stream_of(cand$gnis_name[named]) == stream
  area_ok <- abs(cand$upstream_area_km2 / area_km2 - 1) <= max_dev
  ok <- which(on & cand$own_line %in% TRUE & !is.na(cand$watershed_feature_id) & area_ok %in% TRUE)
  if (!length(ok)) stop("no segment of ", stream, " near ", name, " is the river's own", call. = FALSE)
  cand[ok[order(cand$distance_m[ok], cand$linear_feature_id[ok])][1], , drop = FALSE]
}

# ---- the frame, the committed reports and the logger inputs -----------------------------------
fr <- tb_frame_read()
if (!identical(fr$key, own_line_frame)) {
  stop("this is the record of frame ", own_line_frame, ", not ", fr$key, call. = FALSE)
}
tb_recovery_first(fr, code$gauge)
rl <- new.env()
tb_take("scripts/temp_baseline_loggers.R", c("rule_file", "rule_commit"), rl)
rule_md5 <- tk$held_md5(rl$rule_file, rl$rule_commit)
rep_gauge <- file.path("data", "checks", "temp_baseline.txt")
rep_logger <- file.path("data", "checks", "temp_baseline_loggers.txt")
stopifnot(tb_committed(rep_gauge), tb_committed(rep_logger))
tbl_inputs_fixed(fr$key, rep_gauge)
gs <- readRDS(file.path("data", "temp_baseline", sprintf("scores_%s.rds", fr$key)))
stopifnot(identical(gs$frame, fr$key), identical(gs$code, code$gauge))

sites <- tbl_sites()
placed <- sites[sites$placed, ]
sql <- tbl_segments_sql(placed$linear_feature_id, tk$routed_own_line_sql)
key <- tbl_key(sql)
f_in <- file.path("data", "temp_baseline", "loggers", sprintf("inputs_%s.rds", key))
if (!file.exists(f_in)) stop("the logger pool's inputs are not here: ", f_in, call. = FALSE)
in_md5 <- unname(tools::md5sum(f_in))
if (!any(readLines(rep_logger) == sprintf("logger inputs: %s md5 %s", basename(f_in), in_md5))) {
  stop(f_in, " is not the file ", rep_logger, " names", call. = FALSE)
}
inputs <- readRDS(f_in)
tbl_inputs_whole(inputs, key, placed)

st <- fr$stations
key_dir <- tk$wb_key_dir()
stopifnot(identical(basename(key_dir), fr$provenance$run))
gl <- readRDS(file.path("data", "wb_small_basin", fr$provenance$glacier))
lk <- readRDS(file.path("data", "temp_baseline", fr$provenance$lake))
out_dir <- file.path("data", "temp_baseline", "own_line")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
up_sites <- tk$upstream_read(sort(unique(stats::na.omit(inputs$segments$watershed_feature_id))), key_dir, out_dir)

# ---- what every kept gauge sits on ------------------------------------------------------------
conn <- DBI::dbConnect(
  RPostgres::Postgres(),
  host = Sys.getenv("WET_PGHOST", "localhost"),
  port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
  dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
  user = Sys.getenv("WET_PGUSER", "postgres"),
  password = Sys.getenv("WET_PGPASSWORD", "postgres"),
  connect_timeout = 10
)
ids_sql <- function(x) paste(sprintf("%.0f", sort(unique(x))), collapse = ", ")
# a segment, its lookup polygon and the own-line test, in halves and whole
seg_cols <- sprintf("
  s.linear_feature_id::double precision AS linear_feature_id, s.gnis_name, s.edge_type, s.stream_order,
  s.blue_line_key, s.length_metre, s.wscode_ltree::text AS seg_wscode, s.localcode_ltree::text AS seg_localcode,
  s.blue_line_key = s.watershed_key AS main_line, s.wscode_ltree = w.wscode_ltree AS same_code, %s AS own_line,
  l.watershed_feature_id, w.wscode_ltree::text AS wscode, w.localcode_ltree::text AS localcode,
  w.watershed_group_code, u.upstream_area_ha / 100 AS upstream_area_km2,
  EXISTS (SELECT 1 FROM whse_basemapping.fwa_stream_networks_mainflow_tree t
          WHERE t.linear_feature_id = s.linear_feature_id) AS on_tree", tk$routed_own_line_sql)
seg_from <- "
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  LEFT JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
  LEFT JOIN whse_basemapping.fwa_watersheds_upstream_area u USING (watershed_feature_id)"
seg <- DBI::dbGetQuery(conn, sprintf(
  "SELECT %s FROM whse_basemapping.fwa_stream_networks_sp s %s WHERE s.linear_feature_id IN (%s)
   ORDER BY s.linear_feature_id, l.watershed_feature_id", seg_cols, seg_from, ids_sql(st$linear_feature_id)))
stopifnot(!anyDuplicated(seg$linear_feature_id))
seg <- seg[match(st$linear_feature_id, seg$linear_feature_id), ]
for (v in c("watershed_feature_id", "wscode", "localcode")) {
  if (!isTRUE(all.equal(seg[[v]], st[[v]], tolerance = 0))) stop("fwapg's ", v, " is not the frame's", call. = FALSE)
}
stopifnot(!anyNA(seg$own_line))
off <- st$station_number[!seg$own_line]
if (!identical(sort(off), own_line_off)) {
  stop("the gauges off their own line are ", paste(off, collapse = ", "), ", not ",
       paste(own_line_off, collapse = ", "), call. = FALSE)
}
k <- match(own_line_off, st$station_number)

# ---- the failing gauges: the snap's candidates, and the river's own segment -------------------
snap <- lapply(formals(wet_station_snap)[c("tolerance", "num_features", "max_dev", "lake_dist", "lake_min_ha",
                                           "lake_min_share")], eval)
DBI::dbWriteTable(conn, "rg_st", st[k, c("station_number", "lon", "lat")], temporary = TRUE)
cand <- DBI::dbGetQuery(conn, sprintf(rg_sql_snap, snap$tolerance, as.integer(snap$num_features)))
cand$area_ratio <- cand$upstream_area_km2 / st$drainage_area_gross_km2[match(cand$station_number, st$station_number)]
cand <- cand[order(cand$station_number, cand$distance_m, cand$linear_feature_id), ]
near <- DBI::dbGetQuery(conn, sprintf("
  WITH p AS (SELECT station_number, ST_Transform(ST_SetSRID(ST_MakePoint(lon, lat), 4326), 3005) AS pt FROM rg_st)
  SELECT p.station_number, ST_Distance(s.geom, p.pt) AS distance_m,
         s.downstream_route_measure
           + ST_LineLocatePoint(ST_LineMerge(ST_Force2D(s.geom)), p.pt) * s.length_metre AS measure, %s
  FROM p JOIN whse_basemapping.fwa_stream_networks_sp s ON ST_DWithin(s.geom, p.pt, %f) %s
  ORDER BY p.station_number, s.linear_feature_id, l.watershed_feature_id", seg_cols, snap$tolerance, seg_from))
river <- do.call(rbind, lapply(k, function(i) {
  own_line_pick(near[near$station_number == st$station_number[i], ], st$station_name[i],
                st$drainage_area_gross_km2[i], snap$max_dev)
}))
stopifnot(identical(river$station_number, own_line_off))
river$area_ratio <- river$upstream_area_km2 / st$drainage_area_gross_km2[k]
river$lake <- wet:::wet_snap_lake(conn, st[k, ], river, river, snap$lake_dist, snap$lake_min_ha,
                                  c(snap$lake_min_share, 1 + snap$max_dev))
# the river's nearest own segment inside the polygon the frame already uses, where there is one
same_poly <- vapply(seq_along(k), function(j) {
  x <- near[near$station_number == own_line_off[j] & near$watershed_feature_id %in% st$watershed_feature_id[k[j]], ]
  r <- tryCatch(own_line_pick(x, st$station_name[k[j]], st$drainage_area_gross_km2[k[j]], snap$max_dev),
                error = function(e) NULL)
  if (is.null(r)) "none" else sprintf("%.0f, %.1f m", r$linear_feature_id, r$distance_m)
}, "")
# the area of the snapped segment's own stream, where its code is not its polygon's
own_stream <- vapply(k, function(i) {
  if (seg$same_code[i]) return("the river's code: no polygon of its own")
  a <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n, sum(area_ha) / 100 AS km2 FROM whse_basemapping.fwa_watersheds_poly
     WHERE wscode_ltree <@ '%s'::ltree", seg$seg_wscode[i]))
  sprintf("%s: %d polygons, %.2f km2", seg$seg_wscode[i], a$n, a$km2)
}, "")
DBI::dbDisconnect(conn)

# ---- traits at the river's own segment, by the frame's recipe ---------------------------------
traits_at <- function(d) {
  up <- tk$upstream_read(d$watershed_feature_id, key_dir, out_dir)
  i <- match(d$watershed_feature_id, up$watershed_feature_id)
  cols <- setdiff(names(up), "watershed_feature_id")
  d[cols] <- up[i, cols]
  d$area_km2 <- d$upstream_area_m2 / 1e6
  d$log_area <- log10(d$area_km2)
  yes <- rep(TRUE, nrow(d))
  d$glacier <- tk$cover(gl, "glacier_m2", d$wscode, d$localcode, d$upstream_area_m2, yes)
  d$lake_cover <- tk$cover(lk, "lake_m2", d$wscode, d$localcode, d$upstream_area_m2, yes)
  d
}
cols_trait <- c("area_km2", "bc_fraction", "coverage", tb_traits)
again <- traits_at(st[k, c("station_number", "watershed_feature_id", "wscode", "localcode")])
for (v in cols_trait) {
  if (!isTRUE(all.equal(again[[v]], st[[v]][k], tolerance = 0))) stop("the recipe does not remake ", v, call. = FALSE)
}
river <- traits_at(river)
stopifnot(all(is.finite(as.matrix(river[cols_trait]))), all(river$bc_fraction >= tk$min_frac),
          all(river$coverage >= tk$min_frac))

# ---- published flow at both segments, beside the gauge's own ----------------------------------
cat_pub <- wet_catalog()
flow_ids <- c(st$linear_feature_id[k], river$linear_feature_id)
q <- wet_segment_monthly(NULL, flow_ids, groups = sort(unique(seg$watershed_group_code[k])), catalog = cat_pub)
q <- q[q$month == 0 & q$pick %in% TRUE, ]
q_at <- function(id) q$q_m3s[match(id, q$linear_feature_id)]
src_at <- function(id) q$source[match(id, q$linear_feature_id)]
source("scripts/wb_fit_lib.R")  # wb_release(), wb_hydat()
stopifnot(identical(wb_release(), fr$provenance$release))
hydat <- wb_hydat(wb_release())
con <- wet:::wet_hydat_connect(hydat)
years <- wet:::wet_complete_years(con, own_line_off, 1981:2010, 20)
DBI::dbDisconnect(con)
g <- st[k[own_line_off %in% years$station_number], "station_number", drop = FALSE]
attr(g, "years") <- split(years$year, years$station_number)
obs <- wet_station_monthly(g, hydat)
obs <- obs[obs$month == 0, ]
i <- match(own_line_off, obs$station_number)
flow <- data.frame(station = own_line_off, snapped = st$linear_feature_id[k], q_snapped = q_at(st$linear_feature_id[k]),
                   source = src_at(st$linear_feature_id[k]), river = river$linear_feature_id,
                   q_river = q_at(river$linear_feature_id), source_river = src_at(river$linear_feature_id),
                   q_gauge = obs$q_m3s[i], years = obs$n_years[i])

# ---- the gauge pool's scoring, as scripts/temp_baseline.R does it ------------------------------
stamp("the gauges' own fits")
fi <- fill_load(fill_files(file.path("data", "temp_fill")))
prep <- wet:::wet_fill_prepare(fi$water[fi$water$station_number %in% st$station_number, ],
                               fi$air[fi$air$id %in% st$station_number, ],
                               stats::setNames(substr(st$station_number, 1, 3), st$station_number), NULL, NULL, 365,
                               0.1^2)
own_all <- t(vapply(st$station_number, function(s) prep$open[[s]]$par, numeric(3)))
stopifnot(isTRUE(all.equal(unname(own_all), unname(as.matrix(fr$fit[c("a1", "a2", "a3")])), tolerance = 1e-12)))
obs_gsdd <- lapply(stats::setNames(st$station_number, st$station_number), function(s) {
  y <- fr$truth$year[fr$truth$station_number == s]
  list(years = y, gsdd = tb_gsdd_observed(prep$series[[s]], y, gsdd_year))
})
gauge_pool <- function(a) {
  s <- a$stations$station_number
  th <- tb_theta(own_all[s, ])
  runs <- list(benchmark = th)
  for (p in tb_pools) {
    cv <- tb_cv(tbl_x(a$stations), th, a$stations$fold, a$related, p)
    for (m in tb_methods) runs[[paste(p, m)]] <- cv[[m]]$mean
  }
  sc <- do.call(rbind, lapply(seq_along(s), function(i) {
    z <- prep$series[[s[i]]]
    o <- obs_gsdd[[s[i]]]
    do.call(rbind, lapply(names(runs), function(w) {
      cbind(station_number = s[i], run = w,
            tb_score(z, tb_run(z, tb_theta_inv(runs[[w]][i, , drop = FALSE])[1, ]), o$years, gsdd_year),
            gsdd_obs = o$gsdd)
    }))
  }))
  tbl_gauge_pool(list(scores = sc))
}

# ---- the arrangements ---------------------------------------------------------------------------
rel <- new.env()
tb_take("scripts/wb_cv_lib.R", "share_related", rel)
# folds and related pairs made again from the stations, as scripts/temp_baseline_traits.R makes them
arrange <- function(stations) {
  rownames(stations) <- NULL
  f <- wet_cv_folds(data.frame(station_number = stations$station_number, wscode = stations$wscode,
                               localcode = stations$localcode, upstream_area_km2 = stations$area_km2))
  stations[c("fold", "nesting", "leak_up", "leak_down")] <- f[c("fold", "nesting", "leak_up", "leak_down")]
  r <- rel$share_related(stations)
  dimnames(r) <- list(stations$station_number, stations$station_number)
  list(stations = stations, related = r,
       fit = fr$fit[match(stations$station_number, fr$fit$station_number), ])
}
on_river <- st
cols_move <- c("linear_feature_id", "watershed_feature_id", "wscode", "localcode", "distance_m", "area_ratio", "lake",
               cols_trait)
on_river[k, cols_move] <- river[cols_move]
arr <- list("as it is" = arrange(st), "on the river's own segment" = arrange(on_river),
            "dropped" = arrange(st[-k, ]))
stopifnot(identical(arr[[1]]$related, fr$related), isTRUE(all.equal(arr[[1]]$stations, st, tolerance = 0)))
if (plant) {
  bad <- st
  bad$elev[k[1]] <- 1.01 * bad$elev[k[1]]
  arr <- list("as it is" = arr[[1]], planted = arrange(bad))
}
score <- function(nm) {
  stamp("scoring: ", nm)
  a <- arr[[nm]]
  gauge <- gauge_pool(a)
  f <- tbl_frame(sites, inputs$segments, up_sites, gl, lk, a$stations, inputs$water, inputs$air, tk)
  list(gauge = gauge, verdict = tb_verdict(gauge$scores, gauge$benchmark), logger = tbl_score(f, a, gauge, tk))
}
# the first arrangement must give the committed reports before another is scored
res <- list()
res[["as it is"]] <- score("as it is")

# ---- the reproduction -----------------------------------------------------------------------------
runs <- tbl_run_names()
# the statistic each run prints in a report's "Scores by run" table, as text
printed <- function(report) {
  x <- readLines(report)
  i <- grep("^ +run gsdd_mae ", x)
  stopifnot(length(i) == 1L)
  row <- trimws(x[i + seq_along(runs)])
  nm <- substr(row, 1, nchar(runs))
  stopifnot(identical(nm, runs))
  stats::setNames(sub(" .*$", "", trimws(substring(row, nchar(runs) + 1))), runs)
}
f_of <- function(x, d) formatC(x, format = "f", digits = d)
stat_of <- function(r) list(gauge = r$gauge$statistic[runs], logger = r$logger$stat$statistic[runs])
was <- list(gauge = printed(rep_gauge), logger = printed(rep_logger))
words <- function(x) trimws(gsub(" +", " ", gsub("[+-]?[0-9]+([.][0-9]+)?", "#", x)))
base <- stat_of(res[[1]])
text_of <- function(r) list(gauge = r$verdict$text, logger = r$logger$verdict$text)
for (p in names(base)) {
  bad <- f_of(base[[p]], own_line_digits[[p]]) != was[[p]]
  rep_p <- c(gauge = rep_gauge, logger = rep_logger)[[p]]
  if (any(bad) || !all(text_of(res[[1]])[[p]] %in% readLines(rep_p))) {
    stop("the committed report ", rep_p, " is not reproduced: ", paste(runs[bad], collapse = ", "), call. = FALSE)
  }
}
stopifnot(isTRUE(all.equal(unname(base$gauge), gs$summary$gsdd_mae[match(runs, gs$summary$run)], tolerance = 1e-12)))
stamp("both committed reports reproduced")
for (nm in names(arr)[-1]) res[[nm]] <- score(nm)

if (plant) {
  s <- own_line_off[1]
  e <- vapply(res, function(r) r$gauge$by_station[s, "blocked regression"], 0)
  d <- lapply(names(base), function(p) stat_of(res$planted)[[p]] - base[[p]])
  message(sprintf("planted 1 %% of elev at %s: its blocked regression error %.4f, was %.4f", s, e[[2]], e[[1]]))
  message("gauge statistics moved by ", paste(signif(d[[1]], 3), collapse = ", "))
  message("logger statistics moved by ", paste(signif(d[[2]], 3), collapse = ", "))
  stopifnot(e[[1]] != e[[2]], all(d[[1]][paste(tb_pools, "regression")] != 0),
            all(d[[2]][paste(tb_pools, "regression")] != 0), d[[1]][["benchmark"]] == 0)
  message("PLANT SEEN")
  quit(save = "no")
}

# ---- the report -------------------------------------------------------------------------------------
fmt <- function(x, digits = 4) utils::capture.output(print(x, row.names = FALSE, digits = digits))
moved <- function(nm) {
  now <- stat_of(res[[nm]])
  hit <- unlist(lapply(names(now), function(p) {
    b <- f_of(now[[p]], own_line_digits[[p]]) != was[[p]]
    c(if (any(b)) paste0(p, " pool: ", paste(tbl_short(runs[b]), collapse = ", ")),
      if (!identical(words(text_of(res[[nm]])[[p]]), words(text_of(res[[1]])[[p]]))) paste(p, "pool: verdict words"))
  }))
  if (length(hit)) paste0("moved (", paste(hit, collapse = "; "), ")") else "not moved"
}
block <- function(nm) {
  r <- res[[nm]]
  now <- stat_of(r)
  tab <- data.frame(run = tbl_short(runs))
  for (p in names(now)) {
    tab[[p]] <- f_of(now[[p]], own_line_digits[[p]])
    if (nm != "as it is") tab[[paste0(p, "_diff")]] <- f_of(now[[p]] - base[[p]], 4)
  }
  tr <- r$logger$verdict$transfer
  c(sprintf("## %s: %d gauges, %d truth station-years; %d logger sites scored", nm, nrow(arr[[nm]]$stations),
            sum(fr$truth$station_number %in% rownames(r$gauge$by_station)), r$logger$verdict$n_sites),
    fmt(tab), "Gauge pool:", paste0("  ", r$verdict$text), "Logger pool:", paste0("  ", r$logger$verdict$text),
    sprintf("transfer unrounded: %s blocked, %s leak-free", f_of(tr$diff[[1]], 4), f_of(tr$diff[[2]], 4)),
    if (nm != "as it is") sprintf("By the bar: %s", moved(nm)), "")
}
where <- data.frame(station = own_line_off, name = st$station_name[k], segment = st$linear_feature_id[k],
                    edge = seg$edge_type[k], order = seg$stream_order[k], metres = round(seg$length_metre[k]),
                    main_line = seg$main_line[k], same_code = seg$same_code[k], on_tree = seg$on_tree[k],
                    polygon = st$watershed_feature_id[k], distance_m = round(st$distance_m[k], 1),
                    years = st$n_years[k])
to <- data.frame(station = own_line_off, segment = river$linear_feature_id, edge = river$edge_type,
                 order = river$stream_order, on_tree = river$on_tree, polygon = river$watershed_feature_id,
                 distance_m = round(river$distance_m, 1), km2 = round(river$area_km2, 2),
                 gauge_km2 = st$drainage_area_gross_km2[k], ratio = round(river$area_ratio, 4), lake = river$lake,
                 in_frame_polygon = same_poly)
trait_tab <- do.call(rbind, lapply(seq_along(k), function(j) {
  a <- unlist(st[k[j], tb_traits])
  b <- unlist(river[j, tb_traits])
  data.frame(station = own_line_off[j], trait = tb_traits, frame = unname(a), river = unname(b),
             diff = unname(b - a), sd_of_frame = round(unname((b - a) / vapply(st[tb_traits], stats::sd, 0)), 4))
}))
err <- function(nm) round(res[[nm]]$gauge$by_station[own_line_off, ], 2)
er <- rbind(data.frame(station = own_line_off, arrangement = "as it is", err("as it is"), check.names = FALSE),
            data.frame(station = own_line_off, arrangement = "river", err(names(arr)[2]), check.names = FALSE))
names(er) <- tbl_short(names(er))
cand$picked <- cand$linear_feature_id %in% st$linear_feature_id[k]
lines <- c(
  "The baseline frame's gauges off their watershed's own line (#351): what they sit on, and how far the scores move",
  sprintf("frame: %s; gauge code: %s; logger code: %s", fr$key, code$gauge, code$logger),
  sprintf("logger rule as of %s (md5 %s); logger inputs: %s md5 %s", substr(rl$rule_commit, 1, 8), rule_md5,
          basename(f_in), in_md5),
  sprintf("HYDAT %s; province run %s; published discharge parts md5 %s", fr$provenance$release, basename(key_dir),
          wet:::wet_catalog_digest(cat_pub)),
  "",
  sprintf("gauges %d; on their watershed's own line %d; off it %d: %s", nrow(st), sum(seg$own_line), length(off),
          paste(sort(off), collapse = ", ")),
  sprintf("gauges whose segment the main-flow tree does not hold: %s",
          paste(st$station_number[!seg$on_tree], collapse = ", ")),
  "",
  "## Where they sit (main_line and same_code are the two halves of the own-line test)", fmt(where), "",
  "## The snapped segment's own stream", paste0("  ", own_line_off, "  ", own_stream), "",
  sprintf("## The snap's candidates (one a stream, within %g m, %d at most; it takes the area nearest the gauge's)",
          snap$tolerance, as.integer(snap$num_features)),
  fmt(cand[c("station_number", "linear_feature_id", "gnis_name", "distance_m", "watershed_feature_id",
             "upstream_area_km2", "area_ratio", "picked")]), "",
  "## The river's own segment (in_frame_polygon: the river's nearest own segment in the polygon the frame uses)",
  fmt(to, 7), "",
  "## Traits there beside the frame's (sd_of_frame: the difference in standard deviations over the frame's gauges)",
  fmt(trait_tab, 6), "",
  "## Mean annual flow, m3/s: published at each segment, and the gauge's own over its complete years of 1981-2010",
  fmt(flow), "",
  "Moved: a statistic prints differently from its committed report (gauges one decimal, loggers two), or a verdict's",
  "words change. The as-it-is arrangement reproduces both committed reports. _diff is unrounded less as it is.", "",
  unlist(lapply(names(res), block)),
  "## GSDD mean absolute error at the three gauges (degC-days)", fmt(er, 6))
tbl_code_same(code)
writeLines(lines, own_line_report)
cat(lines, sep = "\n")
