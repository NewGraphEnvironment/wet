# The Fraser's scenario flows from PCIC's gridded CMIP5 runs (#382): mean annual and monthly flow for
# 1981-2010, 2011-2040, 2041-2070 and 2070-2099 per run, accumulated over the Fraser's polygons,
# taken to every segment and checked. Nothing is published, and no per-segment table is written.
#
#   WET_DATA_ROOT=<data dir> WET_SCENARIO_OUT_FETCH=1 Rscript scripts/scenario_output.R   # fetch, exit
#   WET_DATA_ROOT=<data dir> Rscript scripts/scenario_output.R                            # build, report
#
# What a run, a period, a depth, a flow and a change are is fixed in scripts/scenario_output_lib.R.
#
# PCIC's robots.txt disallows /data/, and the owner chose to read it politely (#241, 2026-12-19; #385,
# 2026-12-28, for these files): one request at a time, 10 s apart, waiting when PCIC asks, naming wet
# and its repository, under the lock that keeps one reader at PCIC, every request logged to
# <data root>/logs/385/scenario_output_fetch.tsv (research/pcic_hydrology.md, "Access and robots.txt").
# With WET_SCENARIO_OUT_FETCH unset no request is made: every gridded read goes to an address that
# refuses. A later run and period whose files are not all cached is reported "not built", and a
# missing file of 1981-2010 stops the build. The fetch asks for every run's 2099 first, and a file
# already cached is not asked for again.
#
# The build needs the 720 files of 1981-2010 rule 5 read (scripts/scenario_basis.R) and a database
# holding the main-flow tree and the lookup the published flow tables were built on. Before it
# accumulates anything it holds the database to those, and checks that the 720 files are there; that
# they, and PNWNAmet's 60, are the ones rule 5 read is checked by md5 after, before the report is written.
# It needs no province run and no fit. WET_WORKERS (default 4) processes accumulate.
#
# Accumulations are kept under <data root>/scenario_output/. Report: data/checks/scenario_output_<release>.txt
# (tracked), byte-identical on a rerun at one commit with no fetch running. Findings: research/pcic_scenarios.md.
# Connection from WET_PG*.

devtools::load_all(quiet = TRUE)
source("scripts/wb_fit_lib.R")           # wb_release(), wb_report()
source("scripts/pcic_routed_lib.R")      # routed_own_line_sql
source("scripts/scenario_output_lib.R")  # so_*, and the reader, the area rule and parity_lines()

git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
release <- wb_release()
# the tracked reports the build is held to
f_ref <- vapply(c(basis = "scenario_basis", pilot = "channel_scale_pilot", segrep = "segment_output"), wb_report, "",
                release = release)
dirty <- git("status", "--porcelain", "--", "R", "scripts", "inst/vignette-data", f_ref)
if (length(dirty)) stop("commit these first, so the recorded commit can rebuild the report:\n",
                        paste(dirty, collapse = "\n"))
wet_commit <- git("rev-parse", "--short=8", "HEAD")
data_root <- Sys.getenv("WET_DATA_ROOT", "data")
stopifnot(dir.exists(data_root))
mode <- Sys.getenv("WET_SCENARIO_OUT_FETCH")
if (!mode %in% c("", "0", "1")) stop("WET_SCENARIO_OUT_FETCH is unset, 0 or 1, not ", mode, call. = FALSE)
workers <- as.integer(Sys.getenv("WET_WORKERS", "4"))
# a gridded cache miss fails, asking nothing; only the fetch below lifts this
options(wet.pcic_base = "http://127.0.0.1:9")
pcic_dir <- file.path(data_root, "pcic")
acc_dir <- file.path(data_root, "scenario_output")
f_log <- file.path(data_root, "logs", "385", "scenario_output_fetch.tsv")
f_report <- file.path("data", "checks", sprintf("scenario_output_%s.txt", release))
basis <- readLines(f_ref[["basis"]])
pilot <- readLines(f_ref[["pilot"]])
segrep <- readLines(f_ref[["segrep"]])
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
pg <- function() {
  DBI::dbConnect(RPostgres::Postgres(),
                 host = Sys.getenv("WET_PGHOST", "localhost"),
                 port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                 dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                 user = Sys.getenv("WET_PGUSER", "postgres"),
                 password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10)
}

