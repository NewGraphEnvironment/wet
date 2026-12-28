# How far the balance's published depth of runoff is from a segment's own, on the segments whose
# lookup polygon is measured further down their river (#388, move 52).
#
#   WET_DATA_ROOT=<data dir> Rscript scripts/segment_depth.R
#   WET_SD_GROUPS=ADMS,ATNA WET_DATA_ROOT=<data dir> Rscript scripts/segment_depth.R   # a trial
#
# The published runoff_mm there is the depth over everything above the polygon's outlet; the segment's
# own is the same fit on the ground above the segment by the main-flow tree
# (scripts/segment_depth_lib.R). The rule the difference is judged by is scripts/segment_depth_rule.R,
# registered at rule_commit before this script existed or any depth was read; another version is
# refused. It measures the published build and changes nothing.
#
# Inputs: the live build's manifest, which must be the one data/checks/discharge_publish_<release>.txt
# names, its fit and group samples (1.5 GB, fetched once into wet's cache, each held to its md5), and
# a database holding the main-flow tree, the lookup and the segments the segment tables were built
# from, by the three md5s data/checks/segment_output_<release>.txt names. The daily shape is not
# published: it is read from <WET_DATA_ROOT>/temp_flow/fit_<province run>_<release>/, whose fits.rds
# must be the published one; without it the daily section reads "not measured".
#
# It stops before any depth is worked out unless every segment's walk gives the tree's own area, and
# before any difference is reported unless the same code at the polygons gives the published monthly
# rows, and the published days of one watershed group, ADMS, where the daily shape is on the machine and
# the run holds that group.
#
# The sums above the segments and at the polygons, and the published rows, are cached under
# <WET_DATA_ROOT>/segment_depth/, keyed on the tree's tables as read, the lookup, the samples and the
# code behind each. The polygons' watershed codes are in no key: the published monthly rows, held on
# every run, are what a change there would miss. From the caches a run takes the minutes reading the
# tree, the lookup and the segments takes. WET_SD_GROUPS names watershed groups
# that reach no other (data/checks/segment_group_closure.txt), and measures only the case in them.
# WET_SD_PLANT puts in a fault that must stop the run, one or two for each stop: `drop` loses one
# group's polygons and `move` gives a polygon to the wrong segment (the walk); `coef` adds 1 mm to
# every zone's intercept (the monthly rows); `area` makes each segment's area 0.1 % larger (the
# segments' annual rows); `day` moves half of 1 January's water to the next day (the published
# days). A trial or a planted run reports to <WET_DATA_ROOT>/logs/388/, never data/checks/; a trial
# caches apart, and a planted run shares only the caches its fault does not reach.
#
# Writes data/checks/segment_depth_<release>.txt, byte-identical on a rerun.

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")
source("scripts/pcic_routed_lib.R")  # routed_own_line_sql
source("scripts/segment_lut_area_lib.R")
source("scripts/segment_flow_lib.R")
source("scripts/discharge_publish_lib.R")  # publish_fit_lines()
source("scripts/segment_depth_rule.R")
source("scripts/segment_depth_lib.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
fmt_n <- function(x) formatC(x, format = "d", big.mark = ",")
root <- Sys.getenv("WET_DATA_ROOT", "data")
release <- wb_shipped_release
tol <- 1e-9
day_group <- "ADMS"  # whose published days are made again
trial <- strsplit(Sys.getenv("WET_SD_GROUPS"), ",")[[1]]
plant <- Sys.getenv("WET_SD_PLANT")
if (!plant %in% c("", "drop", "move", "coef", "area", "day")) {
  stop("WET_SD_PLANT is drop, move, coef, area or day, not ", plant)
}
apart_run <- length(trial) > 0 || nzchar(plant)
f_report <- if (apart_run) {
  file.path(root, "logs", "388", sprintf("segment_depth_%s.txt", paste(c(plant[nzchar(plant)], trial), collapse = "_")))
} else {
  wb_report("segment_depth", release)
}
cache <- file.path(root, "segment_depth")
for (d in c(dirname(f_report), cache)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
unlink(f_report)

# ---- the code, the rule and the builds ---------------------------------------------------------------
git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
f_rule <- "scripts/segment_depth_rule.R"
rule_commit <- "17b12842bdd9de203bb9af0bb594469a865d4ccc"
if (!identical(git("rev-parse", paste0(rule_commit, ":", f_rule)), git("hash-object", "--no-filters", "--", f_rule))) {
  stop(f_rule, " is not the rule registered at ", substr(rule_commit, 1, 8))
}
invisible(git("merge-base", "--is-ancestor", rule_commit, "HEAD"))
dirty <- git("status", "--porcelain", "--", "R", "scripts")
if (length(dirty)) stop("commit these first:\n", paste(dirty, collapse = "\n"))
at_head <- function(f) {
  x <- git("show", paste0("HEAD:", f))
  if (any(grepl("FAIL", x))) stop(f, " names a failed check")
  x
}
rep_seg <- at_head(wb_report("segment_output", release))
rep_day <- at_head(wb_report("segment_daily_output", release))

cat_q <- wet_catalog()
digest <- wet_catalog_digest(cat_q)
rep_pub <- at_head(wb_report("discharge_publish", release))
if (!any(grepl(paste("live parts md5", digest), rep_pub, fixed = TRUE)) || !all(publish_fit_lines(cat_q) %in% rep_pub)) {
  stop("the live build's parts (md5 ", digest, "), fit or receipt are not those its tracked report names")
}
pfit <- attr(cat_q, "fit")
bal <- attr(cat_q, "source_provenance")$wet_balance
run <- pfit$province_run
if (!identical(c(pfit$release, bal$fit_release, bal$province_run), c(release, release, run))) {
  stop("the live build's fit is not release ", release, "'s on one province run")
}
if (!any(grepl(sprintf("fit %s, province run %s, scoring code %s", release, run, pfit$score_code_md5), rep_seg, fixed = TRUE))) {
  stop("the segment tables' report names another fit")
}
files <- pfit$files
files$dataset <- paste0(attr(cat_q, "id"), "/fit")
files$group <- sub("^fit/sample/part-([A-Z]{4})\\.parquet$", "\\1", files$key)
fetch <- function(i) wet:::wet_part_fetch(files[i, ], tools::R_user_dir("wet", "cache"))
fits <- readRDS(fetch(which(files$role == "fits")))
stopifnot(identical(fits$code_md5, pfit$score_code_md5), identical(fits$release, release))
f_shape <- file.path(root, "temp_flow", sprintf("fit_%s_%s", run, release), c("fits.rds", "shape_daily.rds"))
shape <- NULL
if (all(file.exists(f_shape))) {
  if (!identical(unname(tools::md5sum(f_shape[1])), files$md5[files$role == "fits"])) {
    stop(f_shape[1], " is not the published fit")
  }
  shape <- readRDS(f_shape[2])
  if (!identical(shape$method, "donor") || !identical(shape$code_md5, fits$code_md5) ||
        !identical(shape$release, release) || !identical(shape$aet, fits$aet) ||
        !any(grepl(paste("shape code", shape$shape_code_md5), rep_day, fixed = TRUE))) {
    stop(f_shape[2], " is not the shape the published days were made with")
  }
}
if (plant == "day") {
  if (is.null(shape) || (length(trial) && !day_group %in% trial)) stop("WET_SD_PLANT=day needs the daily shape and ", day_group)
  shape$fit$w[, 2] <- shape$fit$w[, 2] + shape$fit$w[, 1] / 2
  shape$fit$w[, 1] <- shape$fit$w[, 1] / 2
}
if (plant == "coef") fits$wb$coef$a <- fits$wb$coef$a + 1  # 1 mm, in every zone: a trial holds few

# ---- the database --------------------------------------------------------------------------------------
pg <- function() {
  conn <- DBI::dbConnect(
    RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")), dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"), password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10, bigint = "numeric"
  )
  invisible(DBI::dbExecute(conn, "SET default_transaction_read_only = on"))
  conn
}
pg_ids <- function(x) paste0("{", paste(sprintf("%.0f", x), collapse = ","), "}")
# the tree's tables, read by a process of their own while the segments are read by group
read_tree <- function(pg) {
  conn <- pg()
  on.exit(DBI::dbDisconnect(conn))
  list(
    tree = DBI::dbGetQuery(conn, "SELECT linear_feature_id AS id, downstream_id AS dn, depth, upstream_area_ha AS area_ha
      FROM fwapg.mainflow_tree_area ORDER BY linear_feature_id"),
    poly = DBI::dbGetQuery(conn, "SELECT p.watershed_feature_id AS wf, p.linear_feature_id AS id,
      w.watershed_group_code AS wsg, p.area_ha, p.shared_ha FROM fwapg.mainflow_tree_area_polygons p
      JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id) ORDER BY 1"),
    shares = DBI::dbGetQuery(conn, "SELECT linear_feature_id AS id, watershed_feature_id AS wf, share_ha
      FROM fwapg.mainflow_tree_area_shares ORDER BY 1, 2")
  )
}
stamp("reading the segments, the tree and the lookup by group, and the tree's tables")
# a new process, not a fork: the database client crashes in a forked child on macOS
tree_job <- callr::r_bg(read_tree, list(pg = pg))
rd <- sfl_segments(pg, routed_own_line_sql)
if (!all(sfl_input_lines(rd) %in% rep_seg)) {
  stop("the database's main-flow tree, lookup or segments are not those the segment tables were built from:\n",
       paste(sfl_input_lines(rd), collapse = "\n"))
}
seg <- rd$seg
if (length(trial) && !all(trial %in% seg$watershed_group_code)) stop("WET_SD_GROUPS names an unknown group")
in_run <- function(g) !length(trial) | g %in% trial
case <- seg[seg$case & in_run(seg$watershed_group_code), ]
gauges <- rbind(sd_gauges(at_head("data/checks/segment_lut_area.txt")),
                data.frame(station = "08KH006", id = 702643531, kind = "a snap named in move 44"))
j <- match(gauges$id, seg$linear_feature_id)
stopifnot(!anyNA(j))
gauges <- cbind(gauges, wsg = seg$watershed_group_code[j], wf = seg$watershed_feature_id[j], case = seg$case[j])
gauges <- gauges[in_run(gauges$wsg), ]
stopifnot(!anyNA(gauges$wf))
rm(seg)
rd$seg <- NULL
polys <- sort(unique(c(case$watershed_feature_id, gauges$wf)))

tree_job$wait()
tables <- tree_job$get_result()  # an error there is an error here
tables_md5 <- local({
  tmp <- tempfile()
  on.exit(unlink(tmp))
  saveRDS(tables, tmp, compress = FALSE)
  unname(tools::md5sum(tmp))
})
tree <- tables$tree
poly <- tables$poly
shares <- tables$shares
rm(tables)
stamp("the polygons' own segments")
conn <- pg()
# the tree segments that carry each polygon's own codes, for the control
coded <- DBI::dbGetQuery(conn, sprintf("
  SELECT w.watershed_feature_id AS poly, s.linear_feature_id AS id, s.downstream_route_measure AS drm, %s AS own_line
  FROM unnest($1::int[]) i(wf) JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = i.wf
  JOIN whse_basemapping.fwa_stream_networks_sp s ON s.wscode_ltree = w.wscode_ltree AND s.localcode_ltree = w.localcode_ltree
  JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t ON t.linear_feature_id = s.linear_feature_id
  ORDER BY 1, 2", routed_own_line_sql), params = list(pg_ids(polys)))
# the polygons the tree gives the case's segments, less any wholly given out as shares
given <- DBI::dbGetQuery(conn, "
  SELECT p.linear_feature_id AS id, p.watershed_feature_id AS wf,
         coalesce(w.wscode_ltree = s.wscode_ltree AND w.localcode_ltree = s.localcode_ltree, false) AS own_code
  FROM fwapg.mainflow_tree_area_polygons p JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
  JOIN whse_basemapping.fwa_stream_networks_sp s ON s.linear_feature_id = p.linear_feature_id
  WHERE p.linear_feature_id = ANY($1::bigint[]) AND p.area_ha > p.shared_ha ORDER BY 1, 2",
  params = list(pg_ids(case$linear_feature_id)))
DBI::dbDisconnect(conn)
stand <- sd_stand(coded)

# ---- the walk, held to the tree's own areas --------------------------------------------------------------
stamp("walking the tree")
nodes <- sort(unique(c(case$linear_feature_id, stand$id, gauges$id)))
near <- sd_nearest(tree, nodes)
part <- sd_parts(poly, shares, tree, near$at)
if (plant == "drop") part <- part[part$wsg != sort(case$watershed_group_code)[1], ]
if (plant == "move") {
  k <- which.max(part$ha)
  part$node[k] <- if (part$node[k] == 1L) 2L else 1L
}
i_node <- match(nodes, tree$id)
depth_to_mouth <- tree$depth[i_node]
walked <- sd_down(sd_gather(list(local({
  s <- rowsum(part$ha, part$node, reorder = TRUE)
  list(node = as.integer(rownames(s)), sums = s)
})), length(nodes)), depth_to_mouth, near$below)[, 1]
walk_off <- abs(walked / tree$area_ha[i_node] - 1)
if (!all(walk_off <= tol)) {
  stop("STOP, before any depth: on ", sum(!(walk_off <= tol)), " of ", length(nodes),
       " segments the polygons walked do not add up to the tree's upstream_area_ha")
}
groups <- sort(unique(part$wsg), method = "radix")
if (length(trial) && !setequal(groups, trial)) stop("the trial's groups reach others: ", paste(groups, collapse = ", "))
if (length(setdiff(groups, files$group))) stop("the published fit has no sample of a group above a segment")
rm(tree, poly)

# ---- the sums above the segments, and at the polygons by codes ---------------------------------------------
stamp("fetching ", length(groups), " samples")
smp <- vapply(match(sort(files$group[files$role == "sample" & in_run(files$group)]), files$group), fetch, "")
names(smp) <- sub("^part-([A-Z]{4})\\.parquet$", "\\1", basename(smp))
zones <- sort(unique(unlist(lapply(smp, function(f) grep("^zp?[0-9]+$", sd_sample_cols(f), value = TRUE)))))
cols <- c(sd_cols(fits), zones)
# what a cache is made from: the inputs, the library's functions behind `entry` and the package's files
# that read and sum the polygons, so an edit to a table's code remakes no sum
code <- unname(tools::md5sum(file.path("R", c("wet_upstream_means.R", "wet_upstream_sums.R", "wet_ws_fetch.R"))))
key <- function(entry, ...) {
  used <- files$md5[match(names(smp), files$group)]
  substr(wet_md5_text(c(sfl_input_lines(rd), tables_md5, used, code, sd_code(entry), cols, trial, ...)), 1, 10)
}
save_atomic <- function(x, f) {
  tmp <- tempfile(tmpdir = dirname(f))
  saveRDS(x, tmp, compress = FALSE)
  if (!file.rename(tmp, f)) stop("could not write ", f)
  invisible(f)
}
f_own <- file.path(cache, sprintf("own_%s.rds", key(c("sd_nearest", "sd_parts", "sd_own_job", "sd_gather", "sd_down"), plant, sprintf("%.0f", nodes))))
f_pub <- file.path(cache, sprintf("published_ground_%s.rds", key("sd_published_job", sprintf("%.0f", polys))))
basins <- sort(unique(cat_q$code[cat_q$dataset == "discharge/fwa/v1/watershed_monthly"]), method = "radix")
wd <- getwd()
if (!file.exists(f_own)) {
  stamp("sums above ", fmt_n(length(nodes)), " segments")
  cl <- parallel::makeCluster(4)
  parallel::clusterExport(cl, "wd")
  invisible(parallel::clusterEvalQ(cl, {
    setwd(wd)
    suppressMessages(devtools::load_all(quiet = TRUE))
    source("scripts/segment_depth_lib.R")
  }))
  jobs <- lapply(split(part, part$wsg), function(p) list(part = p, file = smp[[p$wsg[1]]]))
  r <- parallel::clusterApplyLB(cl, jobs[groups], sd_own_job, cols = cols)
  parallel::stopCluster(cl)
  save_atomic(sd_down(sd_gather(r, length(nodes)), depth_to_mouth, near$below), f_own)
  rm(jobs, r)
}
if (!file.exists(f_pub)) {
  stamp("sums at ", fmt_n(length(polys)), " polygons, by basin")
  # three at once: the largest basin holds 930,163 polygons, several GB in one process
  cl <- parallel::makeCluster(3)
  parallel::clusterExport(cl, "wd")
  invisible(parallel::clusterEvalQ(cl, {
    setwd(wd)
    suppressMessages(devtools::load_all(quiet = TRUE))
    source("scripts/segment_depth_lib.R")
  }))
  r <- parallel::clusterApplyLB(cl, basins, sd_published_job, pg = pg, smp = smp, want = polys, only = trial, cols = cols)
  parallel::stopCluster(cl)
  r <- do.call(rbind, r)
  stopifnot(!anyDuplicated(r$watershed_feature_id))
  save_atomic(r[order(r$watershed_feature_id), ], f_pub)
  rm(r)
}
own <- sd_means(readRDS(f_own), cols)
ground <- readRDS(f_pub)
stopifnot(identical(as.numeric(ground$watershed_feature_id), as.numeric(polys)), nrow(own) == length(nodes),
          all(abs(own$upstream_area_m2 / (walked * 1e4) - 1) <= tol))

# ---- the published rows ---------------------------------------------------------------------------------
parts <- cat_q[cat_q$scenario == "historical" & cat_q$dataset %in% paste0("discharge/fwa/v1/", c("segment", "watershed"), "_monthly"), ]
f_rows <- file.path(cache, sprintf("published_rows_%s.rds", key("sd_published_rows", digest, sprintf("%.0f", c(polys, case$linear_feature_id, gauges$id)))))
if (!file.exists(f_rows)) {
  stamp("reading the published rows")
  verified <- function() {
    v <- wet_catalog_verify(parts)
    if (!all(v$ok)) stop("published parts do not match their manifest: ", paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "))
  }
  verified()
  rows <- sd_published_rows(parts, polys, unique(c(case$linear_feature_id, gauges$id)))
  verified()
  save_atomic(rows, f_rows)
}
rows <- readRDS(f_rows)

# ---- the fit at the polygons gives what is published ----------------------------------------------------
stamp("the fit at the polygons")
days <- c(365.25, wet_month_days())
at_poly <- sd_fit(ground, fits)
mm_poly <- cbind(at_poly$annual, at_poly$share * at_poly$annual)
rel_off <- function(a, b) ifelse(is.na(a) != is.na(b), Inf, ifelse(is.na(a) | a == b, 0, abs(a - b) / pmax(abs(a), abs(b))))
pm <- rows$poly
i <- match(pm$wf, polys)
k <- cbind(i, pm$month + 1L)
has <- !is.na(mm_poly)
parity <- c(
  rows = if (sum(has) == nrow(pm) && all(has[k])) 0 else Inf,
  `runoff_mm` = max(rel_off(mm_poly[k], pm$runoff_mm)),
  `q_m3s` = max(rel_off(wet_mm_to_m3s(mm_poly[k], ground$upstream_area_m2[i], days[pm$month + 1L]), pm$q_m3s)),
  coverage = max(rel_off(ground$coverage[i], pm$coverage)),
  bc_fraction = max(rel_off(ground$bc_fraction[i], pm$bc_fraction))
)
if (!all(parity <= tol)) {
  stop("STOP, before any difference: the fit at the polygons does not give the published monthly rows: ",
       paste(names(parity), sprintf("%.2g", parity), collapse = ", "))
}
if (plant == "area") case$area_tree_m2 <- case$area_tree_m2 * 1.001
pub_mm <- matrix(NA_real_, length(polys), 13)
pub_mm[k] <- pm$runoff_mm
# each segment's published depth is its polygon's, and its flow that depth over the segment's own area
pb <- rows$wet_balance[match(case$linear_feature_id, rows$wet_balance$id), ]
ip <- match(case$watershed_feature_id, polys)
seg_parity <- max(rel_off(pb$runoff_mm, pub_mm[ip, 1]),
                  rel_off(pb$q_m3s, wet_mm_to_m3s(pub_mm[ip, 1], case$area_tree_m2, days[1])))
if (!(seg_parity <= tol) || !all(pb$area_source %in% c("mainflow_tree", NA))) {
  stop("STOP, before any difference: the published annual rows are not the polygon's depth over the segment's own area")
}

# one group's published days
day_line <- "the published days were not made again: no daily shape on this machine"
want <- which(case$watershed_group_code == day_group & !is.na(pub_mm[ip, 1]))
if (!length(want)) day_line <- paste("the published days were not made again: the trial does not hold", day_group)
if (!is.null(shape) && length(want)) {
  p <- cat_q[cat_q$dataset == "discharge/fwa/v1/segment_daily" & cat_q$source == "wet_balance" & cat_q$code == day_group, ]
  stopifnot(nrow(p) == 1L)
  pd <- as.data.frame(arrow::read_parquet(wet:::wet_part_fetch(p, tools::R_user_dir("wet", "cache")),
                                          col_select = c("linear_feature_id", "doy", "q_m3s")))
  pd <- pd[pd$linear_feature_id %in% case$linear_feature_id[want], ]
  up <- ground[ip[want], ]
  q <- wet_mm_to_m3s(mm_poly[ip[want], -1, drop = FALSE], case$area_tree_m2[want], rep(days[-1], each = length(want)))
  qd <- wet_shape_daily(q, wet_shape_predict(shape$fit, up[shape$static]))
  day_off <- max(rel_off(qd[cbind(match(pd$linear_feature_id, case$linear_feature_id[want]), pd$doy)], pd$q_m3s))
  if (nrow(pd) != 365 * length(want) || !(day_off <= tol)) {
    stop("STOP, before any difference: the daily shape does not give ", day_group, "'s published days (", nrow(pd),
         " rows, largest relative difference ", sprintf("%.2g", day_off), ")")
  }
  day_line <- sprintf("%s's published days made again: %s rows on %d segments, within %g relative", day_group,
                      fmt_n(nrow(pd)), length(want), tol)
}

# ---- the segments' own depths, and the difference -----------------------------------------------------------
stamp("the fit above the segments")
at_own <- sd_fit(own, fits)
mm_own <- cbind(at_own$annual, at_own$share * at_own$annual)
io <- match(case$linear_feature_id, nodes)
picked <- function(s) rows[[s]]$pick[match(case$linear_feature_id, rows[[s]]$id)] %in% TRUE
x <- data.frame(
  id = case$linear_feature_id, area = case$area_tree_m2 / 1e6, gap = ground$upstream_area_m2[ip] / case$area_tree_m2 - 1,
  own = mm_own[io, 1], pub = pub_mm[ip, 1], cov_own = own$coverage[io], cov_pub = ground$coverage[ip],
  source = factor(ifelse(picked("wet_balance"), "the balance", ifelse(picked("pcic_routed"), "routed PCIC", "neither")),
                  c("the balance", "routed PCIC", "neither")),
  from = sd_from(case$linear_feature_id, case$watershed_feature_id, case$linear_feature_id %in% shares$id, given)
)
x$apart <- sd_apart(x$from == sd_froms[5], x$cov_own, x$own)
x$has_pub <- !is.na(x$pub)
stopifnot(all(x$has_pub[x$source == "the balance"]))
both <- x$has_pub & !is.na(x$own)
x$d <- NA_real_
x$d[both] <- sd_diff(x$own[both], x$pub[both])
x$mm <- x$own - x$pub
zone_cols <- grep("^z[0-9]+$", cols, value = TRUE)
zs <- as.matrix(own[io, zone_cols])
top <- rep(NA_character_, nrow(x))
ok_z <- !is.na(zs[, 1]) & rowSums(zs) > 0
top[ok_z] <- sub("^z", "zone ", zone_cols[max.col(replace(zs, is.na(zs), 0), ties.method = "first")[ok_z]])
x$zone <- factor(ifelse(is.na(top), "no zone", top), c(sub("^z", "zone ", zone_cols), "no zone"))
x$size <- sd_size(x$area)
x$band <- sd_gap_band(x$gap)
x$at_gauge <- sd_at_gauge(fits$share, ground)[ip]

# the control, at the polygon's outlet
is <- match(stand$id[match(polys, stand$poly)], nodes)
ctl <- data.frame(poly = polys, area_tree = own$upstream_area_m2[is], area_poly = ground$upstream_area_m2,
                  depth_tree = mm_own[is, 1], depth_poly = pub_mm[, 1])[polys %in% case$watershed_feature_id, ]
ctl$agrees <- sd_agrees(ctl$area_tree, ctl$area_poly, ctl$depth_tree, ctl$depth_poly)
x$agrees <- ctl$agrees[match(case$watershed_feature_id, ctl$poly)]

# ---- the verdict ----------------------------------------------------------------------------------------------
counted <- x$source == "the balance" & x$apart == "counted"
tally <- function(k, line = sd_line) c(past = sum(sd_past(x$d[k], line)), n = sum(k))
deciding <- tally(counted)
second <- tally(counted & x$agrees)
verdict <- if (length(trial) && deciding[["n"]] == 0) {
  list(verdict = "none", why = "no segment of the trial's groups is counted")
} else {
  sd_verdict(deciding[["past"]], deciding[["n"]], second[["past"]], second[["n"]])
}

# ---- what carrying the segment's own depth would change --------------------------------------------------------
stamp("months and days")
k_all <- which(x$apart == "counted" & x$has_pub)
# water changes month or day only where there is water by both depths
k_wet <- k_all[x$own[k_all] > 0 & x$pub[k_all] > 0]
moved_month <- sd_shift(at_own$share[io[k_wet], , drop = FALSE], at_poly$share[ip[k_wet], , drop = FALSE])
d_month <- vapply(1:12, function(m) sd_diff(mm_own[io[k_all], m + 1], pub_mm[ip[k_all], m + 1]), numeric(length(k_all)))
moved_day <- NULL
if (!is.null(shape)) {
  # each polygon's and each segment's shape once, a few thousand rows at a time
  moved_day <- do.call(rbind, lapply(split(k_wet, (seq_along(k_wet) - 1L) %/% 5000L), function(b) {
    sd_day_shift(wet_shape_predict(shape$fit, own[io[b], shape$static]),
                 wet_shape_predict(shape$fit, ground[ip[b], shape$static]))
  }))
}

# ---- the report -----------------------------------------------------------------------------------------------
stamp("report")
pct <- function(a, b) if (b == 0) "-" else sprintf("%.1f %%", 100 * a / b)
tab <- function(t) {
  if (is.null(t)) return("  none")
  num <- function(v, f) ifelse(is.na(v), "-", ifelse(is.finite(v), sprintf(f, v), "Inf"))
  o <- data.frame(label = t$label, segments = fmt_n(t$segments))
  for (l in seq_along(sd_lines)) o[[sprintf(">%g %%", 100 * sd_lines[l])]] <- fmt_n(t[[sd_line_names[l]]])
  o[["past 10 %"]] <- vapply(seq_len(nrow(t)), function(i) pct(t$over_10[i], t$segments[i]), "")
  for (q in c("q25", "q50", "q75")) o[[sub("^q", "% q", q)]] <- num(t[[q]], "%+.1f")
  for (q in c("mm25", "mm50", "mm75")) o[[sub("^mm", "mm q", q)]] <- num(t[[q]], "%+.0f")
  w <- mapply(function(n, v) max(nchar(c(n, v))), names(o), o)
  row <- function(v) sub(" +$", "", paste(sprintf("%*s", c(-w[1], w[-1]), v), collapse = "  "))
  c(row(c("", names(o)[-1])), vapply(seq_len(nrow(o)), function(i) row(unlist(o[i, ])), ""))
}
by <- function(k, f) sd_rows(x$d[k], x$mm[k], droplevels(f[k]))
all_k <- x$apart == "counted" & x$has_pub
quart <- function(v, f = "%.1f") if (!length(v)) "-" else paste(sprintf(f, stats::quantile(v, c(.25, .5, .75), type = 1)), collapse = ", ")
crosses <- function(from, to) sum(x$has_pub & from >= 0.95 & to < 0.95)
count_row <- function(label, k) {
  t <- tally(k)
  sprintf("  %-66s %6s of %6s  %s", label, fmt_n(t[["past"]]), fmt_n(t[["n"]]), pct(t[["past"]], t[["n"]]))
}
apart_rows <- vapply(sd_aparts, function(a) {
  sprintf("  %-22s %8s %22s", a, fmt_n(sum(x$apart == a)), fmt_n(sum(x$apart == a & x$source == "the balance")))
}, "")
zones_txt <- function(u) {
  z <- unlist(u[zone_cols])
  z <- sort(z[z >= 0.005], decreasing = TRUE)
  paste(sprintf("%s %.2f", sub("^z", "", names(z)), z), collapse = ", ")
}
aet_col <- wet:::wet_wb_aet_cols()[[fits$aet]]
gauge_rows <- unlist(lapply(seq_len(nrow(gauges)), function(i) {
  g <- gauges[i, ]
  u <- own[match(g$id, nodes), ]
  p <- ground[match(g$wf, polys), ]
  mo <- mm_own[match(g$id, nodes), 1]
  mp <- pub_mm[match(g$wf, polys), 1]
  one <- function(n, u, mm) {
    sprintf("    %-8s %10.2f km2  depth %6.1f mm  coverage %.4f  P %6.1f  AET %5.1f  elev %6.1f  e_km %6.1f  n_km %6.1f  melt %5.1f  swe %6.1f  zones %s",
            n, u$upstream_area_m2 / 1e6, mm, u$coverage, u$p_yr, u[[aet_col]], u$elev, u$e_km, u$n_km, u$snowmelt_doy_50,
            u$swe_max, zones_txt(u))
  }
  c(sprintf("  %s, %s: segment %.0f, %s%s; polygon's area over the segment's %.4f; own depth over the published %+.2f %%",
            g$station, g$kind, g$id, g$wsg, if (g$case) "" else ", not in the case",
            p$upstream_area_m2 / u$upstream_area_m2, 100 * sd_diff(mo, mp)),
    one("polygon", p, mp), one("segment", u, mo))
}))
months_tab <- vapply(1:12, function(m) {
  d <- d_month[, m]
  sprintf("  %-4s %8s  %7s  %s", month.abb[m], fmt_n(sum(sd_past(d, sd_line))), pct(sum(sd_past(d, sd_line)), length(d)),
          quart(100 * d, "%+.1f"))
}, "")
size_band <- interaction(x$band, x$size, sep = ", ", lex.order = FALSE)
stand_ok <- !is.na(ctl$area_tree)
both_ctl <- stand_ok & !is.na(ctl$depth_tree) & !is.na(ctl$depth_poly)
lines <- c(
  "A segment's own depth of runoff where its polygon is measured further down the river (#388), by scripts/segment_depth.R",
  if (length(trial)) paste("TRIAL on", paste(trial, collapse = ", "), "only: not the record"),
  if (nzchar(plant)) paste("PLANTED FAULT:", plant),
  "",
  sprintf("rule: %s registered at %s, before any depth was read", f_rule, substr(rule_commit, 1, 8)),
  sprintf("discharge tree: live parts md5 %s, built %s", digest, attr(cat_q, "built")),
  sprintf("fit %s of province run %s, scoring code %s; fits.rds md5 %s", release, run, fits$code_md5, files$md5[files$role == "fits"]),
  sfl_input_lines(rd),
  if (is.null(shape)) "daily shape: not on this machine" else
    sprintf("daily shape: %s, k = %d, shape code %s", shape$method, shape$fit$k, shape$shape_code_md5),
  "",
  "The case: a segment on its polygon's own line whose lookup polygon has a local code below its own. Published",
  "runoff_mm there is the depth over everything above the polygon's outlet. The segment's own depth is the same fit on",
  "the ground above the segment by the main-flow tree. The difference is own over published, less one; both flows are",
  "over the segment's own area, so it is the same difference in annual flow.",
  "", "## Checked before any difference was read",
  sprintf("the polygons walked give the tree's upstream_area_ha on all %s segments, within %g relative", fmt_n(length(nodes)), tol),
  sprintf("the fit at %s polygons gives their %s published monthly rows (runoff_mm, q_m3s, coverage, bc_fraction), within %g",
          fmt_n(length(polys)), fmt_n(nrow(pm)), tol),
  sprintf("the %s published annual rows of the case are the polygon's depth over the segment's own area, within %g",
          fmt_n(sum(x$has_pub)), tol),
  day_line,
  "", "## The verdict under the rule",
  sprintf("the owner's line: worth it if at least %g in 10 of the segments are off by more than %g %%", 10 * sd_share, 100 * sd_line),
  sprintf("the case: %s segments; the balance is the default flow on %s", fmt_n(nrow(x)), fmt_n(sum(x$source == "the balance"))),
  sprintf("  %-22s %8s %22s", "", "the case", "default the balance"), apart_rows,
  "past 10 %, of the segments counted:",
  count_row("the deciding count", counted),
  count_row("the control: where the polygon agrees by either way of finding it", counted & x$agrees),
  sprintf("the control keeps %s of the segments counted (it needs half)", pct(second[["n"]], deciding[["n"]])),
  sprintf("VERDICT: %s (%s)", verdict$verdict, verdict$why),
  "", "The same count at the lines not chosen, and cut other ways (deciding nothing)",
  vapply(c(0.05, 0.20), function(l) {
    a <- tally(counted, l)
    b <- tally(counted & x$agrees, l)
    sprintf("  past %2g %%: %s of %s, %s; on the control's segments %s of %s, %s", 100 * l, fmt_n(a[["past"]]), fmt_n(a[["n"]]),
            pct(a[["past"]], a[["n"]]), fmt_n(b[["past"]]), fmt_n(b[["n"]]), pct(b[["past"]], b[["n"]]))
  }, ""),
  sprintf("  past 10 %% and by 10 mm a year or more: %s of %s, %s",
          fmt_n(sum(sd_past(x$d[counted], sd_line) & abs(x$mm[counted]) >= 10)), fmt_n(sum(counted)),
          pct(sum(sd_past(x$d[counted], sd_line) & abs(x$mm[counted]) >= 10), sum(counted))),
  sprintf("  past 10 %%, the segment's own the larger: %s; the published the larger: %s",
          fmt_n(sum(sd_past(x$d[counted], sd_line) & x$d[counted] > 0)), fmt_n(sum(sd_past(x$d[counted], sd_line) & x$d[counted] < 0))),
  vapply(levels(droplevels(x$from[counted])), function(f) count_row(f, counted & x$from == f), ""),
  "", "## Annual depth, own against published",
  "Segments past each size either way, quartiles of the difference in percent and in mm. Every table leaves out the",
  "segments kept apart above but its own rows for them.",
  "", "By default source", tab(rbind(sd_row(x$d[all_k], x$mm[all_k], "all of the case"), by(all_k, x$source))),
  "", "Kept apart", {
    k <- both & x$apart != "counted"
    if (any(k)) tab(by(k, x$apart)) else "  none with both depths"
  },
  sprintf("  with no published depth: %s; of them with a depth of their own: %s", fmt_n(sum(!x$has_pub)),
          fmt_n(sum(!x$has_pub & !is.na(x$own)))),
  "", "By the area above the segment", tab(by(all_k, x$size)),
  "", "The same, where the balance is the default", tab(by(counted, x$size)),
  "", "By how far apart the two areas are (the polygon's over the segment's, less one)", tab(by(all_k, x$band)),
  "", "The same, where the balance is the default", tab(by(counted, x$band)),
  "", "By the two together", tab(by(all_k, size_band)),
  "", "By the hydrologic zone with the largest share of the ground above the segment", tab(by(all_k, x$zone)),
  "", "By how the tree came by the segment's area", tab(by(all_k, x$from)),
  "", "## The control: the polygon's outlet, found both ways",
  sprintf("polygons of the case: %s; with a segment of the tree on their own line that carries their codes: %s",
          fmt_n(nrow(ctl)), fmt_n(sum(stand_ok))),
  sprintf("agreeing within %g %%: in area %s, in area and depth %s", 100 * sd_control_tol,
          fmt_n(sum(abs(ctl$area_tree / ctl$area_poly - 1) <= sd_control_tol, na.rm = TRUE)), fmt_n(sum(ctl$agrees))),
  "The depth at that segment by the tree against the published depth of the polygon",
  tab(sd_row(sd_diff(ctl$depth_tree[both_ctl], ctl$depth_poly[both_ctl]), (ctl$depth_tree - ctl$depth_poly)[both_ctl], "polygons")),
  "", "## What carrying the segment's own depth would change in the published columns",
  sprintf("On the %s segments counted that have a published depth. Nothing published is changed by this report.", fmt_n(length(k_all))),
  sprintf("runoff_mm and annual q_m3s: the tables above; q_m3s would be the own depth over the area it is over now"),
  "", "each month's depth and flow, own against published: segments past 10 %, and quartiles of the difference in percent", months_tab,
  "", sprintf("The next lines leave out %s segments with a depth of zero, own or published: no water changes month or day there.",
              fmt_n(length(k_all) - length(k_wet))),
  sprintf("share of a year's water that changes month: quartiles %s %%; over 5 %% on %s segments", quart(100 * moved_month),
          fmt_n(sum(moved_month > 0.05))),
  if (is.null(moved_day)) "share of a month's water that changes day: not measured" else
    sprintf("share of a month's water that changes day, the mean of a segment's twelve months: quartiles %s %%; over 5 %% on %s segments",
            quart(100 * rowMeans(moved_day)), fmt_n(sum(rowMeans(moved_day) > 0.05))),
  sprintf("  the shares and the shape are read from the nearest gauges, and a polygon at a calibration gauge publishes that gauge's own."),
  sprintf("  Segments whose polygon is one: %s of these. On them the water that changes month: quartiles %s %%; on the rest %s %%",
          fmt_n(sum(x$at_gauge[k_wet])), quart(100 * moved_month[x$at_gauge[k_wet]]),
          quart(100 * moved_month[!x$at_gauge[k_wet]])),
  "",
  sprintf("coverage, over all %s with a published depth: own less published, quartiles %s; falling under 0.95: %s; rising to it: %s",
          fmt_n(sum(x$has_pub)), quart((x$cov_own - x$cov_pub)[x$has_pub], "%+.4f"), fmt_n(crosses(x$cov_pub, x$cov_own)),
          fmt_n(crosses(x$cov_own, x$cov_pub))),
  sprintf("  losing their value, with no covered ground of their own: %s; gaining one: %s", fmt_n(sum(x$has_pub & is.na(x$own))),
          fmt_n(sum(!x$has_pub & !is.na(x$own)))),
  "pick: unchanged. It is made on both sources at the polygon's outlet, before the balance is put over the segment's own",
  "area, so the segment's own depth does not enter it; #387 is where that would change.",
  "", "## The gauges on such a segment, and the segment 08KH006 would be put on",
  "What the fit takes on each ground: P and AET in mm, elevation in m, position in km, the day half the snow has melted, peak",
  "snow in mm, and the share of the ground in each hydrologic zone. An observed depth would be rescaled by the area ratio.",
  gauge_rows
)
writeLines(lines, f_report)
stamp("wrote ", f_report, ": ", verdict$verdict)
