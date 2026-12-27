# Held-out skill of wet_temp_fill() at the water-temperature stations (#40).
#
#   Rscript scripts/temp_fill_validate.R
#
# Truth: station-years whose 1 March - 30 November is observed with no gap
# longer than 2 days. Each one is hidden in turn, in four shapes, with every
# other station left in; the station is refitted without the hidden days and
# filled. Peers are the station's WSC sub-drainage (first 3 characters).
#
#   season    1 Mar - 30 Nov
#   shoulders 1 Mar - 15 May and 1 Oct - 30 Nov (a seasonal logger's missing ends)
#   gap30     1 - 30 Jul
#   gap7      10 - 16 Jul
#
# Methods, each adding one ingredient:
#   open      air2stream open-loop (S alone)
#   forward   S plus the departure carried forward from the last observed day, b = 0
#   smooth    S plus the smoothed departure (both ends of the gap), b = 0
#   full      smooth plus the peer anomaly: wet_temp_fill() as it ships
#   linear    straight line across the gap (gap7, gap30 only)
# and the fill with and without the screen for days beside a gap (#222): one
# of them is `full`, the one wet_temp_fill() ships by default; the other is
# `screened` or `noscreen`. open, forward, smooth and linear are unscreened.
#
# The screen's rule is scripts/temp_edge_rule.R, held here to the commit that
# registered it, before any screened fill was scored. Its arm is scored as
# wet_temp_fill() would fill the held-out data: the held-out station's flags
# come from its record without the hidden days, and any peer in its pool whose
# flags change with them is fitted again under its new flags. A day the screen
# drops at the station's own edges (beside the hidden days, a real reading)
# takes the fill's value in the GSDD, and its error against the reading is
# reported as the screen's cost on clean gaps.
#
# Scores: daily RMSE on the observed hidden days (never the interpolated ones),
# 95 % interval coverage of the fill with and without the screen, and GSDD
# error, against the truth GSDD (gaps of 1-2 days interpolated). The decision
# rule for the fill was pre-registered in #40's planning/active/findings.md
# before this script was first run; the screen's is scripts/temp_edge_rule.R.
#
# Inputs (cached under data/temp_fill/, read on fill_read_date when absent):
#   water_2002_2025_<date>.rds     wet_temp_daily() for every station in the archive
#   air_2002_2025_<date>_cd<v>.rds cd::cd_extract_daily() tmean at tidyhydat coordinates
# Output: data/checks/temp_fill_validate.txt, data/temp_fill/validate_scores_<date>.rds

# the code that is scored is the commit's: no uncommitted or untracked change under R/ or scripts/,
# checked before anything is loaded, after the workers load, and before each write
# git's own failure reads as a change, never as a clean tree; ignored files count, as load_all() reads them
git_out <- function(...) {
  x <- suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE))
  if (!is.null(attr(x, "status"))) stop("git ", paste(c(...), collapse = " "), " failed", call. = FALSE)
  x
}
code_same <- function() {
  identical(git_out("rev-parse", "HEAD"), code_commit) &&
    !length(git_out("status", "--porcelain", "--untracked-files=normal", "--ignored=matching", "--", "R", "scripts"))
}
code_commit <- git_out("rev-parse", "HEAD")
if (!code_same()) stop("commit R/ and scripts/ first: the report names the commit it scored", call. = FALSE)
pkgload::load_all(".", quiet = TRUE)
options(width = 160)
stopifnot(utils::packageVersion("cd") >= "0.6.13", requireNamespace("gsdd", quietly = TRUE))
# ---- the screen's rule as registered -----------------------------------------
rule_file <- "scripts/temp_edge_rule.R"
# registered at e9ed8b02; Amendment 1 (a station the drop would leave short keeps its days) at:
rule_commit <- "147e69e157821f48501ec53cdf35abec7d7fbef5"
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
te <- new.env()
sys.source(rule_file, envir = te)
stopifnot(identical(wet_fill_gap, te$te_gap), identical(wet_screen_k, te$te_k),
          identical(wet_screen_j, te$te_j), identical(te$te_no_peer, "keep"))
