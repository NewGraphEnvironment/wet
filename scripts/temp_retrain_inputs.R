# The stations two stream temperature models train on and are tested at (#428): every station we hold
# and those of the Pacific Salmon Foundation (PSF) Stream Temperature Database.
#
#   WET_DATA_ROOT=<main checkout's data/> WET_PSF_DIR=<PSF's files> Rscript scripts/temp_retrain_inputs.R
#
# Needs fwapg with the main-flow tree (WET_PG*), cd's daily cube, and the files the rule names by md5
# (trn_inputs in scripts/temp_retrain_rule.R). One table of sites, each with its reach, traits,
# drainage group, days and own air2stream fits (on its own days, and with the days PSF adds), kept as
# <WET_DATA_ROOT>/temp_retrain/inputs_<key>.rds, the key over the rule's inputs and the code. Nothing is
# predicted here. Writes data/checks/temp_retrain_inputs.txt, byte-identical on a rerun; it holds
# counts only, and names no PSF station.

lib <- "scripts/temp_retrain_lib.R"
lib_md5 <- tools::md5sum(lib)
source(lib)
code_pre <- trn_code_begin(lib_md5)
trn_load()
source("scripts/station_sources_lib.R")       # stream_of()
source("scripts/station_regulation_rule.R")   # rg_snap_pick(), rg_snap_tolerance_m, rg_snap_candidates
source("scripts/station_regulation_lib.R")    # rg_sql_snap
code <- trn_code_same(code_pre)
options(width = 160)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
rule_md5 <- tk$held_md5(trn_rule_file, trn_rule_commit)
root <- trn_root()
psf_dir <- trn_psf_dir()
out_dir <- file.path(root, "temp_retrain")
in_window <- function(x) x[x$date >= trn_window[1] & x$date <= trn_window[2], ]

# ---- what is read, each held to the rule's md5 ------------------------------------------------
psf <- function(f) trn_held(file.path(psf_dir, f))
csv <- function(f) utils::read.csv(psf(f), na.strings = "", encoding = "UTF-8")
fr <- tb_frame_read(file.path(root, "temp_baseline"))
trn_held(file.path(root, "temp_baseline", sprintf("frame_%s.rds", fr$key)))
f_fill <- tk$fill_files(file.path(root, "temp_fill"))
water <- readRDS(trn_held(f_fill[["water"]]))
air <- as.data.frame(readRDS(trn_held(f_fill[["air"]])))
air <- air[air$variable == "tmean", ]
loggers <- readRDS(trn_held(file.path(root, "temp_baseline", "loggers", "inputs_30d764041e.rds")))
table <- as.data.frame(arrow::read_parquet(trn_held(file.path(out_dir, "station.parquet"))))
records <- csv("records.csv")
placement <- csv("placement.csv")
psf_sites <- csv("sites.csv")
psf_list <- csv("stations.csv")
psf_days <- as.data.frame(arrow::read_parquet(psf("daily.parquet")))
fill <- in_window(as.data.frame(arrow::read_parquet(psf("additions.parquet"))))
usable <- trn_psf_usable(records, placement, csv("choice.csv"))
stamp(nrow(table), " sites we hold; ", length(usable), " PSF stations its files call usable")

conn <- DBI::dbConnect(
  RPostgres::Postgres(), host = Sys.getenv("WET_PGHOST", "localhost"),
  port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
  dbname = Sys.getenv("WET_PGDATABASE", "fwapg"), user = Sys.getenv("WET_PGUSER", "postgres"),
  password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10
)

# ---- the gauges with no reach, placed on the stream of their name -----------------------------
blank <- table[table$kind == "gauge" & is.na(table$linear_feature_id) & !is.na(table$lon), ]
blank <- blank[blank$id %in% trn_long(water), ]
DBI::dbWriteTable(conn, "rg_st", data.frame(station_number = blank$id, lon = blank$lon, lat = blank$lat),
                  temporary = TRUE)
