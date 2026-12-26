# How many segments have a lookup polygon measured further down their river, how far its area is from
# their own, and whether the published trees follow the rule for them: the catchment tree's area
# (#364, move 47; #373, move 49) and the balance's flow (#374, move 50).
#
#   WET_FWAPG_COMMIT=<sha> WET_DATA_ROOT=<data dir> Rscript scripts/segment_lut_area.R
#
# The case, and why the lookup does it, is in scripts/segment_lut_area_lib.R. The area each such
# segment is compared with is the main-flow tree's upstream_area_ha, which the owner chose for
# them (2026-12-22); the segments whose codes match are the control. The polygon's area is read from
# the province run the catchment tree names (upstream_area_m2), not from a published tree, since the
# catchment tree publishes the rule's area (#373). Counted here:
# - the segments, km, polygons and watershed groups, the gap by kind of segment and basin size;
# - the places a line's area falls going downstream, at the polygons' outlets and under the rule;
# - how the tree came by its area on them;
# - the source published as the default on them;
# - the stations and sites that read such a segment.
# And checked: every segment's published log_area is the rule's; and on the annual rows of the monthly
# flow table, by scripts/segment_flow_check_lib.R's restated rule, the balance's flow is its polygon's,
# over the segment's own area in the case; the pick is the one routed PCIC's flow against the
# balance's at the polygon's outlet gives; and area_source says which area it is.
#
# It measures the published trees and changes nothing. Both are read from their live manifests,
# each held to the parts digest its tracked report names (read at HEAD), the parts read verified
# before and after. The database must be the one the trees were built from: WET_FWAPG_COMMIT is
# held to both manifests' records, and the lookup to the published polygon on every segment.
# That commit does not name the main-flow tree, which fwapg builds apart and records no commit
# for, so the report names the tree by an md5 of everything read from its three tables: another
# tree gives another md5, and other counts.
# Under WET_DATA_ROOT it reads the baseline's frame, the water balance's stations file and the one
# complete province run, which must be the one the live catchment tree names (a reduced bundle of it
# lacks most polygons and is refused).
#
# WET_CATALOG_URL may name a local manifest.json of the discharge tree, so a built tree is read before
# it is published; it is held to the tree its tracked report names at HEAD, and the report goes to
# <WET_DATA_ROOT>/logs/374/, not data/checks/.
#
# WET_SLA_PLANT=1 reads the class the other way round, which must fail the checks; its report
# goes to <WET_DATA_ROOT>/logs/366/. Writes data/checks/segment_lut_area.txt, byte-identical on a
# rerun over one database and the same live builds, and exits non-zero if a check fails. Two to
# four minutes on a busy machine: the database is read by watershed group on four connections while
# the parts are read, and on up to seven after, beside the script's own.

devtools::load_all(quiet = TRUE)
source("scripts/pcic_routed_lib.R")
source("scripts/segment_lut_area_lib.R")
source("scripts/segment_flow_check_lib.R")  # the rule restated apart from the tables' code (sfc_*)
source("scripts/temp_baseline_lib.R")
source("scripts/segment_traits_lib.R")  # trait_run_dir(), trait_equal(): the run and the area's tolerance
source("scripts/wb_fit_lib.R")
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
fmt_n <- function(x) formatC(x, format = "d", big.mark = ",")
root <- Sys.getenv("WET_DATA_ROOT", "data")
fwapg_commit <- Sys.getenv("WET_FWAPG_COMMIT")
if (!grepl("^[0-9a-f]{7,40}$", fwapg_commit)) stop("set WET_FWAPG_COMMIT to the fwapg commit the database was built at")
plant <- identical(Sys.getenv("WET_SLA_PLANT"), "1")
if (nzchar(Sys.getenv("WET_CATALOG_URL"))) options(wet.catalog_url = Sys.getenv("WET_CATALOG_URL"))
local_tree <- !identical(getOption("wet.catalog_url", wet:::wet_catalog_url), wet:::wet_catalog_url)
f_report <- if (plant) {
  file.path(root, "logs", "366", "segment_lut_area_plant.txt")
} else if (local_tree) {
  file.path(root, "logs", "374", "segment_lut_area_local.txt")
} else {
  file.path("data", "checks", "segment_lut_area.txt")
}
dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)