dir <- "data/temp_fill"
fs::dir_create(dir)
# The archive is read once, on fill_read_date (UTC), and kept by that date, so a
# later run reads the same days. Three steps: fill_files() names the two caches,
# fill_read() writes whichever is absent, and refuses to on any day but the
# read date, so a later read never lands under that date's name (the air file
# also names the installed cd, so a newer cd needs a new read date), and
# fill_load() reads them; fill_inputs() is the three in turn.
# scripts/temp_edge_screen.R takes fill_inputs() from here by parse(), and the
# whole-station baseline's scripts and scripts/temp_fill_parity.R take
# fill_files() and fill_load() alone, so they never read the archive or the cube.
fill_read_date <- "20261203"
fill_files <- function(dir, read_date = fill_read_date) {
  c(water = file.path(dir, sprintf("water_2002_2025_%s.rds", read_date)),
    air = file.path(dir, sprintf("air_2002_2025_%s_cd%s.rds", read_date, utils::packageVersion("cd"))))
}
fill_read <- function(files, read_date = fill_read_date) {
  absent <- files[!file.exists(files)]
  today <- format(Sys.time(), "%Y%m%d", tz = "UTC")
  if (length(absent) && !identical(today, read_date)) {
    stop(paste(absent, collapse = ", "), " absent, and today (UTC) is ", today, ", not the read date ", read_date,
         ": set fill_read_date to read the archive and the cube again", call. = FALSE)
  }
  if (!file.exists(files[["water"]])) {
    con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
    DBI::dbExecute(con, "INSTALL httpfs; LOAD httpfs;")
    DBI::dbExecute(con, "CREATE SECRET wet_anon (TYPE s3, PROVIDER config, REGION 'us-west-2')")
    st <- DBI::dbGetQuery(con, paste0("SELECT DISTINCT STATION_NUMBER s FROM read_parquet(",
                                      "'s3://water-temp-bc/data/canonical/Parameter=5/*.parquet')"))$s
    DBI::dbDisconnect(con, shutdown = TRUE)
    saveRDS(suppressWarnings(wet_temp_daily(sort(st), from = "2002-01-01", to = "2025-12-31")), files[["water"]])
  }
  if (!file.exists(files[["air"]])) {
    water <- readRDS(files[["water"]])
    a <- tidyhydat::allstations
    p <- a[a$STATION_NUMBER %in% unique(water$station_number), c("STATION_NUMBER", "LONGITUDE", "LATITUDE")]
    names(p) <- c("id", "lon", "lat")
    saveRDS(cd::cd_extract_daily(as.data.frame(p), "2002-01-01", "2025-12-31", variables = "tmean"), files[["air"]])
  }
  invisible(files)
}
# cd's daily cube covers -140.05 to -113.95 E, 47.95 to 60.05 N (read from its
# 2025 tmean file on 2026-12-03, cd 0.6.13); for a point outside it
# cd_extract_daily() warns and returns NA. A station whose air is all NA is
# dropped, each one named.
fill_load <- function(files) {
  absent <- files[!file.exists(files)]
  if (length(absent)) {
    stop("absent: ", paste(absent, collapse = ", "), ": scripts/temp_fill_validate.R writes them only on the read",
         " date and under the cd version installed then", call. = FALSE)
  }
  water <- readRDS(files[["water"]])
  air <- readRDS(files[["air"]])
  none <- names(which(tapply(is.na(air$value), air$id, all)))
  if (length(none)) message("no air from the cube, dropped: ", paste(sort(none), collapse = ", "))
  air <- air[!air$id %in% none, ]
  list(water = water[water$station_number %in% air$id, ], air = air, files = unname(files))
}
fill_inputs <- function(dir, read_date = fill_read_date) {
  files <- fill_files(dir, read_date)
  fill_read(files, read_date)
  fill_load(files)
}
inputs <- fill_inputs(dir)
water <- inputs$water
air <- inputs$air
pool <- stats::setNames(substr(unique(water$station_number), 1, 3), unique(water$station_number))

# Truth station-years
truth_years <- function(w) {
  do.call(rbind, lapply(split(w, w$station_number), function(x) {
    do.call(rbind, lapply(unique(format(x$date, "%Y")), function(y) {
      d <- seq(as.Date(paste0(y, "-03-01")), as.Date(paste0(y, "-11-30")), by = "day")
      h <- d %in% x$date
      if (!h[1] || !h[length(h)]) return(NULL)
      rl <- rle(h)
      if (any(!rl$values & rl$lengths > 2)) return(NULL)
      data.frame(station_number = x$station_number[1], year = as.integer(y))
    }))
  }))
}
ty <- truth_years(water)
shapes <- list(season = list(c("03-01", "11-30")),
               shoulders = list(c("03-01", "05-15"), c("10-01", "11-30")),
               gap30 = list(c("07-01", "07-30")), gap7 = list(c("07-10", "07-16")))