# ---- the files, probed before the paced transport is in place -------------------------------------
conn <- pg()
bbox <- so_bbox(conn)
need <- so_need(bbox, pcic_dir)
log <- read_fetch_log(f_log)   # read with the files, so the report's two counts are of one moment
is_base <- need$y %in% so_periods[[so_base]]
if (anyNA(need$file[is_base])) {
  stop(sum(is.na(need$file[is_base])), " of the ", sum(is_base), " files of 1981-2010 are not cached in ", pcic_dir,
       " under the Fraser's box: this is not the cache rule 5 was scored from", call. = FALSE)
}
stamp(sum(!is.na(need$file)), " of ", nrow(need), " one-year files are cached")

# ---- the fetch: ask, cache, exit -------------------------------------------------------------------
if (mode == "1") {
  DBI::dbDisconnect(conn)
  todo <- so_fetch_order(need[is.na(need$file), ])
  stamp("to fetch: ", nrow(todo), " one-year files")
  install_paced_transport()
  options(wet.pcic_base = NULL)   # PCIC's own address, from here on
  so_fetch(todo, bbox, pcic_dir, f_log)
  stamp("fetched ", nrow(todo), " files; now build with WET_SCENARIO_OUT_FETCH unset")
  quit(save = "no")
}

n_later <- so_hold_sizes(need)

# ---- the database is the one the published flow tables were built on --------------------------------
rd <- sfl_segments(pg, routed_own_line_sql, workers)
input_lines <- so_hold_inputs(rd, segrep)
stamp("the main-flow tree, the lookup and the segments further down their river are the segment report's")

# ---- the Fraser's polygons and segments --------------------------------------------------------------
ws <- wet_ws_fetch(conn, "100")
irr <- wet_upstream_irregular(conn, "100")
basin_md5 <- so_basin_md5(ws, irr)
seg <- rd$seg[rd$seg$watershed_feature_id %in% ws$watershed_feature_id, ]
seg <- seg[order(seg$linear_feature_id), ]
rm(rd)
n_seg <- so_basin_segments(segrep, "100")
if (nrow(seg) != n_seg) stop(nrow(seg), " segments with a polygon in the Fraser, the segment report counts ", n_seg)
stamp(nrow(ws), " polygons, ", nrow(seg), " segments, ", sum(seg$case), " of them further down their river")

# four of the pilot's six Fraser sites, and rule 5's gauges with their segments from the bundle it read
sites <- utils::read.csv(file.path("scripts", "channel_scale_sites.csv"), colClasses = "character")
sites <- sites[match(c("salmon", "quesnel", "hope", "lillooet"), sites$site_id), ]
f_bundle <- file.path("inst", "vignette-data", "monthly_values.rds")
so_hold_bundle(unname(tools::md5sum(f_bundle)), basis)
gb <- readRDS(f_bundle)$gauges
g <- so_gauges(basis)
g$linear_feature_id <- gb$linear_feature_id[match(g$station_number, gb$station_number)]
ws_of <- function(lfid) {
  i <- match(as.integer(lfid), seg$linear_feature_id)
  if (anyNA(i)) stop("a site or gauge's segment is not among the Fraser's", call. = FALSE)
  i
}
g_seg <- ws_of(g$linear_feature_id)
site_ws <- seg$watershed_feature_id[ws_of(sites$linear_feature_id)]