cand <- DBI::dbGetQuery(conn, sprintf(rg_sql_snap, rg_snap_tolerance_m, rg_snap_candidates))
named <- do.call(rbind, lapply(seq_len(nrow(blank)), function(i) {
  c_i <- cand[cand$station_number == blank$id[i], ]
  p <- rg_snap_pick(c_i, blank$name[i], NA_real_)
  data.frame(id = blank$id[i], name = blank$name[i], on_name = p$accepted, linear_feature_id = p$linear_feature_id,
             m = p$distance_m, km2 = p$upstream_area_km2,
             wsg = c_i$watershed_group_code[match(p$linear_feature_id, c_i$linear_feature_id)])
}))
# the reading of 2027-01-02 covers every gauge a name places, and no other
stopifnot(setequal(named$id[named$on_name], c(trn_named, names(trn_named_out))))
named$why <- ifelse(named$id %in% trn_named, NA,
                    ifelse(named$on_name, trn_named_out[named$id],
                           "on no stream of its name: a lake, a river arm or the sea"))

# ---- one table of sites -----------------------------------------------------------------------
j <- match(usable, placement$station_number)
k <- match(usable, psf_sites$station_number)
held <- data.frame(station_number = table$id, source = ifelse(table$kind == "logger", "logger", "gauge"),
                   lon = table$lon, lat = table$lat, linear_feature_id = as.numeric(table$linear_feature_id),
                   wsg = table$watershed_group_code, unplaced = table$not_placed, group = table$test_group)
i <- match(trn_named, held$station_number)
held$linear_feature_id[i] <- named$linear_feature_id[match(trn_named, named$id)]
held$wsg[i] <- named$wsg[match(trn_named, named$id)]
held$group[i] <- substr(trn_named, 1, 4)
out_named <- named[!is.na(named$why), ]
held$unplaced[match(out_named$id, held$station_number)] <- out_named$why
# the station table's own reasons for the rest, a gauge's area tests said in one line
rest <- is.na(held$linear_feature_id) & !held$station_number %in% out_named$id
area <- rest & grepl("^area ratio |^no gross drainage area$", held$unplaced)
held$unplaced[area] <- "a gauge with no drainage area to match, or over 10 % from the atlas's"
stopifnot(!anyNA(held$unplaced[rest]))
new <- data.frame(station_number = usable, source = "psf", lon = psf_sites$lon[k], lat = psf_sites$lat[k],
                  linear_feature_id = placement$linear_feature_id[j], wsg = placement$watershed_group_code[j],
                  unplaced = NA, group = tbl_fold(psf_sites$nearest_hydat[k]))
d <- rbind(held, new)
stopifnot(!anyDuplicated(d$station_number), !anyNA(d$lon[!is.na(d$linear_feature_id)]))
is209 <- d$station_number %in% fr$stations$station_number
stopifnot(sum(is209) == nrow(fr$stations))

has <- !is.na(d$linear_feature_id)
seg <- DBI::dbGetQuery(conn, tbl_segments_sql(d$linear_feature_id[has], tk$routed_own_line_sql))
DBI::dbDisconnect(conn)
if (anyDuplicated(seg$linear_feature_id)) stop("a reach has two watersheds", call. = FALSE)
cols <- c("stream_order", "edge_type", "watershed_feature_id", "wscode", "localcode")
d[cols] <- seg[match(d$linear_feature_id, seg$linear_feature_id), cols]
catchment <- wet_catalog(file.path(root, "publish", "catchment", "fwa", "v1", "manifest.json"))
if (!identical(wet_catalog_digest(catchment), trn_catchment_md5)) {
  stop("the catchment tree here is not the build its tracked report names", call. = FALSE)
}
# and the parts read are the manifest's
parts <- catchment[catchment$code %in% d$wsg[has], ]
if (!identical(unname(tools::md5sum(parts$href)), parts$md5)) {
  stop("a part of the catchment tree here is not its manifest's", call. = FALSE)
}
tr <- wet_segment_traits(unique(d$linear_feature_id[has]), sort(unique(d$wsg[has])), catchment)
d[c("trait_status", tb_traits)] <- tr[match(d$linear_feature_id, tr$linear_feature_id), c("trait_status", tb_traits)]
g <- match(d$station_number[is209], fr$stations$station_number)
d[is209, tb_traits] <- fr$stations[g, tb_traits]
stopifnot(identical(d$group[is209], fr$stations$fold[g]))

# ---- days and air ----------------------------------------------------------------------------
day_cols <- c("station_number", "date", "t_mean_c")
own <- in_window(rbind(water[day_cols], loggers$water[day_cols],
                       psf_days[psf_days$station_number %in% usable, day_cols]))