hidden_days <- function(year, shape) {
  do.call(c, lapply(shapes[[shape]], function(r) {
    seq(as.Date(paste0(year, "-", r[1])), as.Date(paste0(year, "-", r[2])), by = "day")
  }))
}
# GSDD of one year's 1 Mar - 30 Nov, by wet_temp_gsdd() itself, with 1-2 day
# gaps interpolated
gsdd_year <- function(date, value, year) {
  d <- seq(as.Date(paste0(year, "-03-01")), as.Date(paste0(year, "-11-30")), by = "day")
  v <- value[match(d, date)]
  if (anyNA(v)) v <- stats::approx(as.numeric(d)[!is.na(v)], v[!is.na(v)], as.numeric(d))$y
  g <- wet_temp_gsdd(data.frame(station_number = "x", date = d, t_mean_c = v))
  g$value[g$year == year]
}

# Every station prepared once from its whole record; a held-out station is
# prepared again without its hidden days. Peers' errors depend only on their
# own data, up to the screen, so this is what wet_temp_fill() computes for the
# held station without it.
r2 <- 0.1^2
air_by <- split(air, air$id)
t_prep <- Sys.time()
full_prep <- wet_fill_prepare(water, air, pool, NULL, NULL, 365, r2)
message("prepared ", length(full_prep$fit_st), " stations in ",
        format(round(Sys.time() - t_prep, 1)))
# The screen on every station's whole record, as wet_temp_fill() runs it, and
# the preparation with each flagged station fitted again without its days.
# refit() keeps each station's preparation by the days it drops, per process.
flag_set <- function(fl, p) sort(fl$date[fl$station_number == p])
prep_without <- local({
  cache <- new.env()
  function(p, drop) {
    key <- paste(p, paste(as.integer(drop), collapse = ","))
    one <- cache[[key]]
    if (is.null(one)) {
      x <- water[water$station_number == p & !water$date %in% drop, ]
      one <- wet_fill_prepare(x, air_by[[p]], pool[p], NULL, NULL, 365, r2)
      assign(key, one, envir = cache)
    }
    one
  }
})
# as wet_fill_screen(): a station the drop would leave short keeps its days, unscreened
exempt <- function(p, drop) !p %in% prep_without(p, drop)$fit_st
refit <- function(prep, p, drop) {
  if (exempt(p, drop)) return(wet_fill_swap(prep, full_prep, p))
  wet_fill_swap(prep, prep_without(p, drop), p)
}
full_flags <- wet_fill_flags(full_prep)
# the package's flags on the real archive are the registered rule's reference flagger's
ref_dep <- lapply(full_prep$fit_st, function(p) data.frame(date = full_prep$series[[p]]$date, dep = full_prep$dep[[p]]))
names(ref_dep) <- full_prep$fit_st
ref_flags <- te$te_flag_reference(ref_dep, pool)
ours <- full_flags[c("station_number", "date", "side")]
rownames(ours) <- NULL
if (!identical(ours, ref_flags)) stop("the package's screen and the rule's reference flagger disagree on the archive")
message("the package's flags equal the rule's reference flagger's: ", nrow(ref_flags), " days")
screen_prep <- full_prep
for (p in unique(full_flags$station_number)) screen_prep <- refit(screen_prep, p, flag_set(full_flags, p))
# the days the screen drops: the flags, less any station the exemption keeps
exempt_full <- Filter(function(p) exempt(p, flag_set(full_flags, p)), unique(full_flags$station_number))
applied <- full_flags[!full_flags$station_number %in% exempt_full, ]
# the margin wet_fill_screen() tests: observed days left after the drop, above min_days
margin <- if (nrow(applied)) {
  min(vapply(unique(applied$station_number), function(p) {
    prep_without(p, flag_set(applied, p))$n_obs[[p]] - 365
  }, numeric(1)))
} else {
  NA_real_
}
message("screened ", nrow(applied), " days at ", length(unique(applied$station_number)), " stations")

