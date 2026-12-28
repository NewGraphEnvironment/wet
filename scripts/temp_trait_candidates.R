# Does a measure of groundwater help predict a stream's temperature parameters from its catchment
# (#333, #342)? Two candidate traits beside the whole-station baseline's eight, on its holdout.
#
#   WET_DATA_ROOT=<main checkout>/data WET_PGHOST=127.0.0.1 Rscript scripts/temp_trait_candidates.R
#
# The rule, the two candidates and what is printed beside them are
# scripts/temp_trait_candidates_rule.R, registered at the commit scripts/temp_trait_candidates_lib.R
# names; this script refuses another version. In order, each stopping the run when it fails:
#   the side table, one column per candidate and a row per station of the frame, NA where it has none
#   parity: the eight-trait arm on every station, through the function every candidate goes through,
#     is the stored baseline's GSDD at every station-year in both pools, within 1e-10
#   the plants: a column of noise does not pass, and the stations' own eq0 plus noise does
#   each candidate under the rule
#
# Needs the frame and its caches, HYDAT at the pinned release, the live discharge build (its manifest
# and the monthly parts of the stations' watershed groups) and the Freshwater Atlas database for those
# groups. Writes data/checks/temp_trait_candidates.txt, byte-identical on a rerun from its caches,
# <root>/temp_trait_candidates/traits_<frame>_<key>.rds and scores_<frame>_<key>.rds; the key is the
# frame, the code, the HYDAT release and the discharge build's parts digest. WET_WORKERS processes,
# 4 by default.

lib_md5 <- tools::md5sum("scripts/temp_trait_candidates_lib.R")
source("scripts/temp_trait_candidates_lib.R")
code_pre <- ttc_code_begin(lib_md5)
ttc_load()
code <- ttc_code_loaded(code_pre)
rule_md5 <- held_md5(ttc_rule_file, ttc_rule_commit)
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
root <- ts_root()
dir <- file.path(root, "temp_trait_candidates")
dir.create(dir, showWarnings = FALSE)
put <- function(x, f) {
  saveRDS(x, paste0(f, ".part"))
  if (!file.rename(paste0(f, ".part"), f)) stop("could not move ", f, " into place", call. = FALSE)
}

fr <- tb_frame_read(file.path(root, "temp_baseline"))
st <- fr$stations
ids <- st$station_number
catalog <- wet_catalog()
digest <- wet_catalog_digest(catalog)
key <- substr(wet:::wet_md5_text(c(fr$key, code, ttc_release, digest)), 1, 10)

# ---- the side table --------------------------------------------------------------------------------------
f_traits <- file.path(dir, sprintf("traits_%s_%s.rds", fr$key, key))
if (file.exists(f_traits)) {
  side <- readRDS(f_traits)
  stamp("the side table from ", f_traits)
} else {
  q <- wet:::wet_hydat_daily(wet:::wet_hydat(ttc_release), ids)
  q <- split(q[c("date", "q_m3s")], factor(q$station_number, levels = ids))
  bfi <- t(vapply(q, function(d) {
    ttc_bfi(d$date, d$q_m3s)
  }, numeric(2)))
  stamp("baseflow index at ", sum(!is.na(bfi[, "bfi"])), " gauges")
  conn <- DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
    dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"),
    password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10
  )
  lfid <- sort(unique(st$linear_feature_id))
  groups <- DBI::dbGetQuery(conn, sprintf(
    paste("SELECT linear_feature_id, watershed_group_code FROM whse_basemapping.fwa_stream_networks_sp",
          "WHERE linear_feature_id IN (%s) ORDER BY linear_feature_id"), paste(sprintf("%.0f", lfid), collapse = ", ")))
  DBI::dbDisconnect(conn)
  stopifnot(identical(as.numeric(groups$linear_feature_id), as.numeric(lfid)), !anyNA(groups$watershed_group_code))
  months <- wet_segment_monthly(NULL, lfid, source = "pcic_routed",
                                groups = sort(unique(groups$watershed_group_code)), catalog = catalog)
  low <- ttc_low_share(months, st$linear_feature_id)
  # the build is overwritten in place, its parts first and its manifest last, so the manifest alone
  # cannot show a read made during an upload: the parts themselves are held to it, after the read
  parts <- catalog[catalog$dataset == "discharge/fwa/v1/segment_monthly" & catalog$source == "pcic_routed", ]
  if (!nrow(parts) || !all(wet_catalog_verify(parts)$ok) ||
        !identical(wet_catalog_digest(wet_catalog()), digest)) {
    stop("the discharge build changed during the read", call. = FALSE)
  }
  side <- data.frame(station_number = ids, bfi_gauge = bfi[, "bfi"], bfi_years = as.integer(bfi[, "years"]),
                     winter_share = low$share, low_month = low$month, row.names = NULL)
  put(side, f_traits)
  stamp("low-flow share at ", sum(!is.na(side$winter_share)), " segments")
}
stopifnot(identical(side$station_number, ids), all(ttc_candidates %in% names(side)))