# ---- the live builds, each the one its tracked report names --------------------------------------
report_at_head <- function(f) {
  x <- suppressWarnings(system2("git", c("show", shQuote(paste0("HEAD:", f))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git show HEAD:", f, " failed: ", paste(x, collapse = " "))
  if (any(grepl("FAIL", x))) stop(f, " names a failed check")
  x
}
live <- function(tree, report, as = "live parts md5") {
  k <- wet_catalog(tree = tree)
  md5 <- wet_catalog_digest(k)
  if (!any(grepl(paste(as, md5), report_at_head(report), fixed = TRUE))) {
    stop("the ", tree, " build's parts md5 is ", md5, ", not one ", report, " names as its ", as)
  }
  k
}
f_traits <- Sys.glob(file.path("data", "checks", "segment_traits_*.txt"))
stopifnot(length(f_traits) == 1L)
cat_t <- live("catchment", f_traits)
cat_q <- live("discharge", wb_report("discharge_publish", wb_shipped_release),
              if (local_tree) "tree parts md5" else "live parts md5")
named <- c(catchment = attr(cat_t, "provenance")$fwapg_commit,
           discharge = sub("^.*fwapg at ([0-9a-f]+)$", "\\1", attr(cat_q, "source_provenance")$pcic_routed$routed))
if (length(named) != 2L || !all(named == fwapg_commit)) {
  stop("WET_FWAPG_COMMIT is ", fwapg_commit, "; the live builds name ", paste(names(named), named, collapse = ", "))
}
run_dir <- trait_run_dir(file.path(root, "wb"))
run_named <- attr(cat_t, "source_provenance")[[trait_source]]$province_run
if (!identical(basename(run_dir), run_named)) {
  stop("the province run under ", file.path(root, "wb"), " is ", basename(run_dir), "; the live catchment tree names ",
       run_named)
}
parts_t <- cat_t[cat_t$dataset == "catchment/fwa/v1/segment_traits", ]
parts_q <- cat_q[cat_q$dataset %in% paste0("discharge/fwa/v1/", c("segment", "watershed"), "_monthly") &
                   cat_q$scenario == "historical", ]

# ---- the reads, side by side ----------------------------------------------------------------------
pg <- function() {
  conn <- DBI::dbConnect(
    RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")), dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"), password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10, bigint = "numeric"
  )
  DBI::dbExecute(conn, "SET default_transaction_read_only = on")
  conn
}
# every segment of one group, its lookup polygon and its place in the main-flow tree
q_group <- sprintf("
  SELECT s.linear_feature_id::float8 AS id, s.watershed_group_code AS wsg, s.edge_type::float8 AS edge_type,
         s.blue_line_key::float8 AS blk, s.downstream_route_measure AS drm, s.length_metre AS len,
         s.localcode_ltree::text AS sl, l.watershed_feature_id::float8 AS wf, w.localcode_ltree::text AS pl,
         s.wscode_ltree = w.wscode_ltree AS same_stream,
         %s AS own_line, w.localcode_ltree < s.localcode_ltree AS poly_lower,
         t.source AS tree_source, t.upstream_area_ha / 100 AS a_tree,
         a.local_area_ha > 0 AS has_polygon, a.shared_area_ha > 0 AS has_share
  FROM whse_basemapping.fwa_stream_networks_sp s
  LEFT JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
  LEFT JOIN whse_basemapping.fwa_watersheds_poly w ON w.watershed_feature_id = l.watershed_feature_id
  LEFT JOIN whse_basemapping.fwa_stream_networks_mainflow_tree t USING (linear_feature_id)
  LEFT JOIN fwapg.mainflow_tree_area a USING (linear_feature_id)
  WHERE s.watershed_group_code = $1
  ORDER BY s.linear_feature_id, l.watershed_feature_id", routed_own_line_sql)
conn <- pg()
groups <- DBI::dbGetQuery(conn, sla_groups_sql)

duck_read <- function(sql, hrefs) {
  d <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
  on.exit(DBI::dbDisconnect(d, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(d, "INSTALL httpfs; LOAD httpfs; SET threads = 6")
  DBI::dbGetQuery(d, sprintf(sql, wet:::wet_sql_in(d, hrefs)))
}
job <- function(j) {
  switch(j$what,
    pg = {
      if (is.null(.GlobalEnv$worker_conn)) assign("worker_conn", pg(), envir = .GlobalEnv)
      # the codes stay in the worker: only the class they give crosses back
      g <- DBI::dbGetQuery(.GlobalEnv$worker_conn, q_group, params = list(j$wsg))
      if (plant) g$poly_lower <- !g$poly_lower
      g$class <- factor(sla_class(g), sla_classes)
      g$other_code <- g$same_stream %in% TRUE & !((g$sl == g$pl) %in% TRUE)
      g$tree_source <- factor(g$tree_source)
      g$wsg <- factor(g$wsg)
      list(rows = g[setdiff(names(g), c("sl", "pl", "poly_lower", "same_stream"))],
           tree = DBI::dbGetQuery(.GlobalEnv$worker_conn, sla_tree_sql, params = list(j$wsg))$md5,
           lut = DBI::dbGetQuery(.GlobalEnv$worker_conn, sla_lut_sql, params = list(j$wsg))$md5,
           apart = DBI::dbGetQuery(.GlobalEnv$worker_conn, sfc_sql, params = list(j$wsg)))
    },
    traits = duck_read("SELECT linear_feature_id::DOUBLE AS id, watershed_feature_id::DOUBLE AS wf_pub, trait_status,
      log_area FROM read_parquet([%s], hive_partitioning = false)", j$hrefs),
    flow = duck_read("SELECT linear_feature_id::DOUBLE AS id, q_m3s, pick, area_source FROM read_parquet([%s],
      hive_partitioning = false) WHERE month = 0", j$hrefs),
    polygons = duck_read("SELECT watershed_feature_id::DOUBLE AS wf, q_m3s FROM read_parquet([%s],
      hive_partitioning = false) WHERE month = 0", j$hrefs),
    verify = wet_catalog_verify(j$parts))
}
verify_jobs <- lapply(split(seq_len(nrow(parts_t) + nrow(parts_q)), rep_len(1:12, nrow(parts_t) + nrow(parts_q))),
                      function(i) list(what = "verify", parts = rbind(parts_t, parts_q)[i, ]))
verified <- function(r) {
  v <- do.call(rbind, r)
  if (!all(v$ok)) stop("published parts do not match their manifest: ", paste(v$key[!v$ok], v$reason[!v$ok], collapse = "; "))
}
cl <- parallel::makeCluster(7)
wd <- getwd()
parallel::clusterExport(cl, c("wd", "pg", "q_group", "duck_read", "plant"))
invisible(parallel::clusterEvalQ(cl, {
  setwd(wd)
  suppressMessages(devtools::load_all(quiet = TRUE))
  source("scripts/segment_lut_area_lib.R")
  source("scripts/segment_flow_check_lib.R")
}))
stamp("verifying ", nrow(parts_t) + nrow(parts_q), " parts")
verified(parallel::clusterApplyLB(cl, verify_jobs, job))
stamp("reading ", nrow(groups), " groups and the parts")
# the four part readers first, so four workers start on the database and these join them when done
hrefs <- function(source, unit = "segment") {
  parts_q$href[parts_q$source == source & parts_q$dataset == paste0("discharge/fwa/v1/", unit, "_monthly")]
}
jobs <- c(list(list(what = "traits", hrefs = parts_t$href), list(what = "flow", hrefs = hrefs("wet_balance")),
               list(what = "flow", hrefs = hrefs("pcic_routed")),
               list(what = "polygons", hrefs = hrefs("wet_balance", "watershed"))),
          lapply(groups$wsg, function(g) list(what = "pg", wsg = g)))
r <- parallel::clusterApplyLB(cl, jobs, job)
verified(parallel::clusterApplyLB(cl, verify_jobs, job))
parallel::stopCluster(cl)
stamp("read")
by_group <- r[4 + seq_len(nrow(groups))]
x <- do.call(rbind, lapply(by_group, `[[`, "rows"))
tree_md5 <- sla_md5_all(groups$wsg, vapply(by_group, `[[`, "", "tree"))
lut_md5 <- sla_md5_all(groups$wsg, vapply(by_group, `[[`, "", "lut"))
apart <- do.call(rbind, lapply(by_group, `[[`, "apart"))
rm(by_group)
tr <- r[[1]]
q_b <- r[[2]]
q_r <- r[[3]]
q_p <- r[[4]]
rm(r)
stopifnot(!anyDuplicated(x$id), nrow(x) == sum(groups$n), !anyDuplicated(tr$id), nrow(tr) == nrow(x),
          !anyDuplicated(q_b$id), !anyDuplicated(q_r$id), !anyDuplicated(q_p$wf))
i <- match(x$id, tr$id)
stopifnot(!anyNA(i))
x$wf_pub <- tr$wf_pub[i]
x$status <- tr$trait_status[i]
x$log_pub <- tr$log_area[i]
rm(tr)
up <- do.call(rbind, lapply(readLines(file.path(run_dir, "upstream", "_complete")), function(cd) {
  readRDS(file.path(run_dir, "upstream", paste0(cd, ".rds")))[c("watershed_feature_id", "wscode", "upstream_area_m2")]
}))
stopifnot(!anyDuplicated(up$watershed_feature_id))
x$a_lut <- up$upstream_area_m2[match(x$wf, up$watershed_feature_id)] / 1e6
rule <- sfc_rule(apart, up)
rm(up, apart)
if (any(is.na(x$a_lut) & !is.na(x$wf))) stop("a lookup polygon is in no basin of the province run: a reduced bundle?")
x$on_tree <- !is.na(x$tree_source)
x$gap <- NA_real_
own <- x$on_tree & x$class %in% c("same code", "downstream", "upstream")
x$gap[own] <- sla_gap(x$a_lut[own], x$a_tree[own])
x$kind <- sla_kind(x$edge_type)
stamp("classed")
case <- x[x$on_tree & x$class == "downstream", ]
control <- x[x$on_tree & x$class == "same code", ]

# ---- the tables ------------------------------------------------------------------------------------
tab <- function(d) {
  d <- as.data.frame(lapply(d, function(v) {
    if (is.integer(v)) fmt_n(v) else if (is.numeric(v)) formatC(round(v), format = "d", big.mark = ",") else as.character(v)
  }), check.names = FALSE)
  names(d) <- sub("^over_(.*)$", ">\\1 %", names(d))
  w <- mapply(function(n, v) max(nchar(c(n, v))), names(d), d)
  j <- names(d) == "label"
  row <- function(v) sub(" +$", "", paste(sprintf("%*s", ifelse(j, -w, w), v), collapse = "  "))
  c(row(ifelse(j, "", names(d))), vapply(seq_len(nrow(d)), function(k) row(unlist(d[k, ])), ""))
}
gaps_by <- function(d, f) do.call(rbind, lapply(split(seq_len(nrow(d)), f, drop = TRUE), function(k) sla_gap_table(d[k, ], f[k[1]])))
bands <- c(0, 1, 10, 100, 1000, 10000, Inf)
band <- function(a) cut(a, bands, labels = c("under 1 km2", "1 to 10", "10 to 100", "100 to 1,000", "1,000 to 10,000",
                                             "10,000 and over"), right = FALSE)
gaps_of <- function(d) {
  d <- d[c("len", "gap", "a_tree", "kind")]
  b <- band(d$a_tree)
  g <- rbind(sla_gap_table(d, "all"), gaps_by(d, d$kind),
             do.call(rbind, lapply(levels(b), function(l) sla_gap_table(d[b == l, ], l))))
  rownames(g) <- NULL
  g
}
g_case <- gaps_of(case)
g_control <- gaps_of(control)
classes <- do.call(rbind, lapply(sla_classes, function(k) {
  d <- x[x$class == k, ]
  data.frame(label = k, `on the tree` = sum(d$on_tree), km = sum(d$len[d$on_tree]) / 1000,
             `not on it` = sum(!d$on_tree), check.names = FALSE)
}))

# falls along a line, over main-flow tree segments on their own line
line <- own & x$tree_source == "mainflow"
bulkley <- "360873822"
falls <- lapply(list(`at the polygons' outlets` = x$a_lut[line],
                     `the tree's area in the case` = sla_rule_area(x$class, x$a_lut, x$a_tree)[line],
                     `the tree's area throughout` = x$a_tree[line]),
                function(a) sla_falls(x$blk[line], x$drm[line], x$id[line], a))
was <- falls[[1]]$fall
now <- falls[[2]]$fall
on_bulkley <- function(f) if (bulkley %in% names(f$by_line)) f$by_line[[bulkley]] else 0L

# how the tree came by its area on the case
case_ids <- list(paste0("{", paste(sprintf("%.0f", case$id), collapse = ","), "}"))
given <- DBI::dbGetQuery(conn, "
  SELECT p.linear_feature_id::float8 AS id, p.watershed_feature_id::float8 AS wf,
         coalesce(w.wscode_ltree = s.wscode_ltree AND w.localcode_ltree = s.localcode_ltree, false) AS own_code
  FROM fwapg.mainflow_tree_area_polygons p JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
  JOIN whse_basemapping.fwa_stream_networks_sp s ON s.linear_feature_id = p.linear_feature_id
  WHERE p.linear_feature_id = ANY($1::bigint[]) AND p.area_ha > p.shared_ha  -- not one wholly given out as shares
  ORDER BY 1, 2",
  params = case_ids)
ground <- DBI::dbGetQuery(conn, "
  WITH c AS (
    SELECT s.linear_feature_id, s.blue_line_key, w.localcode_ltree AS code
    FROM unnest($1::bigint[]) i(id) JOIN whse_basemapping.fwa_stream_networks_sp s ON s.linear_feature_id = i.id
    JOIN whse_basemapping.fwa_streams_watersheds_lut l USING (linear_feature_id)
    JOIN whse_basemapping.fwa_watersheds_poly w USING (watershed_feature_id)
  ), low AS (
    SELECT s.blue_line_key, s.localcode_ltree AS code, min(s.downstream_route_measure) AS at
    FROM whse_basemapping.fwa_stream_networks_sp s
    WHERE s.blue_line_key IN (SELECT blue_line_key FROM c) GROUP BY 1, 2
  )
  SELECT c.linear_feature_id::float8 AS id, low.at FROM c LEFT JOIN low USING (blue_line_key, code) ORDER BY 1",
  params = case_ids)
k <- match(given$id, case$id)
given$is_lut <- given$wf == case$wf[k]
from <- ifelse(case$has_share %in% TRUE, "a share of a polygon by length, an estimate",
               ifelse(case$id %in% given$id[given$own_code], "a polygon of its own codes, and what flows in",
                      ifelse(case$id %in% given$id[given$is_lut], "the lookup's polygon, moved up its line to it, and what flows in",
                             ifelse(case$id %in% given$id, "another polygon placed on it, and what flows in",
                                    "only what flows in from above"))))
from_levels <- c("only what flows in from above", "the lookup's polygon, moved up its line to it, and what flows in",
                 "another polygon placed on it, and what flows in", "a polygon of its own codes, and what flows in",
                 "a share of a polygon by length, an estimate")
stopifnot(all(from %in% from_levels), identical(from != from_levels[1], case$has_polygon %in% TRUE | case$has_share %in% TRUE))
how <- gaps_by(case, factor(from, from_levels))

# the annual rows of the published flow, held to the rule restated: every segment whose polygon has a
# flow has the balance's, over its own area in the case, and every row its mark and its pick
annual <- function(q) data.frame(linear_feature_id = q$id, month = 0L, q[c("q_m3s", "pick", "area_source")])
rows <- list(wet_balance = annual(q_b), pcic_routed = annual(q_r))
at_outlet <- data.frame(linear_feature_id = rule$linear_feature_id, month = 0L,
                        q_m3s = q_p$q_m3s[match(rule$watershed_feature_id, q_p$wf)])
at_outlet <- at_outlet[!is.na(at_outlet$q_m3s), ]
default <- sfc_routed_default(rows$pcic_routed, rows$wet_balance, rule, routed_far_low)
off <- c(flow = sfc_check_flow(rows$wet_balance, at_outlet, rule)[["differing"]],
         mark = sum(vapply(names(rows), function(k) sfc_check_mark(rows[[k]], rule, k)[["differing"]], 0)),
         pick = sum(vapply(names(rows), function(k) sfc_check_pick(rows[[k]], default, k)[["differing"]], 0)))
case$q_r <- q_r$q_m3s[match(case$id, q_r$id)]
pick_b <- q_b$pick[match(case$id, q_b$id)] %in% TRUE
pick_r <- q_r$pick[match(case$id, q_r$id)] %in% TRUE
published_pick <- ifelse(pick_b, "wet_balance", ifelse(pick_r, "pcic_routed", NA))
flipped <- pick_b & !is.na(case$q_r)
g_flow <- rbind(sla_gap_table(case[pick_b, ], "publishing the balance"),
                sla_gap_table(case[pick_r, ], "publishing routed PCIC"),
                sla_gap_table(case[!pick_b & !pick_r, ], "with neither source"))

# ---- the stations and sites that read such a segment ----------------------------------------------
frame <- tb_frame_read(file.path(root, "temp_baseline"))  # the frame its report names, its content held to its key
fr <- frame$stations
f_st <- file.path(root, "wb", sprintf("stations_%s.rds", wb_shipped_release))
st <- readRDS(f_st)
stopifnot(identical(st$release, wb_shipped_release))
loggers <- do.call(rbind, lapply(names(wet_logger_versions), function(s) {
  utils::read.csv(system.file("extdata", "temp_loggers", sprintf("%s_%s_placement.csv", s, wet_logger_versions[[s]]), package = "wet"))
}))
loggers <- loggers[!is.na(loggers$tree_linear_feature_id), ]
reg <- utils::read.csv(system.file("extdata", "station_sources", sprintf("regulation_%s.csv", wet_bcenv_snapshot), package = "wet"))
reg <- reg[!is.na(reg$linear_feature_id), ]
sites <- utils::read.csv("scripts/departure_sites.csv")
sites <- sites[sites$kind == "ungauged", ]
mouth <- vapply(sites$blue_line_key, function(b) {
  DBI::dbGetQuery(conn, "SELECT linear_feature_id::float8 AS id FROM whse_basemapping.fwa_stream_networks_sp
    WHERE blue_line_key = $1 ORDER BY downstream_route_measure, linear_feature_id LIMIT 1", params = list(b))$id
}, 0)
DBI::dbDisconnect(conn)
readers <- list(
  `gauges of the water temperature baseline's frame` = list(fr$station_number, fr$linear_feature_id),
  `placed water temperature loggers` = list(loggers$station_number, loggers$tree_linear_feature_id),
  `accepted calibration gauges of the water balance` = with(st$stations[st$stations$accepted, ], list(station_number, linear_feature_id)),
  `accepted short-record test gauges` = with(st$test[st$test$accepted, ], list(station_number, linear_feature_id)),
  `stations outside HYDAT with a regulation snap` = list(reg$station_number, reg$linear_feature_id),
  `ungauged departure sites, at the mouth` = list(sites$site_id, mouth)
)
stopifnot(all(unlist(lapply(readers, `[[`, 2)) %in% x$id))
read_lines <- unlist(lapply(names(readers), function(n) {
  j <- match(readers[[n]][[2]], case$id)
  hit <- which(!is.na(j))
  hit <- hit[order(-abs(case$gap[j[hit]]), readers[[n]][[1]][hit])]
  c(sprintf("%s: %d of %d", n, length(hit), length(j)),
    sprintf("  %-14s segment %-9.0f %s  polygon %10.2f km2  tree %10.2f km2  %+7.2f %%  pick %s",
            readers[[n]][[1]][hit], case$id[j[hit]], case$wsg[j[hit]], case$a_lut[j[hit]], case$a_tree[j[hit]],
            100 * case$gap[j[hit]],
            published_pick[j[hit]]))
}))

# ---- the checks --------------------------------------------------------------------------------------
# The class read from codes, against the ground: does the lowest segment of the line carrying the
# polygon's own local code sit below the segment? Local codes run out of order on some lines, and
# there the polygon coded below a segment lies above it, so this is counted, not required.
at <- ground$at[match(case$id, ground$id)]
above <- which(at > case$drm)
below <- c(below = sum(at < case$drm, na.rm = TRUE), above = length(above), none = sum(is.na(at)))
other_code <- x$on_tree & x$other_code
fork <- c(all = sum(other_code), own = sum(other_code & x$own_line), off = sum(other_code & !x$own_line))
five <- c(17076630, 17077989, 17078112, 17077858, 17077857)
five_tree <- c(1056.0, 881.7, 881.7, 881.7, 881.7)
k5 <- match(five, case$id)
fw <- match(701462986, case$id)
log_rule <- sla_rule_area(x$class, log10(x$a_lut), log10(x$a_tree))
off_rule <- !trait_equal(log_rule, x$log_pub, "log_area")
checks <- c(
  `the lookup's polygon is the published one on every segment` =
    sum(!((is.na(x$wf) & is.na(x$wf_pub)) | (x$wf %in% x$wf_pub & x$wf == x$wf_pub)), na.rm = FALSE) %in% 0L,
  `segments on their own stream at another local code, the fwapg fork's count: 71,402` =
    identical(unname(fork["all"]), 71402L),
  `the five Bulkley segments of #364 are in the case, at the polygon's 1,103 km2 and the tree's 1,056.0 and 881.7` =
    !anyNA(k5) && all(round(case$a_lut[k5]) == 1103) && identical(round(case$a_tree[k5], 1), five_tree),
  `logger NHG_01FW022's segment is in the case, at 3,353.0 km2 at the polygon's outlet` =
    !is.na(fw) && round(case$a_lut[fw], 1) == 3353.0 && "NHG_01FW022" %in% loggers$station_number[loggers$tree_linear_feature_id == 701462986],
  `the rule restated gives the same segments in the case` =
    setequal(rule$linear_feature_id[rule$case], case$id),
  `the balance's annual flow is its polygon's wherever that has one, over the main-flow tree's area in the case` =
    off[["flow"]] == 0 && nrow(at_outlet) > 0,
  `area_source reads mainflow_tree on the balance's rows in the case and polygon on every other` = off[["mark"]] == 0,
  `every pick is the one routed PCIC's flow against the balance's at the polygon's outlet gives` = off[["pick"]] == 0,
  `the catchment tree publishes the rule's area on every segment, the tree's in the case and the polygon's elsewhere` =
    !any(off_rule)
)

# ---- the report ----------------------------------------------------------------------------------------
quartiles <- function(g) paste(sprintf("%.1f %%", 100 * stats::quantile(g, c(.25, .5, .75))), collapse = ", ")
pct <- function(a, b) sprintf("%.1f %%", 100 * a / b)
lines <- c(
  "Segments whose lookup polygon is measured further down their river (#364), by scripts/segment_lut_area.R",
  if (plant) "PLANTED ERROR: the class is read the other way round",
  "",
  sprintf("catchment tree: live parts md5 %s, built %s", wet_catalog_digest(cat_t), attr(cat_t, "built")),
  sprintf("discharge tree: %s parts md5 %s, built %s", if (local_tree) "UNPUBLISHED" else "live",
          wet_catalog_digest(cat_q), attr(cat_q, "built")),
  sprintf("fwapg %s, the commit the catchment build names, and the discharge build for its routed PCIC", fwapg_commit),
  sprintf("main-flow tree: md5 %s over the sources, areas and polygons read (fwapg records no commit for it)", tree_md5),
  sprintf("lookup: md5 %s over the segments and the polygons it gives them", lut_md5),
  sprintf("the polygons' areas: province run %s, the one the catchment tree names", basename(run_dir)),
  sprintf("baseline frame %s; stations file md5 %s", frame$key, unname(tools::md5sum(f_st))),
  "",
  "The case (downstream): a segment on its polygon's own line whose lookup polygon has a local code below its own.",
  "The catchment tree's area and the balance's flow stand on the main-flow tree's area there; the balance's depth",
  "and coverage are its polygon's, and routed PCIC's rows are not adjusted.",
  "The gap is the area at the outlet over the main-flow tree's, less one.",
  "", "## Every segment, by where its lookup polygon is coded", tab(classes), "",
  sprintf("the case: %s tree segments (%s of the tree's %s), %s km, in %d of %d watershed groups, on %s polygons",
          fmt_n(nrow(case)), pct(nrow(case), sum(x$on_tree)), fmt_n(sum(x$on_tree)), fmt_n(as.integer(round(sum(case$len) / 1000))),
          length(unique(case$wsg)), nrow(groups), fmt_n(length(unique(case$wf)))),
  sprintf("published trait_status in the case: %s",
          paste(names(table(case$status)), fmt_n(as.integer(table(case$status))), collapse = ", ")),
  "", "## The gap in the case, segments past each size either way", tab(g_case), "",
  sprintf("reading high by over 1 %%: %s; low by over 1 %%: %s", fmt_n(sum(case$gap > 0.01)), fmt_n(sum(case$gap < -0.01))),
  sprintf("the gap's quartiles: %s", quartiles(case$gap)),
  "Basin size is the tree's area.",
  "",
  "## Where the polygon's local code sits on the segment's line",
  sprintf("below the segment: %s; above it: %s, on %s lines whose local codes run out of order; on no segment of the line: %s",
          fmt_n(below[["below"]]), fmt_n(below[["above"]]), fmt_n(length(unique(case$blk[above]))), fmt_n(below[["none"]])),
  sprintf("those above: the gap's quartiles %s; low by over 1 %%: %d of the %d in the case", quartiles(case$gap[above]),
          sum(case$gap[above] < -0.01), sum(case$gap < -0.01)),
  "", "## The control: segments whose polygon carries their own code", tab(g_control), "",
  "There the tree routes side channels and cut-offs that codes do not, so it is another estimate, not a correction.",
  "", sprintf("## Places a line's area falls by over %g %% of the area below, going downstream", 100 * sla_fall),
  "(neighbouring main-flow tree segments on their own line)",
  sprintf("%-28s %6s places on %6s lines; the upper Bulkley's line (%s): %d", names(falls),
          fmt_n(vapply(falls, `[[`, 0L, "places")), fmt_n(vapply(falls, `[[`, 0L, "lines")), bulkley, vapply(falls, on_bulkley, 0L)),
  sprintf(paste("of the %s at the polygons' outlets, the tree's area in the case mends %s and leaves %s;",
                "it adds %s where the two areas meet"),
          fmt_n(sum(was)), fmt_n(sum(was & !now)), fmt_n(sum(was & now)), fmt_n(sum(now & !was))),
  "", "## How the tree came by its area in the case, with the gap", tab(how), "",
  "From fwapg.mainflow_tree_area and mainflow_tree_area_polygons. The tree gives a whole polygon to the highest",
  "segment lying in it, so land beside or below that segment is counted at it; the tables do not say how much.",
  "", "## Flow published in the case", tab(g_flow), "",
  sprintf("of the balance's picks, routed PCIC has a flow far below it (under %g of it) on %s; the rest have no routed flow",
          routed_far_low, fmt_n(sum(flipped))),
  "Routed PCIC's rows are not adjusted: fwapg shares the flow generated above each of PCIC's outlets by the area at",
  "the polygon's outlet (NewGraphEnvironment/fwapg#68), and runoff_mm is over it. The pick compares its flow with the",
  "balance's at that outlet.",
  "", "## Who reads such a segment", read_lines,
  "", "## Checks",
  sprintf("on their own stream at another local code: %s = %s on their own line and %s off it", fmt_n(fork[["all"]]),
          fmt_n(fork[["own"]]), fmt_n(fork[["off"]])),
  sprintf("%s -> %s", names(checks), ifelse(checks, "pass", "FAIL")),
  if (any(off_rule)) {
    sprintf("segments whose published area is not the rule's: %s, of them in the case %s", fmt_n(sum(off_rule)),
            fmt_n(sum(off_rule & x$class == "downstream")))
  },
  sprintf("annual rows checked: %s of the balance and %s of routed PCIC; off the rule: %d flows, %d marks, %d picks",
          fmt_n(nrow(q_b)), fmt_n(nrow(q_r)), off[["flow"]], off[["mark"]], off[["pick"]])
)
writeLines(lines, f_report)
cat(lines, sep = "\n")
stamp("wrote ", f_report)
if (!all(checks)) quit(status = 1L)