score_one <- function(i, shape) {
  s <- ty$station_number[i]
  y <- ty$year[i]
  hid <- hidden_days(y, shape)
  x <- water[water$station_number == s, ]
  tr <- x[x$date %in% hid, c("date", "t_mean_c")]
  keep <- x[!x$date %in% hid, ]
  # fill exactly the station's whole record range, as the default would
  p1 <- wet_fill_prepare(keep, air_by[[s]], pool[s], min(x$date), max(x$date), 365, r2)
  if (!s %in% p1$fit_st) return(NULL)
  prep <- wet_fill_swap(full_prep, p1, s)
  full <- wet_fill_station(prep, s, r2)
  b0 <- wet_fill_station(prep, s, r2, peers = FALSE)
  k <- match(tr$date, full$date)
  # The screened arm: flags on the pool with the held-out station swapped in;
  # a peer whose flags differ from its whole-record flags is fitted again.
  grp <- names(pool)[pool == pool[[s]]]
  sub <- prep
  sub$fit_st <- intersect(prep$fit_st, grp)
  fl <- wet_fill_flags(sub)
  sp <- screen_prep
  n_exempt <- 0L
  for (p in setdiff(intersect(full_prep$fit_st, grp), s)) {
    if (!identical(flag_set(fl, p), flag_set(full_flags, p))) {
      sp <- refit(sp, p, flag_set(fl, p))
      n_exempt <- n_exempt + (length(flag_set(fl, p)) > 0 && exempt(p, flag_set(fl, p)))
    }
  }
  drop_s <- flag_set(fl, s)
  keep_s <- keep[!keep$date %in% drop_s, ]
  p1s <- wet_fill_prepare(keep_s, air_by[[s]], pool[s], min(x$date), max(x$date), 365, r2)
  # as wet_fill_screen(): a station the drop would leave short keeps its days
  if (!s %in% p1s$fit_st) {
    n_exempt <- n_exempt + 1L
    drop_s <- drop_s[0]
    keep_s <- keep
    p1s <- p1
  }
  scr <- wet_fill_station(wet_fill_swap(sp, p1s, s), s, r2)
  # smooth, full and screen are what wet_temp_fill() returns without and with
  # the screen; open and forward are the baselines, floored the same way
  vf <- wet_fill_values(full, 0.95)
  vs <- wet_fill_values(scr, 0.95)
  est <- list(open = pmax(full$s_open[k], 0), forward = pmax(b0$s_open[k] + b0$fmean[k], 0),
              smooth = wet_fill_values(b0, 0.95)$t_mean_c[k], full = vf$t_mean_c[k],
              screen = vs$t_mean_c[k])
  if (shape %in% c("gap30", "gap7")) {
    est$linear <- stats::approx(as.numeric(keep$date), keep$t_mean_c, as.numeric(tr$date))$y
  }
  # the screen's own drops beside the hidden days: real readings, filled
  ks <- match(drop_s, scr$date)
  beside <- drop_s %in% c(hid - 1, hid + 1)
  # GSDD: truth from the observed year; each method from observed + its fill,
  # the screened arm with its dropped days filled too
  g_true <- gsdd_year(x$date, x$t_mean_c, y)
  rows <- lapply(names(est), function(m) {
    if (m == "screen") {
      v <- c(keep_s$t_mean_c, est[[m]], vs$t_mean_c[ks])
      d <- c(keep_s$date, tr$date, drop_s)
      iv <- vs
    } else {
      v <- c(keep$t_mean_c, est[[m]])
      d <- c(keep$date, tr$date)
      iv <- vf
    }
    data.frame(station_number = s, year = y, pool = pool[[s]], shape = shape, method = m,
               n = nrow(tr), rmse = sqrt(mean((est[[m]] - tr$t_mean_c)^2)),
               bias = mean(est[[m]] - tr$t_mean_c),
               cover = if (m %in% c("full", "screen")) {
                 mean(tr$t_mean_c >= iv$t_lo_c[k] & tr$t_mean_c <= iv$t_hi_c[k])
               } else {
                 NA_real_
               },
               gsdd_true = g_true, gsdd = gsdd_year(d, v, y), b = full$par[["b"]],
               month_bias = I(list(tapply(est[[m]] - tr$t_mean_c, format(tr$date, "%m"), mean))),
               n_drop = if (m == "screen") length(drop_s) else NA_integer_,
               n_drop_beside = if (m == "screen") sum(beside) else NA_integer_,
               n_exempt = if (m == "screen") n_exempt else NA_integer_,
               drop_err = I(list(if (m == "screen") {
                 vs$t_mean_c[ks][beside] - keep$t_mean_c[match(drop_s[beside], keep$date)]
               } else {
                 numeric()
               })))
  })
  do.call(rbind, rows)
}