# ---- the accumulations -------------------------------------------------------------------------------
tasks <- merge(data.frame(period = names(so_periods), stringsAsFactors = FALSE), so_runs[c("run", "gcm", "rcp")])
tasks <- tasks[order(match(tasks$period, names(so_periods)), match(tasks$run, so_runs$run)), ]
tasks$n_cached <- mapply(function(run, period) {
  sum(!is.na(need$file[need$run == run & need$y %in% so_periods[[period]]]))
}, tasks$run, tasks$period)
tasks$built <- tasks$n_cached == 60L
todo <- rbind(data.frame(run = so_pnw_run, period = so_base), tasks[tasks$built, c("run", "period")])
todo <- lapply(seq_len(nrow(todo)), function(i) as.list(todo[i, ]))
code_md5 <- so_code_md5()
wsg_oracle <- "SALR"   # the headwater group scripts/mad_parity.R documents, in the Fraser
pairs <- wet_upstream_pairs(conn, wsg_oracle)
DBI::dbDisconnect(conn)   # everything the database gives is read

one_task <- function(x) {
  years <- so_periods[[x$period]]
  files <- so_files(x$run, years, bbox, pcic_dir)
  t0 <- Sys.time()
  a <- so_cache(acc_dir, x$run, x$period, files, basin_md5, code_md5,
                function() so_depths(x$run, years, bbox, pcic_dir, ws, irr))
  a$secs <- as.numeric(Sys.time() - t0, units = "secs")
  c(x, a[c("files_md5", "made", "secs")], list(n = length(files)))
}
# PNWNAmet accumulated afresh: the same as the one kept, so the accumulations read from the cache are
# what the code as it stands makes; and against the two other ways of making it, wet_upstream_mean() at
# every polygon for one month and the pairwise join over one group
one_check <- function(kept) {
  m <- so_monthly(so_pnw_run, so_periods[[so_base]], bbox, pcic_dir)
  d <- so_accumulate(m, ws, irr)
  list(same = identical(as.list(d), as.list(kept)),
       identity = so_identity(d, m, ws, irr, month = 6L), oracle = so_oracle(d, m, ws, pairs))
}
cl <- parallel::makeCluster(workers)
invisible(parallel::clusterEvalQ(cl, {
  suppressMessages(devtools::load_all(quiet = TRUE))
  source("scripts/scenario_output_lib.R")
  options(wet.pcic_base = "http://127.0.0.1:9")   # a worker makes no request either
}))
parallel::clusterExport(cl, c("bbox", "pcic_dir", "acc_dir", "basin_md5", "code_md5", "ws", "irr", "pairs"))
# PNWNAmet alone first: its parity is the check of the path the runs then take
pnw <- parallel::clusterApplyLB(cl, todo[1], one_task)[[1]]
read_acc <- function(run, period, files_md5) {
  key <- so_key(run, period, files_md5, basin_md5, code_md5)
  x <- readRDS(file.path(acc_dir, sprintf("%s_%s_%s.rds", run, period, substr(key, 1, 12))))
  stopifnot(identical(x$key, key), identical(x$d$watershed_feature_id, ws$watershed_feature_id))
  x$d
}
hold <- so_hold_files(so_pnw_run, pnw$n, pnw$files_md5, basis)
d <- read_acc(so_pnw_run, so_base, pnw$files_md5)
i <- match(site_ws, d$watershed_feature_id)
# as rule 5 converted: the total-area mean, the twelve months' sum, 365 days
q_par <- wet_mm_to_m3s(rowSums(d[i, so_months]) * d$coverage[i], d$upstream_area_m2[i])
par_lines <- parity_lines(stats::setNames(q_par, sites$site_id), pilot)
stamp("PNWNAmet at four of the pilot's six sites: equal; its accumulation ",
      if (pnw$made) sprintf("made in %.0f s", pnw$secs) else "cached")

