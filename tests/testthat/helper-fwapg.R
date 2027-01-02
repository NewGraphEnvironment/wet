# A connection to the local fwapg (WET_PG* env vars, defaulting to the
# fresh-db container), or a skip. Never on CI: these tests need the database.
local_fwapg <- function(env = parent.frame()) {
  skip_on_ci()
  skip_on_cran()
  skip_if_not_installed("RPostgres")
  conn <- tryCatch(fwapg_connect(), error = function(e) NULL)
  if (is.null(conn)) skip("no fwapg database")
  withr::defer(DBI::dbDisconnect(conn), envir = env)
  conn
}

fwapg_connect <- function() {
  DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("WET_PGHOST", "localhost"),
    port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
    dbname = Sys.getenv("WET_PGDATABASE", "fwapg"),
    user = Sys.getenv("WET_PGUSER", "postgres"),
    password = Sys.getenv("WET_PGPASSWORD", "postgres")
  )
}

# A connection whose fwa_indexpoint() breaks a tie between two segments of one stream (the fwapg
# fork's migration 202610240132, #127), or a skip naming it. WET_FWAPG_TRIAL names a migration file
# to apply inside a transaction rolled back when the test ends (wet_pg_trial()), so the tests can run
# against migrations not yet applied to the database; it takes one file, so give several joined, each
# without its own BEGIN; and COMMIT;.
# WET_FWAPG_CURRENT=true (or 1) says the database should already have it: then
# a stale one does not skip, the assertions run and fail, and so does the gate
# test in test-wet_station_snap.R, which reads the committed state on its own
# connection, never a trial, and fails rather than skips when it cannot connect.
local_fwapg_indexpoint <- function(env = parent.frame()) {
  conn <- local_fwapg(env)
  trial <- Sys.getenv("WET_FWAPG_TRIAL")
  if (nzchar(trial)) {
    # tests run from tests/testthat, so a relative path names the wrong file
    if (!file.exists(trial)) stop("WET_FWAPG_TRIAL names no file: ", trial, " (give an absolute path)")
    # rolled back when the test ends, before the disconnect local_fwapg() deferred
    wet:::wet_pg_trial(conn, trial, env = env)
  }
  if (!fwapg_indexpoint_current(conn) && !fwapg_current_wanted()) {
    skip("fwapg's fwa_indexpoint() predates migration 202610240132__indexpoint_tiebreak")
  }
  conn
}

# Whether a tie goes to the upper segment, asked of the function rather than of its text, so a later
# edit to it does not make the tests skip again. The ties are planted: a point on the joint of two
# segments of one stream is at distance 0 from both. 25 joints of the Willow River, inside one
# watershed group; before the migration row order gave the upper segment at 13 of them.
fwapg_indexpoint_current <- function(conn) {
  r <- DBI::dbGetQuery(conn, "
    SELECT count(*)::integer AS n, count(*) FILTER (WHERE c.linear_feature_id = s.linear_feature_id)::integer AS upper
    FROM (SELECT linear_feature_id, blue_line_key, ST_StartPoint(geom) AS pt
          FROM whse_basemapping.fwa_stream_networks_sp
          WHERE blue_line_key = 356360570 AND edge_type != 6010 AND downstream_route_measure BETWEEN 8000 AND 20000
          ORDER BY downstream_route_measure LIMIT 25) s
    CROSS JOIN LATERAL whse_basemapping.fwa_indexpoint(s.pt, 1, 10) c
    WHERE c.blue_line_key = s.blue_line_key")
  if (r$n != 25L) stop("the planted ties read ", r$n, " joints, not 25", call. = FALSE)
  r$upper == r$n
}

# Whether fwa_watershedatmeasure() still reads area outside BC from hydrosheds and NHD, which the
# fork's migration 202610131654 ends
fwapg_reads_exbc <- function(conn) {
  grepl("exbc", DBI::dbGetQuery(conn, "SELECT pg_get_functiondef(
    'whse_basemapping.fwa_watershedatmeasure(integer, double precision)'::regprocedure) AS d")$d)
}

fwapg_current_wanted <- function() tolower(Sys.getenv("WET_FWAPG_CURRENT")) %in% c("true", "1")