jobs <- expand.grid(i = seq_len(nrow(ty)), shape = names(shapes), stringsAsFactors = FALSE)
cl <- parallel::makeCluster(max(1, parallel::detectCores() - 2))
root <- normalizePath(".")
parallel::clusterExport(cl, "root")
invisible(parallel::clusterEvalQ(cl, pkgload::load_all(root, quiet = TRUE)))
# the workers loaded the commit the run started from
if (!code_same()) stop("R/ or scripts/ moved while the run started: run it again", call. = FALSE)
parallel::clusterExport(cl, c("water", "air_by", "pool", "ty", "shapes", "hidden_days", "gsdd_year",
                              "r2", "full_prep", "screen_prep", "full_flags", "flag_set", "refit",
                              "prep_without", "exempt",
                              "score_one", "jobs"))
t0 <- Sys.time()
res <- parallel::parLapply(cl, seq_len(nrow(jobs)), function(j) {
  tryCatch(score_one(jobs$i[j], jobs$shape[j]), error = function(e) {
    data.frame(station_number = ty$station_number[jobs$i[j]], year = ty$year[jobs$i[j]],
               shape = jobs$shape[j], error = conditionMessage(e))
  })
})
parallel::stopCluster(cl)
elapsed <- Sys.time() - t0
errs <- Filter(function(r) !is.null(r) && "error" %in% names(r), res)
sc <- do.call(rbind, Filter(function(r) !is.null(r) && !"error" %in% names(r), res))
sc$gsdd_err <- sc$gsdd - sc$gsdd_true
# The screen's verdict, and which arm is `full`: the one wet_temp_fill() ships
arms <- sc[sc$method %in% c("screen", "full"), c("station_number", "year", "shape", "method", "rmse", "gsdd_err")]
arms$arm <- ifelse(arms$method == "screen", "screen", "noscreen")
verdict <- te$te_verdict(arms)
ship <- attr(verdict, "ship")
sc$method[sc$method == "full"] <- if (ship) "noscreen" else "full"
sc$method[sc$method == "screen"] <- if (ship) "full" else "screened"
other <- if (ship) "noscreen" else "screened"
if (!code_same()) stop("R/ or scripts/ moved during the run: nothing written, run it again", call. = FALSE)
saveRDS(sc, file.path(dir, sprintf("validate_scores_%s.rds", fill_read_date)))

# Report
lines <- c(sprintf("wet_temp_fill() held-out validation (#40, #222), %s", format(Sys.time(), "%Y-%m-%d")),
           sprintf("wet %s, gsdd %s, cd %s", utils::packageVersion("wet"),
                   utils::packageVersion("gsdd"), utils::packageVersion("cd")),
           sprintf("inputs: %s (md5 %s), %s (md5 %s)", basename(inputs$files[1]),
                   unname(tools::md5sum(inputs$files[1])), basename(inputs$files[2]),
                   unname(tools::md5sum(inputs$files[2]))),
           sprintf("water %s .. %s, %d stations; truth station-years %d at %d stations",
                   min(water$date), max(water$date), length(unique(water$station_number)), nrow(ty),
                   length(unique(ty$station_number))),
           sprintf("jobs %d, scored %d, errors %d, %.1f min", nrow(jobs),
                   nrow(unique(sc[c("station_number", "year", "shape")])), length(errs),
                   as.numeric(elapsed, units = "mins")),
           sprintf("screen rule: %s at %s (md5 %s); scored at %s, the package's flags equal the rule's",
                   rule_file, rule_commit, rule_md5, code_commit),
           sprintf("reference flagger's on the archive (%d days)", nrow(ref_flags)),
           sprintf("`full` is the fill as wet_temp_fill() ships it: %s; `%s` is the other arm",
                   if (ship) "with the screen" else "without the screen", other), "",
           "## Since the October run (2026-10-07: wet 0.2.5, cd 0.6.1, 999 station-years at 257 stations)",
           paste("- the archive is read again, by wet_temp_daily() with ordered means, so two reads are",
                 "identical (#224);"),
           paste("- cd's daily cube reaches 60.05 N, so a station there keeps its air (#247);"),
           paste("- the fill can screen the days beside a gap (#222), and is scored with and without it."), "")