own <- own[own$station_number %in% d$station_number, ]
fill <- fill[fill$station_number %in% d$station_number, day_cols]
both <- trn_fill(own, fill)
stopifnot(!anyNA(both$t_mean_c))
# air is read for PSF's stations whose reach and days could train; the rest have theirs
n_own <- table(factor(own$station_number, d$station_number))
ask <- d[d$source == "psf" & d$trait_status %in% "own" & n_own >= trn_min_days, c("station_number", "lon", "lat")]
ask <- data.frame(id = ask$station_number, lon = ask$lon, lat = ask$lat)
f_air <- file.path(out_dir, sprintf("air_%s.rds", substr(wet:::wet_md5_text(c(
  paste(ask$id, sprintf("%.6f", ask$lon), sprintf("%.6f", ask$lat)), paste(trn_window), paste("cd", tbl_cd),
  tbl_gauge_air_md5)), 1, 10)))
stopifnot(identical(as.character(utils::packageVersion("cd")), tbl_cd))
if (!file.exists(f_air)) {
  stamp("reading the air of ", nrow(ask), " PSF stations")
  read <- tbl_strict(cd::cd_extract_daily(ask, trn_window[1], trn_window[2], variables = "tmean"))
  trn_save(as.data.frame(read), f_air)
}
psf_air <- readRDS(f_air)
logger_air <- loggers$air[loggers$air$variable == "tmean", names(air)]
tbl_same_build(rbind(psf_air[names(air)], logger_air), air)
air <- rbind(air, logger_air, psf_air[names(air)])
air <- air[air$id %in% d$station_number & !is.na(air$value), ]
stopifnot(!anyDuplicated(trn_day_key(air$id, air$date, d$station_number)))

# ---- seasons and own fits ----------------------------------------------------------------------
ids <- d$station_number
split_by <- function(x, id) split(x, factor(id, ids))
own_by <- split_by(own, own$station_number)
# a station at a time, which reads the same and does not search every day for each season
seasons <- lapply(own_by, function(w) {
  y <- tk$truth_years(w)
  if (is.null(y)) list(kept = NULL, stuck = NULL) else tk$truth_split(w, y)
})
seasons <- lapply(c(kept = "kept", stuck = "stuck"), function(k) do.call(rbind, lapply(seasons, `[[`, k)))
d$one_value <- ids %in% setdiff(seasons$stuck$station_number, seasons$kept$station_number)
stamp("days, air and seasons read")
both_by <- split_by(both, both$station_number)
air_by <- split_by(air, air$id)
cal <- lapply(stats::setNames(nm = ids), function(s) {
  a <- trn_calendar(own_by[[s]], air_by[[s]], s)
  more <- nrow(both_by[[s]]) > nrow(own_by[[s]])
  list(without = a, with = if (more) trn_calendar(both_by[[s]], air_by[[s]], s) else a)
})
of <- function(train, what) unname(vapply(cal, function(f) f[[train]][[what]], cal[[1]]$without[[what]]))
d$n_days <- of("without", "n")
d$n_days_with <- of("with", "n")
d$air_gap <- of("without", "air_gap")
why_own <- trn_why_out(d, held = is209)
why_with <- trn_why_out(transform(d, n_days = n_days_with), held = is209)
d$trains_without <- why_own == "" & d$source != "psf"
d$trains_with <- why_with == ""
d$why <- why_with

# each calendar that trains is fitted once and kept by its content, so a rerun fits only what is new
want <- c(lapply(cal[d$trains_without], function(f) f$without$series),
          lapply(cal[d$trains_with], function(f) f$with$series))