chk <- parallel::clusterApplyLB(cl, list(d), one_check)[[1]]
if (!chk$same) {
  stop("PNWNAmet's kept accumulation is not what the code makes now: raise so_version, or if only the software ",
       "under it moved, set ", acc_dir, " aside", call. = FALSE)
}
tol <- 1e-9
if (chk$identity > tol || chk$oracle$area > tol || chk$oracle$depth > tol) {
  stop(sprintf("the accumulation is not the other functions': identity %.1e, join's area %.1e, depth %.1e",
               chk$identity, chk$oracle$area, chk$oracle$depth), call. = FALSE)
}
stamp("the kept accumulation is the one made afresh, and the identity and the pairwise join hold")

done <- parallel::clusterApplyLB(cl, todo[-1], one_task)
parallel::stopCluster(cl)
acc <- do.call(rbind, lapply(done, function(x) data.frame(x[c("run", "period", "files_md5", "n", "made", "secs")])))
stamp(sum(acc$made), " accumulations made", if (any(acc$made)) sprintf(", %.0f s each", mean(acc$secs[acc$made])),
      "; ", sum(!acc$made), " from the cache")
for (k in which(acc$period == so_base)) hold <- c(hold, so_hold_files(acc$run[k], acc$n[k], acc$files_md5[k], basis))
tasks$files_md5 <- acc$files_md5[match(paste(tasks$run, tasks$period), paste(acc$run, acc$period))]

# ---- to the segments, a run and period at a time ------------------------------------------------------
# kept: every segment's annual flow, and all thirteen at the gauges
q_ann <- list()
q_gauge <- list()
count <- list()
for (k in which(tasks$built)) {
  nm <- paste(tasks$run[k], tasks$period[k])
  s <- so_segment(read_acc(tasks$run[k], tasks$period[k], tasks$files_md5[k]), seg)
  v <- !is.na(s$q_m3s[, 1])
  # the months' volumes are the year's on every segment
  stopifnot(identical(rowSums(is.na(s$q_m3s)), 13 * !v),
            max(abs(s$q_m3s[v, -1] %*% wet_month_days() / 365.25 - s$q_m3s[v, 1])) <= 1e-9 * max(s$q_m3s[v, 1]))
  q_ann[[nm]] <- s$q_m3s[, 1]
  q_gauge[[nm]] <- s$q_m3s[g_seg, ]
  count[[nm]] <- c(value = sum(v), zero = sum(s$q_m3s[v, 1] == 0), tree = sum(v & s$area_source == "mainflow_tree"),
                   off = sum(v & !seg$own_line), part = sum(v & s$coverage < 1))
}
stamp(length(q_ann), " run-periods taken to the segments")

# ---- the changes ----------------------------------------------------------------------------------------
later <- setdiff(names(so_periods), so_base)
combos <- expand.grid(period = later, rcp = so_rcps, stringsAsFactors = FALSE)
combos$built <- mapply(function(p, r) all(tasks$built[tasks$rcp == r & tasks$period == p]), combos$period, combos$rcp)
runs_of <- function(rcp) so_runs$run[so_runs$rcp == rcp]
# a row a place, a column a model: the percent and the flow change of one pathway and period
change_of <- function(q, rcp, period, col = NULL) {
  at <- function(nm) if (is.null(col)) q[[nm]] else q[[nm]][, col]
  x <- lapply(runs_of(rcp), function(r) so_change(at(paste(r, so_base)), at(paste(r, period))))
  each <- function(what) vapply(x, `[[`, numeric(length(x[[1]]$dq)), what)
  list(pct = each("pct"), dq = each("dq"))
}
agree <- function(pct) {
  up <- rowSums(pct > 0)
  down <- rowSums(pct < 0)
  ifelse(up %in% ncol(pct), "all up", ifelse(down %in% ncol(pct), "all down", "-"))
}
pc <- function(x, d = 0) ifelse(is.na(x), "-", sprintf("%+.*f", d, x + 0))
cell <- function(en) sprintf("%s(%s,%s)", pc(en$median), pc(en$lowest), pc(en$highest))
glacier_cut <- 0.05
label <- c(rcp45 = "RCP 4.5", rcp85 = "RCP 8.5")