fmt <- function(d) utils::capture.output(print(d, row.names = FALSE, digits = 3))
summ <- do.call(rbind, lapply(split(sc, list(sc$shape, sc$method), drop = TRUE), function(d) {
  data.frame(shape = d$shape[1], method = d$method[1], n = nrow(d), rmse_mean = mean(d$rmse),
             rmse_median = stats::median(d$rmse), bias = mean(d$bias),
             gsdd_mae = mean(abs(d$gsdd_err), na.rm = TRUE), gsdd_bias = mean(d$gsdd_err, na.rm = TRUE),
             gsdd_na = sum(is.na(d$gsdd_err)), cover = mean(d$cover))
}))
summ <- summ[order(match(summ$shape, names(shapes)),
                   match(summ$method, c("open", "forward", "smooth", "full", other, "linear"))), ]
lines <- c(lines, "## By shape and method (daily RMSE and bias in degC, GSDD in degC-days)", fmt(summ), "")

# The screen's verdict (scripts/temp_edge_rule.R): paired by station-year
fmt_v <- verdict
fmt_v[sapply(fmt_v, is.numeric)] <- lapply(fmt_v[sapply(fmt_v, is.numeric)], round, 3)
lines <- c(lines, "## With and without the screen (te_verdict(): mean daily RMSE degC, GSDD MAE degC-days)",
           fmt(fmt_v),
           sprintf(paste("Screen (each shape: RMSE no more than %s degC worse, GSDD MAE no more than %s",
                         "degC-days worse): %s"), te$te_rmse_margin, te$te_gsdd_margin,
                   if (ship) "SHIPS, screen = TRUE by default" else "DOES NOT SHIP, screen = FALSE by default"),
           "")
# the screen's drops: on real gaps, and its cost on the holdouts' clean edges
by_st <- if (nrow(applied)) {
  b <- as.data.frame(table(station_number = applied$station_number), stringsAsFactors = FALSE)
  names(b)[2] <- "days"
  b$before <- as.integer(tapply(applied$side == "before", applied$station_number, sum)[b$station_number])
  b$after <- b$days - b$before
  b[order(b$station_number), ]
} else {
  data.frame()
}
lines <- c(lines, sprintf(paste("## Days the screen drops from the stations' whole records: %d at %d of %d",
                                "fitted stations"), nrow(applied), nrow(by_st), length(full_prep$fit_st)),
           sprintf(paste("Amendment 1 keeps the days of a station the drop would leave short: at %d whole records",
                         "(smallest margin above 365 days left after the drop among the stations screened: %s); at %d of the %d",
                         "screened-arm holdouts, for the held-out station or a peer whose flags changed"),
                   length(exempt_full), margin, sum(sc$n_exempt > 0, na.rm = TRUE), sum(!is.na(sc$n_exempt))),
           fmt(by_st), "")
sm <- sc[sc$method == (if (ship) "full" else "screened"), ]
cost <- do.call(rbind, lapply(names(shapes), function(sh) {
  d <- sm[sm$shape == sh, ]
  e <- unlist(d$drop_err)
  data.frame(shape = sh, station_years = nrow(d), with_drop_beside = sum(d$n_drop_beside > 0),
             days_beside = sum(d$n_drop_beside), mae_beside = if (length(e)) mean(abs(e)) else NA_real_)
}))
lines <- c(lines, paste("## The screen at the holdouts' own edges (real readings beside the hidden days,",
                        "dropped and filled; error of the fill against the reading, degC)"),
           fmt(cost), "")