# ---- the arms ------------------------------------------------------------------------------------------------
x <- as.matrix(st[tb_traits])
rownames(x) <- ids
th <- tb_theta(as.matrix(fr$fit[c("a1", "a2", "a3")]))
rownames(th) <- ids
bars <- vapply(ttc_candidates, function(w) {
  k <- !is.na(side[[w]])
  ttc_bar(side[[w]][k], ncol(x), st$fold[k], fr$related[k, k])
}, character(1))
set.seed(ts_seed)
plants <- list(noise = stats::rnorm(length(ids)),
               signal = th[, "eq0"] + stats::rnorm(length(ids), 0, stats::sd(th[, "eq0"])))
n_have <- vapply(ttc_candidates, function(w) sum(!is.na(side[[w]])), integer(1))
reach <- n_have[n_have >= ttc_min_stations & bars == ""]
if (!length(reach)) stop("no candidate reaches the minimum, so nothing can be judged", call. = FALSE)
smallest <- names(reach)[which.min(reach)]

f_in <- fill_files(file.path(root, "temp_fill"))
in_line <- tb_inputs_line(f_in)
f_scores <- file.path(dir, sprintf("scores_%s_%s.rds", fr$key, key))
if (file.exists(f_scores)) {
  arms <- readRDS(f_scores)
  if (!identical(arms$inputs, in_line)) stop(f_scores, " was scored on other caches", call. = FALSE)
  stamp("scores from ", f_scores)
} else {
  inputs <- fill_load(f_in)
  water <- split(inputs$water, factor(inputs$water$station_number, levels = ids))
  air <- split(inputs$air, factor(inputs$air$id, levels = ids))
  cl <- ttc_cluster(code_pre)
  own <- parallel::clusterMap(cl, ts_series, water, air, ids, .scheduling = "dynamic")
  stopifnot(isTRUE(all.equal(unname(do.call(rbind, lapply(own, `[[`, "par"))),
                             unname(as.matrix(fr$fit[c("a1", "a2", "a3")])), tolerance = 1e-12)))
  ctx <- list(ids = ids, z = lapply(own, `[[`, "z"), x = x, th = th, fold = st$fold, related = fr$related, cl = cl,
              years = split(fr$truth$year, factor(fr$truth$station_number, levels = ids)))
  every <- rep(TRUE, length(ids))
  some <- !is.na(side[[smallest]])
  stamp("series ready; scoring on ", length(cl), " workers")
  arms <- list(inputs = in_line, all = ttc_arm(ctx, every),
               all_noise = ttc_arm(ctx, every, plants$noise), all_signal = ttc_arm(ctx, every, plants$signal),
               some_noise = ttc_arm(ctx, some, plants$noise), some_signal = ttc_arm(ctx, some, plants$signal))
  stamp("parity and plants scored")
  for (w in ttc_candidates[bars == ""]) {
    k <- !is.na(side[[w]])
    arms[[paste(w, "traits")]] <- ttc_arm(ctx, k, methods = tb_methods)
    arms[[paste(w, "with")]] <- ttc_arm(ctx, k, side[[w]], methods = tb_methods)
    stamp(w, " scored at ", sum(k), " stations")
  }
  parallel::stopCluster(cl)
  ttc_code_same(code)
  put(arms, f_scores)
}

