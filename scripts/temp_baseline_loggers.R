# Water temperature at sites outside the gauge network (#253, move 38): the whole-station
# baseline of scripts/temp_baseline.R read on the small-stream logger sites, which never train.
#
#   Rscript scripts/temp_baseline_loggers.R
#
# The rule, its thresholds and its verdict are scripts/temp_baseline_loggers_rule.R, registered
# at 20845f71 before any logger site was predicted or scored; this script refuses another version
# of that file. The functions are scripts/temp_baseline_loggers_lib.R.
#
# Run it after scripts/temp_baseline.R, under that script's own guard: the recovery report is
# HEAD's copy, passed, and names the code and the gauge frame (tb_recovery_first()). It reads the
# gauge frame and data/temp_baseline/scores_<frame>.rds, refused unless they are the run the
# committed data/checks/temp_baseline.txt reports.
#
# Needs wet's logger files (wet_temp_daily() reads the cache, and fetches the Nechako's once), cd
# at the version the gauges' air was read with, fwapg (WET_PG*), and the province run the gauge
# frame names with the upstream means at the sites' watersheds (the machine with the full run, or
# a bundle cut to the watersheds it lists, in data/temp_baseline/loggers/watersheds_needed.txt,
# when it stops). The water, the air and the segments are read once and kept in
# data/temp_baseline/loggers/inputs_<key>.rds, under tbl_key(); the report names that file's md5.
# Writes data/checks/temp_baseline_loggers.txt, byte-identical on a rerun, and
# data/temp_baseline/loggers/scores_<frame>_<key>.rds.

tb_lib <- "scripts/temp_baseline_lib.R"
tb_lib_md5 <- tools::md5sum(tb_lib)
source("scripts/temp_baseline_lib.R")
lib <- "scripts/temp_baseline_loggers_lib.R"
lib_md5 <- tools::md5sum(lib)
source(lib)
code <- tbl_code_load(lib_md5, tb_lib_md5)  # the package, both rules, and `tk`, what is taken from other scripts
options(width = 200)
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
stopifnot(requireNamespace("gsdd", quietly = TRUE))

# ---- the rule as registered -------------------------------------------------------------------
rule_file <- "scripts/temp_baseline_loggers_rule.R"
rule_commit <- "20845f716efe0d078549458a2c513793cb9856c8"
rule_md5 <- tk$held_md5(rule_file, rule_commit)

# ---- the gauge pool ---------------------------------------------------------------------------
fr <- tb_frame_read()
tb_recovery_first(fr, code$gauge)
gauge_report <- file.path("data", "checks", "temp_baseline.txt")
gs <- readRDS(file.path("data", "temp_baseline", sprintf("scores_%s.rds", fr$key)))
tbl_inputs_fixed(fr$key, gauge_report)
gauge <- tbl_gauge_held(gs, fr, code$gauge, gauge_report)
tbl_gauges_same(fr, gs$cv)
stamp("the gauge pool's scores are the committed report's, and its predictions are remade by the logger path")

# ---- the sites' water, air and segments, read once --------------------------------------------
sites <- tbl_sites()
placed <- sites[sites$placed, ]
sql <- tbl_segments_sql(placed$linear_feature_id, tk$routed_own_line_sql)
key <- tbl_key(sql)
out_dir <- file.path("data", "temp_baseline", "loggers")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
f_in <- file.path(out_dir, sprintf("inputs_%s.rds", key))
if (!file.exists(f_in)) {
  stamp("reading the water of ", nrow(placed), " placed sites")
  water <- tbl_strict(wet_temp_daily(placed$station_number, from = tbl_window[1], to = tbl_window[2],
                                     sources = names(tbl_series)))
  stamp("reading their air")
  air <- tbl_strict(cd::cd_extract_daily(data.frame(id = placed$station_number, lon = placed$lon, lat = placed$lat),
                                         tbl_window[1], tbl_window[2], variables = "tmean"))
  conn <- DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
    dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"),
    password = Sys.getenv("WET_PGPASSWORD", "postgres"),
    connect_timeout = 10
  )
  segments <- DBI::dbGetQuery(conn, sql)
  DBI::dbDisconnect(conn)
  saveRDS(list(key = key, water = water, air = as.data.frame(air), segments = segments), paste0(f_in, ".part"))
  if (!file.rename(paste0(f_in, ".part"), f_in)) stop("could not move the inputs into place")
}
in_md5 <- unname(tools::md5sum(f_in))
inputs <- readRDS(f_in)
tbl_inputs_whole(inputs, key, placed)
f_air <- fill_files(file.path("data", "temp_fill"))[["air"]]
stopifnot(identical(unname(tools::md5sum(f_air)), tbl_gauge_air_md5))
tbl_same_build(inputs$air, readRDS(f_air))

# ---- the logger frame -------------------------------------------------------------------------
key_dir <- tk$wb_key_dir()
if (!identical(basename(key_dir), fr$provenance$run)) {
  stop("the gauge frame's traits are from the province run ", fr$provenance$run, ", not ", basename(key_dir),
       call. = FALSE)
}
ids <- sort(unique(stats::na.omit(inputs$segments$watershed_feature_id)))
up <- tk$upstream_read(ids, key_dir, out_dir)
gl <- readRDS(file.path("data", "wb_small_basin", fr$provenance$glacier))
lk <- readRDS(file.path("data", "temp_baseline", fr$provenance$lake))
stamp("the logger frame")
f <- tbl_frame(sites, inputs$segments, up, gl, lk, fr$stations, inputs$water, inputs$air, tk)
held <- tbl_identity(f$sites, f$related, fr)
# the two sites beside gauges the frame keeps, on those gauges' own segments
stopifnot(all(c("08EE003", "08EE013") %in% held))
stamp(sum(f$sites$kept), " of ", nrow(sites), " sites kept; identical to the frame's rows at ",
      paste(held, collapse = ", "))

# ---- scores, outcomes and the report ----------------------------------------------------------
r <- tbl_score(f, fr, gauge, tk)
head <- c(
  sprintf("rule %s as registered at %s (md5 %s)", rule_file, substr(rule_commit, 1, 8), rule_md5),
  sprintf("gauge frame: %s", fr$key),
  sprintf("gauge code: %s", code$gauge),
  sprintf("logger code: %s", code$logger),
  sprintf("logger key: %s (%s)", key, paste(names(tbl_series), tbl_series, collapse = ", ")),
  sprintf("logger inputs: %s md5 %s", basename(f_in), in_md5),
  sprintf("gsdd %s; cd %s; province run %s; glacier cache %s; lake cache %s", utils::packageVersion("gsdd"), tbl_cd,
          basename(key_dir), fr$provenance$glacier, fr$provenance$lake),
  sprintf("codes, traits and related gauges made again by the logger path identical to the frame's at: %s",
          paste(held, collapse = ", ")))
lines <- tbl_report(r, head)
tbl_code_same(code)
saveRDS(c(list(gauge_frame = fr$key, key = key, code = code), r),
        file.path(out_dir, sprintf("scores_%s_%s.rds", fr$key, key)))
writeLines(lines, file.path("data", "checks", "temp_baseline_loggers.txt"))
cat(lines, sep = "\n")