fit_key <- vapply(want, trn_fit_key, "")
f_fits <- file.path(out_dir, "fits.rds")
kept <- if (file.exists(f_fits)) readRDS(f_fits) else list()
todo <- which(!fit_key %in% names(kept) & !duplicated(fit_key))
if (length(todo)) {
  cl <- parallel::makeCluster(trn_workers())
  sums <- parallel::clusterEvalQ(cl, {
    suppressMessages(devtools::load_all(quiet = TRUE))
    source("scripts/temp_retrain_lib.R")
    trn_load()
    trn_code_sums()
  })
  if (!all(vapply(sums, identical, NA, code_pre))) {
    parallel::stopCluster(cl)
    stop("a worker loaded code other than this run hashed: run it again", call. = FALSE)
  }
  stamp("fitting ", length(todo), " records on ", length(cl), " workers")
  kept[fit_key[todo]] <- parallel::clusterApplyLB(cl, unname(want[todo]), function(s) trn_fit(s))
  parallel::stopCluster(cl)
  trn_save(kept, f_fits)
}
fitted <- do.call(rbind, kept[fit_key])
n1 <- sum(d$trains_without)
par <- lapply(stats::setNames(nm = trn_trains), function(t) {
  m <- matrix(NA_real_, length(ids), 4, dimnames = list(ids, c("a1", "a2", "a3", "rmse")))
  on <- d[[paste0("trains_", t)]]
  m[on, ] <- fitted[if (t == "without") seq_len(n1) else n1 + seq_len(sum(on)), ]
  m
})
stopifnot(all(is.finite(par$without[d$trains_without, ])), all(is.finite(par$with[d$trains_with, ])),
          isTRUE(all.equal(unname(par$without[is209, 1:3]), unname(as.matrix(fr$fit[g, c("a1", "a2", "a3")])),
                           tolerance = 1e-12)))

# ---- the test sites ------------------------------------------------------------------------------
# a logger beside a gauge of the 209 is that gauge's place, which is tested already: it trains only
gauges <- fr$stations[c("station_number", "lon", "lat")]
km <- tbl_distance_km(d[has, ], gauges)
d$beside <- FALSE
d$beside[has] <- d$source[has] == "logger" & rowSums(tbl_near(km)) > 0
truth <- seasons$kept
truth <- truth[truth$station_number %in% ids[d$trains_with & !d$beside], ]
# the 209 keep their tracked seasons
t209 <- truth[truth$station_number %in% gauges$station_number, ]
key2 <- function(x) sort(paste(x$station_number, x$year), method = "radix")
stopifnot(identical(key2(t209), key2(fr$truth)))
d$test <- ids %in% truth$station_number
d$n_years <- as.integer(table(factor(truth$station_number, ids)))
d$class <- NA_character_
d$class[d$test] <- trn_class(d$stream_order[d$test])

# connected pairs, of the sites that train or are tested
keep <- d$trains_with | d$trains_without | d$test
s <- d[keep, ]
related <- tbl_related(s, s)
related <- related | t(related)
diag(related) <- FALSE
p <- fr$stations$station_number
if (!identical(related[p, p], fr$related)) stop("the 209's connected pairs are not the frame's", call. = FALSE)
if (!all(s$station_number[s$source == "psf"] %in% usable)) {
  stop("a PSF station its files do not call usable", call. = FALSE)
}
stamp(sum(s$trains_without), " sites train without PSF, ", sum(s$trains_with), " with; ", sum(s$test), " are tested")

key <- substr(wet:::wet_md5_text(c(code, paste(names(trn_inputs), trn_inputs), trn_catchment_md5)), 1, 10)
at <- function(x, id = "station_number") x[x[[id]] %in% s$station_number, ]
f_out <- file.path(out_dir, sprintf("inputs_%s.rds", key))
trn_save(list(key = key, code = code, sites = s, related = related, truth = truth, own = at(own), fill = at(fill),
              air = at(air[c("id", "date", "value")], "id"), calendar = cal[s$station_number],
              par = lapply(par, function(m) m[s$station_number, ]),
              organization = psf_list$organization[match(sub("^PSF_", "", s$station_number), psf_list$station_id)]),
         f_out)

# ---- the report -----------------------------------------------------------------------------------
line <- function(label, x) sprintf("  %-66s %9s", label, format(as.integer(x), big.mark = ",", trim = TRUE))
lines_of <- function(x) if (length(x)) sprintf("  %-66s %9s", names(x), trn_few(x)) else "  none"
tab <- function(rows, class, levels) {
  f <- function(k) trn_few(table(factor(class[rows & s$source %in% k], levels)))
  data.frame(class = levels, ours = f(c("gauge", "logger")), psf = f("psf"))
}
show <- function(x) paste0("  ", utils::capture.output(print(x, row.names = FALSE)))
orders <- sort(unique(trn_orders(s$stream_order)))
bins <- levels(trn_area_bins(1))
area <- as.character(trn_area_bins(10^s$log_area))
of_order <- trn_orders(s$stream_order)
train <- cbind(tab(s$trains_with, of_order, orders), tab(s$test, of_order, orders)[-1])
train_a <- cbind(tab(s$trains_with, area, bins), tab(s$test, area, bins)[-1])
names(train) <- names(train_a) <- c("class", "train_ours", "train_psf", "test_ours", "test_psf")
ours <- d$source != "psf"
# PSF's two reasons that lie in the reach's watershed are one line: the first alone is under trn_least
why_psf <- d$why[!ours]
why_psf[grepl("^its reach is not on|^under 95 %", why_psf)] <-
  "its reach is off its watershed's line, or under 95 % of its basin has traits"