gauge_lines <- character()
month_lines <- character()
seg_lines <- character()
g_sum <- character()
for (k in seq_len(nrow(combos))) {
  rcp <- combos$rcp[k]
  p <- combos$period[k]
  if (!combos$built[k]) {
    no <- sprintf("%s  %s not built: the period's files are not all cached", label[[rcp]], p)
    g_sum <- c(g_sum, no)
    seg_lines <- c(seg_lines, no)
    gauge_lines <- c(gauge_lines, no)
    month_lines <- c(month_lines, no)
    next
  }
  a <- change_of(q_gauge, rcp, p, 1L)
  en <- so_ensemble(a$pct)
  dq <- so_ensemble(a$dq)
  base <- so_ensemble(vapply(runs_of(rcp), function(r) q_gauge[[paste(r, so_base)]][, 1], numeric(nrow(g))))$median
  ag <- agree(a$pct)
  gauge_lines <- c(gauge_lines, sprintf("%-8s %s  %s %7.3f%s %11.3f %10s %8s %8s %8s  %s", g$station_number,
                                        label[[rcp]], p, g$glacier, ifelse(g$glacier > glacier_cut, "*", " "), base,
                                        pc(dq$median, 3),
                                        pc(en$median, 1), pc(en$lowest, 1), pc(en$highest, 1), ag))
  mo <- lapply(2:13, function(m) so_ensemble(change_of(q_gauge, rcp, p, m)$pct))
  month_lines <- c(month_lines, sprintf("%-8s %s  %s %s", g$station_number, label[[rcp]], p,
                                        do.call(paste, lapply(mo, function(x) sprintf("%16s", cell(x))))))
  keep <- g$glacier <= glacier_cut
  med <- function(x) pc(stats::median(x, na.rm = TRUE))
  g_sum <- c(g_sum, sprintf("%s  %s %6s %9d %9d  %6s %s", label[[rcp]], p, pc(stats::median(en$median), 1),
                            sum(ag == "all up"), sum(ag == "all down"), pc(stats::median(en$median[keep]), 1),
                            paste(sprintf("%5s", vapply(mo, function(x) med(x$median), "")), collapse = "")))
  x <- change_of(q_ann, rcp, p)$pct
  es <- so_ensemble(x)
  ok <- !is.na(es$median)
  qu <- stats::quantile(es$median[ok], c(0.05, 0.25, 0.5, 0.75, 0.95), names = FALSE)
  ags <- agree(x[ok, , drop = FALSE])
  seg_lines <- c(seg_lines, sprintf("%s  %s %9d %s %8.1f %8.1f", label[[rcp]], p, sum(ok),
                                    paste(sprintf("%7s", pc(qu, 1)), collapse = " "), 100 * mean(ags == "all up"),
                                    100 * mean(ags == "all down")))
  stamp("changes: ", label[[rcp]], " ", p)
}

