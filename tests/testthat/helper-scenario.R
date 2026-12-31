# A tiny made-up tree of flow under two emissions pathways, laid out as
# s3://fresh-bc/discharge_scenario/fwa/v1/ (#398): segments 701001 and 701002 in watershed group SALR,
# two climate models and their median, two periods. Segment 701002 stands on the main-flow tree's area.
scenario_models <- c("ACCESS1-0", "CanESM2")
scenario_periods <- c("1981-2010", "2041-2070")

# One part's rows. The annual flow of each model, pathway and period is written out, and a month's flow
# moves with the model, so the median of the models is no one model's row
scenario_fixture_part <- function(rcp, forcing) {
  year <- list(rcp45 = list("ACCESS1-0" = c(2, 2.2), CanESM2 = c(3, 3.9)),
               rcp85 = list("ACCESS1-0" = c(2.1, 2.5), CanESM2 = c(3.1, 4.5)))[[rcp]]
  shares <- list("ACCESS1-0" = c(2, 2, 3, 6, 16, 22, 17, 10, 7, 6, 5, 4) / 100,
                 CanESM2 = c(4, 5, 6, 7, 10, 7, 22, 16, 6, 3, 12, 2) / 100)
  flow <- function(m, id) c(1, shares[[m]] * 12)[1:13] * year[[m]][match(id[2], scenario_periods)] * as.numeric(id[1])
  one <- function(seg, scale, period, area) {
    q <- if (forcing == "ensemble") {
      (flow("ACCESS1-0", c(scale, period)) + flow("CanESM2", c(scale, period))) / 2
    } else {
      flow(forcing, c(scale, period))
    }
    data.frame(linear_feature_id = seg, watershed_group_code = "SALR", month = 0:12, runoff_mm = q * 100, q_m3s = q,
               coverage = 1, area_source = area, period = period, pick = forcing == "ensemble")
  }
  do.call(rbind, lapply(scenario_periods, function(p) {
    rbind(one(701001L, 1, p, "polygon"), one(701002L, 0.5, p, "mainflow_tree"))
  }))
}

scenario_fixture_parts <- function() {
  k <- expand.grid(forcing = c(scenario_models, "ensemble"), rcp = c("rcp45", "rcp85"), stringsAsFactors = FALSE)
  keys <- sprintf("segment_monthly/scenario=%s/forcing=%s/source=pcic_gridded/part-100.parquet", k$rcp, k$forcing)
  stats::setNames(Map(scenario_fixture_part, k$rcp, k$forcing), keys)
}

# The tree in a temporary directory with its manifest, or a skip without duckdb. `change` edits a part's
# rows before it is written: function(rows, key).
local_scenario_tree <- function(change = function(x, key) x, env = parent.frame()) {
  testthat::skip_if_not_installed("duckdb")
  root <- file.path(withr::local_tempdir(.local_envir = env), "discharge_scenario", "fwa", "v1")
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  parts <- scenario_fixture_parts()
  for (key in names(parts)) {
    f <- file.path(root, key)
    dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
    duckdb::duckdb_register(con, "part", change(parts[[key]], key))
    DBI::dbExecute(con, sprintf("COPY part TO '%s' (FORMAT parquet)", f))
    duckdb::duckdb_unregister(con, "part")
  }
  wet_manifest_write(root, "discharge_scenario/fwa/v1", drainage = c("100" = "Fraser River"),
                     sources = list(list(source = "pcic_gridded", description = "Made-up scenario values.",
                                         citation = "Fixture; not data.", provenance = list(runs = "fixture"))),
                     provenance = list(wet_version = "fixture", wet_commit = "fixture"),
                     crate_version = "0.0.0", built = as.POSIXct("2026-12-31 00:00:00", tz = "UTC"))
  root
}
local_scenario_catalog <- function(..., env = parent.frame()) {
  wet_catalog(file.path(local_scenario_tree(..., env = env), "manifest.json"))
}

# The scenario tree (#398), its variable renamed to a throwaway schema; its ID stays the scenario tree's
local_scenario_load <- function(conn, ..., env = parent.frame()) {
  cat <- local_scenario_catalog(..., env = env)
  digits <- as.integer(strsplit(as.character(Sys.getpid()), "")[[1]])
  schema <- paste0("wet_test_", paste(letters[digits + 1L], collapse = ""))
  cat$dataset <- sub("^discharge_scenario/", paste0(schema, "/"), cat$dataset)
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)), envir = env)
  cat
}