org <- psf_list$organization[match(sub("^PSF_", "", s$station_number[s$source == "psf"]), psf_list$station_id)]
stopifnot(!anyNA(org))
org <- sort(table(org), decreasing = TRUE)
org <- org[order(-as.integer(org), names(org), method = "radix")]
creek <- s$test & s$class %in% "creek"
in_group <- sort(as.integer(table(s$group[creek])), decreasing = TRUE)
full <- in_group >= trn_least
nm <- named[order(named$id), ]
lines <- c(
  "The stations two stream temperature models train on and are tested at (#428). Counts only.",
  sprintf("rule %s as registered at %s (md5 %s)", trn_rule_file, substr(trn_rule_commit, 1, 8), rule_md5),
  sprintf("inputs: %s", key), sprintf("inputs md5: %s", unname(tools::md5sum(f_out))),
  sprintf("code: %s", code), sprintf("frame: %s", fr$key),
  sprintf("days %s to %s; catchment tree parts md5 %s; cd %s", trn_window[1], trn_window[2], trn_catchment_md5, tbl_cd),
  "PSF is the Pacific Salmon Foundation Stream Temperature Database, its station list of 2027-01-01.", "",
  "## Sites",
  line("we hold", sum(ours)), line("  that train on their own days", sum(d$trains_without)),
  line("  that train once PSF's days are added", sum(d$trains_with & ours)),
  line("PSF stations with a record we may use", nrow(records)), line("  usable by its files", length(usable)),
  line("  that train", sum(d$trains_with & !ours)),
  line("train in all, with PSF", sum(d$trains_with)), "",
  "## Why a site we hold does not train, the first reason that applies", lines_of(table(d$why[ours & d$why != ""])), "",
  "## Why a PSF station does not", lines_of(attr(usable, "dropped")), lines_of(table(why_psf[why_psf != ""])), "",
  "## Days that train",
  line("our own, at sites that train", sum(own$station_number %in% ids[ours & d$trains_with])),
  line("PSF adds at our sites that train", sum(fill$station_number %in% ids[d$trains_with])),
  line("  at this many of them", length(intersect(fill$station_number, ids[d$trains_with]))),
  line("at PSF's stations that train", sum(own$station_number %in% ids[!ours & d$trains_with])), "",
  "## Test sites and their seasons",
  line("the baseline's 209 gauges", nrow(gauges)), line("  seasons", nrow(t209)),
  line("other gauges", sum(s$test & s$source == "gauge") - nrow(gauges)),
  line("  seasons", sum(s$n_years[s$source == "gauge"]) - nrow(t209)),
  line("loggers", sum(s$test & s$source == "logger")), line("  seasons", sum(s$n_years[s$source == "logger"])),
  line("PSF's stations", sum(s$test & s$source == "psf")), line("  seasons", sum(s$n_years[s$source == "psf"])),
  line("on small creeks (stream order 1 or 2)", sum(creek)), line("  seasons", sum(s$n_years[creek])),
  line("  of these, sites we hold", sum(creek & s$source != "psf")),
  sprintf("  in %d drainage groups, the fullest with %s; fewer than %d in each other", length(in_group),
          paste(in_group[full], collapse = ", "), trn_least),
  line("drainage groups with a test site", length(unique(s$group[s$test]))), "",
  "## By stream order", show(train), "", "## By upstream area", show(train_a), "",
  "## Gauges with no reach in the station table and a year of days",
  sprintf("  %s %-46s %s", nm$id, nm$name,
          ifelse(is.na(nm$why),
                 sprintf("placed on the stream of its name, %.0f m off, %.1f km2 by the atlas", nm$m, nm$km2),
                 paste("left out:", nm$why))), "",
  "## Who collected the records of PSF's stations that train, most stations first", paste0("  ", names(org)))
trn_code_same(code_pre)
writeLines(lines, file.path("data", "checks", "temp_retrain_inputs.txt"))
cat(lines, sep = "\n")
stamp("inputs in ", basename(f_out))