# Pre-registered rule (findings.md): paired by station-year on `season`
pr <- function(shape) {
  f <- sc[sc$shape == shape & sc$method == "full", ]
  o <- sc[sc$shape == shape & sc$method == "open", ]
  k <- match(paste(f$station_number, f$year), paste(o$station_number, o$year))
  d <- f$rmse - o$rmse[k]
  # GSDD over the station-years where both have one
  both <- !is.na(f$gsdd_err) & !is.na(o$gsdd_err[k])
  g <- abs(f$gsdd_err[both]) - abs(o$gsdd_err[k][both])
  c(n = length(d), median_diff = stats::median(d), share_full_better = mean(d < 0), n_gsdd = sum(both),
    gsdd_mae_full = mean(abs(f$gsdd_err[both])), gsdd_mae_open = mean(abs(o$gsdd_err[k][both])),
    gsdd_share_full_better = mean(g < 0))
}
rule <- t(sapply(names(shapes), pr))
lines <- c(lines, "## Paired full vs open, by station-year",
           fmt(data.frame(shape = rownames(rule), round(as.data.frame(rule), 3))), "")
season <- rule["season", ]
pass <- season[["median_diff"]] < 0 && season[["share_full_better"]] >= 0.6 &&
  season[["gsdd_mae_full"]] < season[["gsdd_mae_open"]]
lines <- c(lines, sprintf(paste("Rule (season: median paired RMSE difference < 0,",
                                "full better in >= 60 %%, GSDD MAE lower): %s"),
                          if (pass) "PASS" else "FAIL"), "")

# Peers: by whether another fitted station of the same sub-sub-drainage (first
# 4 characters) has at least 30 observed days in that year's 1 Mar - 30 Nov
m <- as.integer(format(water$date, "%m"))
seen <- water[water$station_number %in% full_prep$fit_st & m >= 3 & m <= 11, ]
seen <- stats::aggregate(list(n = seen$date), list(station_number = seen$station_number,
                                                   year = as.integer(format(seen$date, "%Y"))), length)
seen <- seen[seen$n >= 30, ]
sc$sub_peer <- vapply(seq_len(nrow(sc)), function(i) {
  o <- seen$station_number[seen$year == sc$year[i]]
  any(o != sc$station_number[i] & substr(o, 1, 4) == substr(sc$station_number[i], 1, 4))
}, logical(1))
of <- sc[sc$method %in% c("open", "full"), ]
of$drop_err <- NULL
by_peer <- do.call(rbind, lapply(split(of, list(of$shape, of$method, of$sub_peer), drop = TRUE), function(d) {
  data.frame(shape = d$shape[1], method = d$method[1], sub_sub_peer = d$sub_peer[1], n = nrow(d),
             rmse_mean = mean(d$rmse))
}))
lines <- c(lines, "## By whether a peer shares the sub-sub-drainage (a proxy for one on the same stem)",
           fmt(by_peer[order(by_peer$shape, by_peer$sub_sub_peer, by_peer$method), ]), "")

# Monthly bias of `full` and `open` on the season holdout (seasonal hysteresis)
mb <- function(m) {
  d <- sc[sc$shape == "season" & sc$method == m, ]
  mm <- do.call(rbind, lapply(d$month_bias, function(v) v[sprintf("%02d", 3:11)]))
  round(colMeans(mm, na.rm = TRUE), 2)
}
lines <- c(lines, "## Mean bias by month, season holdout (degC)",
           fmt(rbind(open = mb("open"), full = mb("full"))), "")

# By pool
se <- sc[sc$shape == "season" & sc$method %in% c("open", "full"), ]
bp <- do.call(rbind, lapply(split(se, list(se$pool, se$method), drop = TRUE), function(d) {
  data.frame(pool = d$pool[1], method = d$method[1], n = nrow(d), rmse_mean = mean(d$rmse),
             gsdd_mae = mean(abs(d$gsdd_err), na.rm = TRUE), b_median = stats::median(d$b))
}))
lines <- c(lines, "## Season holdout by WSC sub-drainage", fmt(bp[order(bp$pool, bp$method), ]), "")
if (length(errs)) {
  lines <- c(lines, "## Errors", vapply(errs, function(e) paste(e$station_number, e$year, e$shape, e$error),
                                        character(1)))
}
if (!code_same()) stop("R/ or scripts/ moved during the run: nothing written, run it again", call. = FALSE)
fs::dir_create("data/checks")
writeLines(lines, "data/checks/temp_fill_validate.txt")
cat(lines, sep = "\n")
