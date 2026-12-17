# PCIC's channel-scale water temperature at the stations (#240, #219): daily error and degree
# days of hydromosaic's routed water temperature, set beside the whole-station baseline (#213)
# on its truth set, under the rule registered in scripts/channel_temp_rule.R at 80e61738
# before this script existed or any PCIC water temperature at a frame station was read.
#
#   WET_FWAPG_COMMIT=<sha> WET_DATA_ROOT=<data dir> [WET_CHANNEL_DRY=1 | WET_CHANNEL_FETCH=1] \
#     Rscript scripts/channel_temp_compare.R
#
# PCIC's robots.txt disallows /hydromosaic; the owner chose to read it politely (#240, decision
# 1a): no request unless WET_CHANNEL_FETCH=1, then one at a time through
# scripts/channel_scale_lib.R (at least 10 s apart, a wait on every 429 and 503, a user agent naming wet
# and its repository, the lock), each
# logged to <data root>/logs/240/channel_temp_fetch.tsv. WET_CHANNEL_DRY=1 asks nothing: it
# prints an estimate of the listings and bulk requests a fetching run would make, and stops. It
# errs both ways: an outlet not yet listed is counted in every run (too many), and a batch
# halved on a 422 asks again (too few). With neither, the
# run reads only the cache and stops on anything it lacks.
#
# Inputs: the holdout frame and scores the tracked data/checks/temp_baseline.txt names (under
# <data root>/temp_baseline/), the water cache it names (<data root>/temp_fill/), fwapg's pcic
# schema (WET_FWAPG_COMMIT names its build, held to the tracked routed report), the pilot's
# listings (<data root>/channel_scale/raw/services/listing/, seeded into the shared cache
# <data root>/channel_scale/listing/ with no request) and the shared bulk cache
# (<data root>/channel_scale/bulk/). Connection from WET_PG*.
# Report: data/checks/channel_temp_compare.txt, byte-identical on a rerun from the cache.
# Findings: research/pcic_channel_scale.md.
#
# A misquote in the rule's "known before registration" list, found in code review after the
# fetch: it gives the baseline's daily RMSE as 1.94 degC for regression in both pools, where
# data/checks/temp_baseline.txt prints 1.94 blocked and 1.96 leak-free. No threshold or statistic
# reads it; the rule file is left as registered, since an amendment would move its registration
# after the first request.