# ---- report --------------------------------------------------------------------------------------------------
log_line <- if (is.null(log)) {
  "requests logged: none"
} else {
  sprintf("requests logged: %d, %d of them answered 200, %.1f GiB, %s to %s (<data root>/logs/385/%s)", nrow(log),
          sum(log$code == "200"), sum(as.numeric(log$bytes)) / 2^30, min(log$utc), max(log$utc), basename(f_log))
}
n_val <- unique(vapply(count, `[[`, 1, "value"))
stopifnot(length(n_val) == 1L)   # one mask of cells for every run
n_big <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
rep <- c(
  "# The Fraser's scenario flows from PCIC's gridded CMIP5 runs (#382)",
  "",
  sprintf("wet commit %s; nothing here is published", wet_commit),
  "definitions: scripts/scenario_output_lib.R. A change is within one run, against its own 1981-2010.",
  input_lines,
  sprintf("polygons and irregular pairs: %d and %d, md5 %s", nrow(ws), nrow(irr), basin_md5),
  sprintf("accumulation code: md5 %s, version %d", code_md5, so_version),
  log_line,
  "",
  "## Checks",
  "each run's 1981-2010 files against rule 5's report (data/checks/scenario_basis):",
  hold,
  sprintf("the files after 2010: %d cached, each the size of a whole common or leap year's of 1981-2010 within 0.1 %%",
          n_later),
  "PNWNAmet's accumulation made afresh: identical to the one kept",
  "PNWNAmet's annual flow by this accumulation (365 days, the total-area mean) against the pilot's wet acc:",
  par_lines,
  sprintf("covered mean x coverage against wet_upstream_mean()'s total mean, June, %d polygons: within %.0e (relative)",
          nrow(ws), tol),
  sprintf("the pairwise join over %s, %d polygons, area upstream and twelve depths: within %.0e (relative)", wsg_oracle,
          chk$oracle$n, tol),
  sprintf("segments with a polygon in the Fraser: %d, the segment report's count for basin 100", nrow(seg)),
  "",
  "## Runs and periods",
  "run                       period     files  md5 of md5s",
  sprintf("%-25s %s %5d  %s", tasks$run, tasks$period, tasks$n_cached,
          ifelse(tasks$built, tasks$files_md5, "not built: files not all cached")),
  "",
  "## Segments",
  "Of the segments, by run and period: with a value; with an annual flow of zero; scaled to the main-flow tree's area",
  "(area_source mainflow_tree); off their polygon's own line, carrying its flow; under full coverage",
  "run                       period        value     zero     tree  off line  part cover",
  sprintf("%-25s %s %9.0f %8.0f %8.0f %9.0f %11.0f", tasks$run[tasks$built], tasks$period[tasks$built],
          vapply(count, `[[`, 1, "value"), vapply(count, `[[`, 1, "zero"), vapply(count, `[[`, 1, "tree"),
          vapply(count, `[[`, 1, "off"), vapply(count, `[[`, 1, "part")),
  sprintf("segments measured further down their river: %d of the %d", sum(seg$case), nrow(seg)),
  "",
  "## Annual flow over the segments",
  "The six models' median change in annual flow (percent) on each segment: its quantiles over the segments, and the",
  "share of segments (percent) where all six models agree in sign",
  "pathway  period     segments      5%     25%     50%     75%     95%   all up all down",
  seg_lines,
  "",
  sprintf("## At the %d gauges rule 5 scored", nrow(g)),
  "Median over the gauges of the six models' median change (percent): the year, the gauges where all six agree in",
  sprintf("sign, the year without the %d gauges more than 5 %% glacier (the CMIP5 runs carry no glacier model), and",
          sum(g$glacier > glacier_cut)),
  "each month",
  paste0("pathway  period      year    all up  all down  no gl.", paste(sprintf("%5s", month.abb), collapse = "")),
  g_sum,
  "",
  "Each gauge: glacier share (* over 0.05), the six models' median 1981-2010 annual flow (m3/s), their median change",
  "in m3/s, and their median, lowest and highest change in percent",
  "station  pathway  period    glacier   base m3/s  d m3/s    median   lowest  highest  sign",
  gauge_lines,
  "",
  "Each gauge by month: the six models' median(lowest,highest) change in percent",
  paste0("station  pathway  period    ", paste(sprintf("%17s", month.abb), collapse = "")),
  month_lines,
  "",
  "## What a published set would hold",
  "Rows of 13 (the year and twelve months) for every segment with a value, off-line segments included:",
  sprintf("each model's values, 12 runs: %s rows a period, %s for the four", n_big(n_val * 13 * 12),
          n_big(n_val * 13 * 48)),
  sprintf("the ensemble alone, one row a pathway: %s rows a period, %s for the four", n_big(n_val * 13 * 2),
          n_big(n_val * 13 * 8)),
  if (!all(tasks$built)) {
    sprintf("%d of the %d runs and periods are not built; the counts assume the same cells hold values",
            sum(!tasks$built), nrow(tasks))
  }
)
writeLines(rep, f_report)
stamp("wrote ", f_report)