# ---- parity, then the plants ----------------------------------------------------------------------------------
base <- readRDS(file.path(root, "temp_baseline", sprintf("scores_%s.rds", fr$key)))
base_report <- readLines(file.path("data", "checks", "temp_baseline.txt"))
stopifnot(identical(base$frame, fr$key), sprintf("frame: %s", base$frame) %in% base_report,
          sprintf("code: %s", base$code) %in% base_report)
b <- base$scores
a <- arms$all
m <- match(paste(a$run, a$station_number, a$year), paste(b$run, b$station_number, b$year))
stopifnot(nrow(a) == 2 * nrow(fr$truth), !anyNA(m), identical(is.na(a$gsdd), is.na(b$gsdd[m])))
if (max(abs(a$gsdd - b$gsdd[m]), na.rm = TRUE) > 1e-10 || max(abs(a$gsdd_obs - b$gsdd_obs[m])) > 1e-10) {
  stop("the eight-trait arm is not the stored baseline", call. = FALSE)
}
regression <- function(d) d[grepl(" regression$", d$run), ]
planted <- list("noise, all stations" = ttc_compare(arms$all, arms$all_noise),
                "signal, all stations" = ttc_compare(arms$all, arms$all_signal),
                noise = ttc_compare(regression(arms[[paste(smallest, "traits")]]), arms$some_noise),
                signal = ttc_compare(regression(arms[[paste(smallest, "traits")]]), arms$some_signal))
names(planted)[3:4] <- paste(names(planted)[3:4], "stations with", smallest, sep = ", ")
plant_text <- vapply(names(planted), function(w) {
  ttc_verdict_text(w, planted[[w]]$verdict, planted[[w]]$stations)
}, character(1))
if (!identical(unname(vapply(planted, function(p) p$verdict$pass, logical(1))), c(FALSE, TRUE, FALSE, TRUE))) {
  stop("a plant came out wrong, so no candidate is judged:\n", paste(plant_text, collapse = "\n"), call. = FALSE)
}

# ---- the candidates ----------------------------------------------------------------------------------------------
judged <- lapply(stats::setNames(ttc_candidates[bars == ""], ttc_candidates[bars == ""]), function(w) {
  ttc_compare(arms[[paste(w, "traits")]], arms[[paste(w, "with")]])
})
verdict_lines <- vapply(ttc_candidates, function(w) {
  if (nzchar(bars[[w]])) return(sprintf("  %s: no verdict, not scored (%s)", w, bars[[w]]))
  ttc_verdict_text(w, judged[[w]]$verdict, judged[[w]]$stations)
}, character(1))