f_rule <- "scripts/channel_temp_rule.R"
rule_commit <- "80e617389d296b62fdb6e7cbe684bc1029e862e6"
git <- function(...) {
  x <- suppressWarnings(system2("git", shQuote(c(...)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed: ", paste(x, collapse = " "))
  x
}
local({
  tmp <- tempfile()
  st <- system2("git", c("show", paste0(rule_commit, ":", f_rule)), stdout = tmp, stderr = FALSE)
  if (!identical(st, 0L)) stop("cannot read ", f_rule, " at its registering commit ", rule_commit, call. = FALSE)
  if (!identical(unname(tools::md5sum(tmp)), unname(tools::md5sum(f_rule)))) {
    stop(f_rule, " differs from its registering commit ", substr(rule_commit, 1, 8),
         ": an amendment is dated in the rule file and this commit moved with it", call. = FALSE)
  }
})
rule_utc <- as.POSIXct(as.numeric(git("show", "-s", "--format=%ct", rule_commit)), origin = "1970-01-01", tz = "UTC")
code_paths <- c("R", "scripts", "data-raw", "inst/vignette-data", "DESCRIPTION")
dirty <- git("status", "--porcelain", "--", code_paths, "data/checks")
if (length(dirty)) stop("commit these first, so the recorded commit can rebuild the report:\n",
                        paste(dirty, collapse = "\n"), call. = FALSE)
code_commit <- substr(git("log", "-1", "--format=%H", "--", code_paths), 1, 8)

# the baseline's code, as its scores ran it: the package, gsdd_year() and the water cache's reader
lib <- "scripts/temp_baseline_lib.R"
lib_md5 <- tools::md5sum(lib)
source(lib)
code <- tb_code_load(lib_md5)
source(f_rule)
source("scripts/channel_scale_lib.R")
source("scripts/wb_fit_lib.R")       # wb_release(), wb_report()
source("scripts/pcic_routed_lib.R")  # routed_*
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
utc_txt <- function(x) format(x, "%Y-%m-%d %H:%M:%S UTC", tz = "UTC")

data_root <- Sys.getenv("WET_DATA_ROOT", "data")
stopifnot(dir.exists(data_root))
options(wet.pcic_lock = file.path(data_root, "channel_scale", "pcic.lock"))
fetch <- identical(Sys.getenv("WET_CHANNEL_FETCH"), "1")
dry <- identical(Sys.getenv("WET_CHANNEL_DRY"), "1")
if (fetch && dry) stop("WET_CHANNEL_FETCH and WET_CHANNEL_DRY are both set", call. = FALSE)
f_log <- file.path(data_root, "logs", "240", "channel_temp_fetch.tsv")
listing_dir <- file.path(data_root, "channel_scale", "listing")
bulk_dir <- file.path(data_root, "channel_scale", "bulk")
pilot_services <- file.path(data_root, "channel_scale", "raw", "services")
f_report <- file.path("data", "checks", "channel_temp_compare.txt")
f_baseline <- file.path("data", "checks", "temp_baseline.txt")
release <- wb_release()

# ---- no request before the rule -----------------------------------------------------------------
first_fetch <- fetch_guard(read_fetch_log(f_log), rule_utc)

# ---- the baseline's inputs, held to its tracked report ------------------------------------------
bl <- readLines(f_baseline)
named <- function(tag) sub(paste0("^", tag, ": "), "", grep(paste0("^", tag, ": "), bl, value = TRUE))
gsdd_line <- grep("^gsdd [0-9.]+$", bl, value = TRUE)
if (length(gsdd_line) != 1L || !identical(gsdd_line, sprintf("gsdd %s", utils::packageVersion("gsdd")))) {
  stop("the installed gsdd (", utils::packageVersion("gsdd"), ") is not the one ", f_baseline, " was scored under",
       call. = FALSE)
}
if (!identical(named("code"), code)) {
  stop("the baseline's code at HEAD (", code, ") is not the code its tracked report names (", named("code"), ")",
       call. = FALSE)
}
fr <- tb_frame_read(file.path(data_root, "temp_baseline"))
if (!identical(fr$key, named("frame"))) stop("the frame is not the one ", f_baseline, " names", call. = FALSE)
sc <- readRDS(file.path(data_root, "temp_baseline", sprintf("scores_%s.rds", fr$key)))
if (!identical(sc$frame, fr$key) || !identical(sc$code, code)) {
  stop("the scores file was not made from this frame and code", call. = FALSE)
}
local({
  h <- grep("^ +run gsdd_mae ", bl)
  stopifnot(length(h) == 1L)
  rows <- bl[(h + 1L):(h + nrow(sc$summary))]
  run <- trimws(substr(rows, 1, regexpr(" [0-9.-]+ +[0-9.-]+ +[0-9.-]+ ", rows)))
  mae <- as.numeric(vapply(strsplit(trimws(sub(".*[a-z] +", "", rows)), " +"), `[`, "", 1L))
  got <- round(sc$summary$gsdd_mae[match(run, sc$summary$run)], 1)
  if (anyNA(got) || !identical(got, round(mae, 1))) {
    stop("the scores file's gsdd_mae are not the ones ", f_baseline, " prints", call. = FALSE)
  }
})
files <- fill_files(file.path(data_root, "temp_fill"))
want_inputs <- grep("^inputs ", bl, value = TRUE)
if (length(want_inputs) != 1L || !identical(tb_inputs_line(files), want_inputs)) {
  stop("the water and air caches are not the ones ", f_baseline, " names", call. = FALSE)
}
water <- fill_load(files)$water
baseline <- sc$verdict$baseline
st <- fr$stations
st$class <- ifelse(st$regulated %in% c("natural", "regulated"), st$regulated, "unflagged")
truth <- fr$truth
truth <- truth[order(truth$station_number, truth$year), ]
stamp(nrow(st), " stations; baseline ", baseline)

# ---- outlets ------------------------------------------------------------------------------------
fwapg_commit <- routed_commit()
conn <- DBI::dbConnect(RPostgres::Postgres(),
                       host = Sys.getenv("WET_PGHOST", "localhost"),
                       port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
                       dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
                       user = Sys.getenv("WET_PGUSER", "postgres"),
                       password = Sys.getenv("WET_PGPASSWORD", "postgres"),
                       connect_timeout = 10)
routed_fp <- routed_fingerprint(conn)
rr <- readLines(wb_report("pcic_routed_compare", release))
if (!routed_report_line(fwapg_commit) %in% rr || !paste("table:", routed_fp) %in% rr) {
  stop("the routed table or WET_FWAPG_COMMIT is not the tracked routed report's", call. = FALSE)
}
xw <- DBI::dbGetQuery(conn, "
  SELECT subid, dowsubid, islake, linear_feature_id::double precision AS linear_feature_id, blue_line_key,
         downstream_route_measure, flag
  FROM pcic.fwa_crosswalk ORDER BY subid")
stopifnot(!anyDuplicated(xw$subid))
w <- routed_weights(conn, st$linear_feature_id)
# what this script reads of fwapg beyond the routed table the fingerprint covers, named in the report
xw_md5 <- md5_text(utils::capture.output(write.csv(xw, row.names = FALSE)))
w_md5 <- md5_text(utils::capture.output(write.csv(w[c("linear_feature_id", "subid", "share")], row.names = FALSE)))
wi <- match(st$linear_feature_id, w$linear_feature_id)
st$subid <- w$subid[wi]
xi <- match(st$subid, xw$subid)
st$reason <- ifelse(is.na(wi) | is.na(st$subid), "no routed weights on its segment",
             ifelse(!is.na(xw$flag[xi]), paste0("its sub-basin's outlet is not placed (", xw$flag[xi], ")"),
             ifelse(xw$linear_feature_id[xi] != st$linear_feature_id, "its sub-basin's outlet is on another segment",
                    "")))
st$outlet <- ifelse(st$reason == "", st$subid, NA_integer_)
if (any(!is.na(st$outlet) & w$share[wi] != 1)) stop("a station's segment has an outlet share other than 1", call. = FALSE)
st$pcic_lake <- xw$islake[match(st$outlet, xw$subid)]
# the nearest placed outlet downstream of a station with none: its sub-basin's, else down dowsubid
down_placed <- function(s) {
  k <- 0L
  while (!is.na(s) && k < 1000L) {
    i <- match(s, xw$subid)
    if (is.na(i)) return(NA_integer_)
    if (is.na(xw$flag[i])) return(s)
    s <- xw$dowsubid[i]
    k <- k + 1L
  }
  NA_integer_
}
no_out <- st[is.na(st$outlet), c("station_number", "class", "area_km2", "subid", "reason")]
no_out$down <- vapply(no_out$subid, down_placed, 1L)
# FWA area at each downstream outlet's point (fwa_watershedatmeasure), cached by outlet
f_area <- file.path(data_root, "channel_temp", "outlet_area.rds")
area <- if (file.exists(f_area)) readRDS(f_area) else data.frame(subid = integer(), area_km2 = numeric())
need <- setdiff(stats::na.omit(no_out$down), area$subid)
for (s in sort(need)) {
  stamp("FWA area at outlet ", s)
  i <- match(s, xw$subid)
  a <- DBI::dbGetQuery(conn, sprintf("SELECT area_ha::double precision AS a FROM
    whse_basemapping.fwa_watershedatmeasure(%d, %.10g)", xw$blue_line_key[i], xw$downstream_route_measure[i]))$a
  area <- rbind(area, data.frame(subid = s, area_km2 = if (length(a) == 1L) a / 100 else NA_real_))
  dir.create(dirname(f_area), recursive = TRUE, showWarnings = FALSE)
  saveRDS(area[order(area$subid), ], f_area)
}
area <- area[order(area$subid), ]   # one row order whether read or grown here, for the md5 below
rownames(area) <- NULL
DBI::dbDisconnect(conn)
no_out$ratio <- area$area_km2[match(no_out$down, area$subid)] / no_out$area_km2
outlets <- sort(unique(stats::na.omit(st$outlet)))
stamp(length(outlets), " outlets at ", sum(!is.na(st$outlet)), " stations")

# ---- listings -----------------------------------------------------------------------------------
seeded <- listing_seed(outlets, listing_dir, file.path(pilot_services, "listing"))
uncached <- outlets[!file.exists(file.path(listing_dir, paste0(outlets, ".json.gz")))]
# from the pilot's cache alone, never this run's files, so a rerun batches as the fetching run did
served <- served_domains(pilot_services)
runs_of <- function(li) {
  li <- li[li$variable == "water_temp" & ((li$model == "PNWNAmet" & li$scenario == "historical") |
                                           (li$model != "PNWNAmet" & li$scenario == ct_scenario)), ]
  if (anyDuplicated(li$model)) stop("two water_temp rows for one model", call. = FALSE)
  li
}
if (dry) {
  # an outlet not yet listed is counted as listing every run the listed outlets name: an upper bound
  li_known <- lapply(setdiff(outlets, uncached), function(s) runs_of(listing(s, listing_dir, f_log, FALSE)))
  names(li_known) <- setdiff(outlets, uncached)
  models <- sort(unique(unlist(lapply(li_known, `[[`, "model"))))
  plan <- do.call(rbind, lapply(models, function(m) {
    has <- vapply(as.character(outlets), function(s) !s %in% names(li_known) || m %in% li_known[[s]]$model, TRUE)
    ids <- outlets[has]
    b <- bulk_plan(ids, m, if (m == "PNWNAmet") "historical" else ct_scenario, "water_temp", bulk_dir, served)
    data.frame(model = m, outlets = length(ids), batches = length(b),
               unknown_domain = sum(vapply(b, function(x) any(grepl("^prefix ", batch_key(x, served))), TRUE)))
  }))
  cat(sprintf("Dry run (no request made): %d outlets at %d stations\n", length(outlets), sum(!is.na(st$outlet))),
      sprintf("listings: %d seeded from the pilot now, %d to request\n", length(seeded), length(uncached)),
      sprintf("served domains known at %d of the outlets, inferred from the prefix at %d, unknown at %d\n",
              sum(as.character(outlets) %in% names(served)),
              sum(!as.character(outlets) %in% names(served) & !grepl("^prefix ", batch_key(outlets, served))),
              sum(grepl("^prefix ", batch_key(outlets, served)))),
      "bulk requests by run (one each; a batch of unknown domain may be halved on a 422 and ask again; outlets not yet listed counted as listing every run):\n", sep = "")
  print(plan, row.names = FALSE)
  cat(sprintf("requests, an estimate erring both ways: %d listings + %d bulk = %d\n", length(uncached), sum(plan$batches),
              length(uncached) + sum(plan$batches)))
  quit(save = "no", status = 0)
}
lis <- lapply(outlets, function(s) listing(s, listing_dir, f_log, fetch))
names(lis) <- outlets
runs <- lapply(lis, runs_of)
gcms <- sort(setdiff(unique(unlist(lapply(runs, `[[`, "model"))), "PNWNAmet"))
models <- c("PNWNAmet", gcms)
li_of <- function(id) lis[[as.character(id)]]

# ---- series --------------------------------------------------------------------------------------
series <- list()   # series[[model]][[outlet]] = list(dates, v)
bulk_files <- character()
bulk_what <- character()       # each file's run, as the fetch log names it
outlet_domain <- character()   # PCIC's served domain, from the files read
time_noted <- character()      # files whose days label counts hours (nc_read()), by model and domain
for (m in models) {
  sc_m <- if (m == "PNWNAmet") "historical" else ct_scenario
  ids <- outlets[vapply(runs, function(l) m %in% l$model, TRUE)]
  stamp(m, ": ", length(ids), " outlets")
  b <- bulk(ids, m, sc_m, "water_temp", bulk_dir, f_log, fetch, served = served)
  if (length(b$missing)) stop(m, " has no water_temp at listed outlets ", paste(b$missing, collapse = ", "), call. = FALSE)
  bulk_files <- c(bulk_files, b$files)
  bulk_what <- c(bulk_what, rep(paste(m, sc_m, "water_temp"), length(b$files)))
  series[[m]] <- list()
  for (x in b$series) {
    check_days(x, li_of, m, sc_m, "water_temp")
    for (j in seq_along(x$ids)) series[[m]][[as.character(x$ids[j])]] <- list(dates = x$dates, v = x$v[, j])
    outlet_domain[as.character(x$ids)] <- x$domain
    if (!is.na(x$time_note)) time_noted <- c(time_noted, paste(m, x$domain))
  }
}
pcic_lock_release()
# every bulk file scored was answered 200, for its run, after the rule was registered, in this log
local({
  bad <- bulk_unlogged(bulk_files, bulk_what, read_fetch_log(f_log), rule_utc)
  if (length(bad)) stop("bulk files with no 200 for their run in ", f_log, " after the rule: ",
                        paste(basename(bad), collapse = ", "), call. = FALSE)
})

# ---- degree days and daily error -------------------------------------------------------------------
st_o <- st[!is.na(st$outlet), ]
tr <- truth[truth$station_number %in% st_o$station_number, ]
tr$outlet <- st_o$outlet[match(tr$station_number, st_o$station_number)]
tr$class <- st_o$class[match(tr$station_number, st_o$station_number)]
b_sc <- sc$scores[sc$scores$run == "benchmark", ]
tr$gsdd_obs <- b_sc$gsdd_obs[match(paste(tr$station_number, tr$year), paste(b_sc$station_number, b_sc$year))]
gsdd_of <- function(m, outlet, year) {
  s <- series[[m]][[as.character(outlet)]]
  if (is.null(s)) return(NA_real_)
  g <- gsdd_year(s$dates, s$v, year)
  if (length(g) == 1L) g else NA_real_
}
run_gsdd <- function(run) {
  r <- sc$scores[sc$scores$run == run, ]
  r$gsdd[match(paste(tr$station_number, tr$year), paste(r$station_number, r$year))]
}

# pool 1: PNWNAmet, paired years
p1 <- tr[tr$year <= ct_end, ]
p1$pcic <- mapply(gsdd_of, "PNWNAmet", p1$outlet, p1$year)
for (pool in ct_pools) p1[[pool]] <- run_gsdd(paste(pool, baseline))[tr$year <= ct_end]
ctx_methods <- setdiff(c("mean", names(sc$verdict$beats)), baseline)
ctx_runs <- c("benchmark", as.vector(outer(ct_pools, ctx_methods, paste)))
for (r in ctx_runs) p1[[r]] <- run_gsdd(r)[tr$year <= ct_end]
r1 <- ct_paired(p1[c("station_number", "year", "class", "gsdd_obs", "pcic", ct_pools)])
# daily, on the baseline's days: the observed days of 1 March - 30 November of each paired year
obs_by <- split(water[c("date", "t_mean_c")], water$station_number)
daily <- do.call(rbind, lapply(seq_len(nrow(p1)), function(k) {
  o <- obs_by[[p1$station_number[k]]]
  s <- series[["PNWNAmet"]][[as.character(p1$outlet[k])]]
  d0 <- as.Date(sprintf("%d-03-01", p1$year[k]))
  d1 <- as.Date(sprintf("%d-11-30", p1$year[k]))
  o <- o[o$date >= d0 & o$date <= d1 & !is.na(o$t_mean_c), ]
  v <- s$v[match(o$date, s$dates)]
  e <- v - o$t_mean_c
  bn <- b_sc$n[b_sc$station_number == p1$station_number[k] & b_sc$year == p1$year[k]]
  data.frame(station_number = p1$station_number[k], year = p1$year[k], class = p1$class[k], n = sum(!is.na(e)),
             n_baseline = bn, rmse = sqrt(mean(e^2, na.rm = TRUE)), bias = mean(e, na.rm = TRUE),
             rmse_baseline = sc$scores$rmse[sc$scores$run == paste("leakfree", baseline) &
                                              sc$scores$station_number == p1$station_number[k] &
                                              sc$scores$year == p1$year[k]])
}))
# every day PNWNAmet and a station share, as context
shared <- do.call(rbind, lapply(seq_len(nrow(st_o)), function(k) {
  o <- obs_by[[st_o$station_number[k]]]
  s <- series[["PNWNAmet"]][[as.character(st_o$outlet[k])]]
  if (is.null(o) || is.null(s)) return(NULL)
  v <- s$v[match(o$date, s$dates)]
  e <- (v - o$t_mean_c)[!is.na(v) & !is.na(o$t_mean_c)]
  if (!length(e)) return(NULL)
  data.frame(station_number = st_o$station_number[k], class = st_o$class[k], n = length(e), sse = sum(e^2), se = sum(e))
}))

# pool 2: CMIP6, unpaired
p2 <- do.call(rbind, lapply(gcms, function(m) {
  has <- vapply(as.character(tr$outlet), function(s) m %in% runs[[s]]$model, TRUE)
  x <- tr[has, c("station_number", "year", "class", "gsdd_obs", "outlet")]
  x$gcm <- m
  x$gsdd <- mapply(gsdd_of, m, x$outlet, x$year)
  x
}))
p2 <- p2[order(p2$station_number, p2$year, p2$gcm), ]
r2 <- ct_unpaired(p2[c("station_number", "year", "class", "gsdd_obs", "gcm", "gsdd")])
s2 <- r2$stations

# ---- report ----------------------------------------------------------------------------------------
f1 <- function(x) ifelse(is.na(x), "-", formatC(x, format = "f", digits = 1))
f2 <- function(x) ifelse(is.na(x), "-", formatC(x, format = "f", digits = 2))
f3 <- function(x) ifelse(is.na(x), "-", formatC(x, format = "f", digits = 3))
tab <- function(d) utils::capture.output(print(d, row.names = FALSE))
log <- read_fetch_log(f_log)
first_fetch <- fetch_guard(log, rule_utc)
log_line <- if (is.null(log)) "requests logged: none" else {
  sprintf("requests logged: %d (%s), %.1f MiB, %.1f minutes (<data root>/logs/240/channel_temp_fetch.tsv)", nrow(log),
          paste(sprintf("%s x %d", names(table(log$code)), as.vector(table(log$code))), collapse = ", "),
          sum(as.numeric(log$bytes)) / 2^20, sum(as.numeric(log$secs)) / 60)
}
md5_of <- function(f) md5_text(sort(unname(tools::md5sum(f))))
li_files <- file.path(listing_dir, paste0(outlets, ".json.gz"))
n_list <- vapply(models, function(m) sum(vapply(runs, function(l) m %in% l$model, TRUE)), 1L)
dom_of <- function(o) unname(outlet_domain[as.character(o)])

breakdown <- function(cls, sub) {
  out <- do.call(rbind, lapply(sort(unique(cls), method = "radix"), function(g) {
    i <- cls == g
    data.frame(class = g, stations = sum(i), inside = f3(mean(sub$inside[i])), median_bias = f1(stats::median(sub$bias[i])))
  }))
  tab(out)
}
s2s <- s2[s2$scored, ]
s2s <- cbind(s2s, st[match(s2s$station_number, st$station_number), c("lake", "lake_cover", "glacier", "outlet", "pcic_lake")])
nat2 <- s2s[s2s$class == "natural", ]
cut3 <- function(v) {
  as.character(cut(v, c(-Inf, 0.01, 0.05, Inf), labels = c("under 1 %", "1 to 5 %", "over 5 %"), right = FALSE))
}
# each GCM over the years ct_unpaired() kept at each natural station scored
kept <- do.call(rbind, lapply(split(p2, p2$station_number), function(s) {
  full <- tapply(!is.na(s$gsdd), s$year, all) & tapply(!is.na(s$gsdd_obs), s$year, all)
  s[s$year %in% as.integer(names(full)[full]), ]
}))
gcm_bias <- vapply(gcms, function(m) {
  x <- kept[kept$gcm == m & kept$station_number %in% nat2$station_number, ]
  stats::median(vapply(split(x, x$station_number), function(s) mean(s$gsdd) - mean(s$gsdd_obs), 1))
}, 1)
ctx_stat <- function(run, cls) {
  x <- p1[stats::complete.cases(p1[c("gsdd_obs", "pcic", ct_pools, ctx_runs)]) & p1$class %in% cls, ]
  if (!nrow(x)) return(NA_real_)
  ct_station_mean(x$station_number, abs(x[[run]] - x$gsdd_obs))
}
p1_tab <- data.frame(series = c("PNWNAmet", paste(ct_pools, baseline), ctx_runs))
for (cl in c("natural", "all")) {
  cls <- if (cl == "all") c("natural", "regulated", "unflagged") else cl
  p1_tab[[cl]] <- f1(vapply(c("pcic", ct_pools, ctx_runs), ctx_stat, 1, cls = cls))
}
dsum <- function(cls) {
  d <- daily[daily$class %in% cls & daily$n > 0, ]
  # both RMSEs pooled over days: each station-year's RMSE squared, weighted by its days
  sprintf("%d station-years, %d days: RMSE %s degC, bias %s degC (the baseline's leak-free %s over its %d days of the same station-years: RMSE %s degC); both pooled over days",
          nrow(d), sum(d$n), f2(sqrt(sum(d$rmse^2 * d$n) / sum(d$n))), f2(sum(d$bias * d$n) / sum(d$n)), baseline,
          sum(d$n_baseline), f2(sqrt(sum(d$rmse_baseline^2 * d$n_baseline) / sum(d$n_baseline))))
}
shr <- function(cls) {
  d <- shared[shared$class %in% cls, ]
  sprintf("%d stations, %d days: RMSE %s degC, bias %s degC", nrow(d), sum(d$n), f2(sqrt(sum(d$sse) / sum(d$n))),
          f2(sum(d$se) / sum(d$n)))
}

out <- c(
  "# PCIC's channel-scale water temperature at the stations (#240, #219)",
  "",
  "## Provenance",
  sprintf("rule: %s registered at %s (%s)", f_rule, substr(rule_commit, 1, 8), utc_txt(rule_utc)),
  sprintf("first fetch: %s", if (is.null(first_fetch)) "none" else utc_txt(first_fetch)),
  sprintf("code commit: %s", code_commit),
  sprintf("baseline: %s; frame %s; code %s; baseline candidate %s", f_baseline, fr$key, code, baseline),
  want_inputs,
  gsdd_line,
  routed_report_line(fwapg_commit),
  paste("table:", routed_fp),
  sprintf("crosswalk read: %d outlets, md5 %s; segment weights read: %d segments, md5 %s", nrow(xw), xw_md5, nrow(w), w_md5),
  sprintf("FWA areas at the downstream outlets (<data root>/channel_temp/outlet_area.rds): md5 %s",
          md5_text(utils::capture.output(write.csv(area[area$subid %in% no_out$down, ], row.names = FALSE)))),
  sprintf("listings: %d outlets (<data root>/channel_scale/listing), md5 of md5s %s", length(outlets), md5_of(li_files)),
  sprintf("bulk files: %d (<data root>/channel_scale/bulk), md5 of md5s %s", length(bulk_files), md5_of(bulk_files)),
  sprintf("bulk files whose time axis is labelled days and counted in hours, read as hours and held to the listings: %d%s",
          length(time_noted), if (length(time_noted)) paste0(" (", paste(sprintf("%s x %d", names(table(time_noted)),
                                                                         as.vector(table(time_noted))), collapse = ", "), ")") else ""),
  sprintf("outlets whose listing ends PNWNAmet's water_temp after 2100 (the same mislabel; held by start and count): %d",
          sum(vapply(runs, function(l) any(l$model == "PNWNAmet" & as.Date(l$end_time) > as.Date("2100-12-31")), TRUE))),
  log_line,
  sprintf("PCIC access: %s", "read politely (#240 decision 1a): WET_CHANNEL_FETCH=1, one request at a time at least 10 s apart, waits on 429 and 503, user agent naming wet and its repository, the lock"),
  "",
  "## Counts",
  sprintf("stations in the frame: %d (natural %d, regulated %d, unflagged %d)", nrow(st), sum(st$class == "natural"),
          sum(st$class == "regulated"), sum(st$class == "unflagged")),
  sprintf("with an outlet placed on their own segment: %d (natural %d, regulated %d, unflagged %d), at %d outlets; PCIC lake outlets %d",
          nrow(st_o), sum(st_o$class == "natural"), sum(st_o$class == "regulated"), sum(st_o$class == "unflagged"),
          length(outlets), sum(st_o$pcic_lake %in% TRUE)),
  sprintf("outlets by PCIC's served domain: %s", local({
    d <- dom_of(outlets)
    u <- sort(unique(d), method = "radix")
    paste(sprintf("%s %d", u, vapply(u, function(k) sum(d == k), 1L)), collapse = ", ")
  })),
  sprintf("without one: %d; each with its reason and the nearest placed outlet downstream (FWA area at its point over the station's area, deciding nothing):",
          nrow(no_out)),
  sprintf("  %-8s %-9s %-46s down %9s  ratio %s", no_out$station_number, no_out$class, no_out$reason,
          ifelse(is.na(no_out$down), "-", no_out$down), f2(no_out$ratio)),
  "outlets listing each run's water_temp (PNWNAmet historical; GCMs historical, ssp245):",
  sprintf("  %-14s %d", models, n_list),
  sprintf("truth station-years at stations with an outlet: %d; up to %d (pool 1): %d at %d stations (natural %d)",
          nrow(tr), ct_end, nrow(p1), length(unique(p1$station_number)),
          length(unique(p1$station_number[p1$class == "natural"]))),
  "",
  "## The rule's outcome",
  ct_verdict_text(r1, r2),
  "",
  "## Pool 1: PNWNAmet against the baseline, paired station-years up to 2012",
  sprintf("station-years read: %d at %d stations; left out (no GSDD in some series): %d", r1$n_station_years,
          r1$n_stations, r1$left_out),
  "GSDD mean absolute error by station (degC-days), over the station-years every series below has a GSDD:",
  tab(p1_tab),
  "per station-year (degC-days; daily RMSE in degC on the baseline's days):",
  tab(data.frame(station = p1$station_number, year = p1$year, class = p1$class, obs = f1(p1$gsdd_obs),
                 PNWNAmet = f1(p1$pcic), blocked = f1(p1$blocked), leakfree = f1(p1$leakfree),
                 days = daily$n, days_baseline = daily$n_baseline, rmse = f2(daily$rmse),
                 rmse_baseline = f2(daily$rmse_baseline))),
  sprintf("daily, natural: %s", dsum("natural")),
  sprintf("daily, all classes: %s", dsum(c("natural", "regulated", "unflagged"))),
  sprintf("every day PNWNAmet and a station share (context), natural: %s", shr("natural")),
  sprintf("every day PNWNAmet and a station share (context), all classes: %s", shr(c("natural", "regulated", "unflagged"))),
  "",
  sprintf("## Pool 2: CMIP6 (%s) degree days, unpaired", ct_scenario),
  sprintf("stations: %d with an outlet; scored %d (natural %d, regulated %d, unflagged %d); not scored %d (under %d truth years or %d GCMs)",
          nrow(s2), sum(s2$scored), sum(s2s$class == "natural"), sum(s2s$class == "regulated"),
          sum(s2s$class == "unflagged"), sum(!s2$scored), ct_min_years, ct_min_gcms),
  sprintf("truth years left out by the NA clause: %d", sum(s2$years_left_out)),
  sprintf("GCMs: %s; stations with 9: %d, with 8: %d", paste(gcms, collapse = ", "), sum(s2s$n_gcms == 9L),
          sum(s2s$n_gcms == 8L)),
  "inside the GCMs' range and median bias (degC-days), by class:",
  breakdown(s2s$class, s2s),
  "each GCM's median over natural stations of its mean minus the observed mean (degC-days), deciding nothing:",
  sprintf("  %-14s %s", gcms, f1(gcm_bias)),
  "",
  "## Breakdowns of pool 2's natural stations, deciding nothing",
  "WSC sub-drainage:", breakdown(substr(nat2$station_number, 1, 3), nat2),
  "lake outlet (the baseline's: a lake of 100 ha or more within 3 km upstream, draining most of the basin):",
  breakdown(ifelse(nat2$lake %in% TRUE, "lake outlet", "not a lake outlet"), nat2),
  "lake and reservoir cover of the upstream area:", breakdown(cut3(nat2$lake_cover), nat2),
  "glacier cover of the upstream area:", breakdown(ifelse(nat2$glacier > 0, "some", "none"), nat2),
  "PCIC lake outlet (pcic.fwa_crosswalk.islake):",
  breakdown(ifelse(nat2$pcic_lake %in% TRUE, "PCIC lake outlet", "not a PCIC lake outlet"), nat2),
  "PCIC's served domain:", breakdown(dom_of(nat2$outlet), nat2),
  "",
  "## Pool 2 per station",
  tab(data.frame(station = s2$station_number, class = s2$class, years = s2$n_years, left_out = s2$years_left_out,
                 gcms = s2$n_gcms, obs = f1(s2$obs), gcm_min = f1(s2$gcm_min), gcm_max = f1(s2$gcm_max),
                 bias = f1(s2$bias), inside = ifelse(is.na(s2$inside), "-", ifelse(s2$inside, "yes", "no"))))
)
dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)
writeLines(out, f_report)
stamp("wrote ", f_report)