fmt <- function(x, digits = 4) utils::capture.output(print(x, row.names = FALSE, digits = digits))
gains_of <- function(j) {
  info <- st[match(rownames(j$gain), ids), ]
  rows <- list("all with it" = rep(TRUE, nrow(info)), natural = info$regulated == "natural",
               "not a lake outlet" = !info$lake %in% TRUE, "glacier cover 1 % or more" = info$glacier >= ts_glacier_min)
  cbind(stations_read = names(rows), do.call(rbind, lapply(rows, function(k) {
    g <- j$gain[k, , drop = FALSE]
    ci <- ts_boot(g)
    data.frame(stations = nrow(g), b.gain = mean(g[, "blocked"]), b.lo = ci["blocked", 1], b.hi = ci["blocked", 2],
               lf.gain = mean(g[, "leakfree"]), lf.lo = ci["leakfree", 1], lf.hi = ci["leakfree", 2])
  })))
}
with_trait <- function(w) {
  v <- side[[w]]
  k <- !is.na(v)
  spread <- stats::quantile(v[k], c(0, 0.1, 0.25, 0.5, 0.75, 0.9, 1), names = FALSE)
  r <- stats::cor(v[k], cbind(x[k, ], th[k, ]))[1, ]
  c(sprintf("spread: min %.3f, p10 %.3f, p25 %.3f, median %.3f, p75 %.3f, p90 %.3f, max %.3f", spread[1], spread[2],
            spread[3], spread[4], spread[5], spread[6], spread[7]),
    sprintf("correlation with each trait: %s", paste(sprintf("%s %.2f", tb_traits, r[tb_traits]), collapse = ", ")),
    sprintf("correlation with the stations' own theta: %s",
            paste(sprintf("%s %.2f", tb_theta_names, r[tb_theta_names]), collapse = ", ")),
    sprintf("share of its variance the eight traits explain: %.2f", summary(stats::lm(v[k] ~ x[k, ]))$r.squared))
}
both <- stats::complete.cases(side[ttc_candidates])
lines <- c(
  "Two groundwater measures as a ninth trait of the whole-station temperature baseline (#333, #342)",
  sprintf("rule %s as registered at %s (md5 %s)", ttc_rule_file, substr(ttc_rule_commit, 1, 8), rule_md5),
  sprintf("frame: %s", fr$key),
  sprintf("code: %s", code),
  sprintf("gsdd %s; HYDAT %s", utils::packageVersion("gsdd"), ttc_release),
  sprintf("discharge build: %d parts, digest %s", nrow(catalog), digest),
  in_line,
  sprintf("stations %d; truth station-years %d", length(ids), nrow(fr$truth)),
  paste("parity: the eight-trait arm on every station is the stored baseline's GSDD at every station-year in both",
        "pools, within 1e-10"),
  "",
  "## The plants, through the same functions: noise must not pass, the stations' own eq0 plus noise must",
  plant_text, "",
  "## The rule's outcome", "Adding the candidate to the eight traits, GSDD error at stations held out:",
  verdict_lines, "",
  unlist(lapply(names(judged), function(w) {
    j <- judged[[w]]
    by <- j$by_station
    n_yr <- side$bfi_years[!is.na(side$bfi_gauge)]
    c(sprintf("## %s: %d stations, %d truth station-years, %d left out", w, j$stations, j$truth, j$left_out),
      if (w == "bfi_gauge") {
        sprintf("complete years behind it: median %.0f, fewest %d", stats::median(n_yr), min(n_yr))
      },
      if (w == "winter_share") {
        t <- table(factor(side$low_month, levels = 1:12))
        sprintf("month of the lowest flow: %s", paste(sprintf("%s %d", month.abb, as.integer(t)), collapse = ", "))
      },
      with_trait(w),
      sprintf("without it: %s", paste(ids[is.na(side[[w]])], collapse = " ")),
      "gain with a 90 % interval over resampled stations; the rule reads the first row's gains alone",
      fmt(gains_of(j)),
      "GSDD mean absolute error by run, degC-days",
      fmt(data.frame(run = colnames(by), stations = colSums(!is.na(by)), gsdd_mae = colMeans(by, na.rm = TRUE))), "")
  })),
  sprintf("correlation of the two candidates at the %d stations with both: %.2f", sum(both),
          stats::cor(side[both, ttc_candidates[1]], side[both, ttc_candidates[2]])),
  "",
  paste("The area behind log_area at 08JB002, 08LE020, 08LF033, 08NE039 and 08NL050 is the frame's, measured further",
        "down their river, none more than 0.2 % off."),
  paste("The low-flow share at 08KH006, 08MH141 and 08NM050 is not their river's: the frame's segment there is a side",
        "channel or a connector (data/checks/temp_baseline_own_line.txt)."))
ttc_code_same(code)
writeLines(lines, file.path("data", "checks", "temp_trait_candidates.txt"))
cat(lines, sep = "\n")
