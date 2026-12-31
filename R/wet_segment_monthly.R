#' Monthly and annual flow on FWA segments
#'
#' Reads mean flow per month on Freshwater Atlas stream segments, by source,
#' in the shape of [wet_station_monthly()] (`month` 1-12, and 0 for the mean
#' annual flow), so a gauge comparison is a join on `month` after
#' [wet_station_snap()].
#'
#' @section Where the values come from:
#' With `from = "published"` (the default) the values are wet's published
#' product, `discharge/fwa/v1/segment_monthly` ([wet_catalog()]): from the
#' Postgres table `discharge.fwa_v1_segment_monthly` that [wet_db_load()]
#' writes when `conn` is given, otherwise straight from the parquet parts the
#' manifest lists, through duckdb. Its routed month 0 is the plain mean of
#' the twelve months, and fresh joins the same rows.
#'
#' With `from = "fwapg"`, `pcic_routed` is read from fwapg's own routed table
#' (`pcic.discharge_monthly`), the run PCIC's hydromosaic made with PNWNAmet
#' forcing, `historical`, averaged over 1981-2010 (`model`, `scenario` and
#' `period` `PNWNAmet`, `historical`, `1981-2010`), with month 0 computed by
#' the same rule as the published one: the mean of the twelve months, `NA`
#' unless all twelve have flow. That table is loaded by the
#' NewGraphEnvironment fork of fwapg (`load/pcic_schema.sql`, `load/pcic.sql`,
#' then `load/pcic_run.sql` per run), not by upstream fwapg; a table without
#' the run's rows is an error. Scoring the table before it is published
#' (`scripts/pcic_routed_compare.R`) reads it this way.
#'
#' The balance's flow on a segment is the flow at the outlet of the fundamental
#' watershed polygon the Freshwater Atlas's lookup gives it, with one
#' exception. On 1.2 % of main-flow segments that polygon is on the segment's
#' own line but coded further down the river, nearly always with a larger
#' basin. There the flow is the polygon's depth of runoff over the segment's
#' own upstream area, the main-flow tree's that [wet_segment_traits()] gives.
#' `pcic_routed` is not adjusted there: the flow generated above each of PCIC's
#' outlets is shared out by the area at the polygon's outlet, so it is still
#' the flow at that outlet, except on a segment that holds one of PCIC's own.
#' In the published rows, though not here, `area_source` reads
#' `"mainflow_tree"` on the adjusted rows and `"polygon"` on every other, and
#' the `runoff_mm` and `coverage` of a `wet_balance` row are its polygon's,
#' adjusted or not.
#'
#' Reading parts with no `groups` reads the segment ID column of every part
#' (about half a minute for a few segments over HTTPS, and nearly the whole
#' 1.8 GB for many). The parts are sorted by watershed group, so naming the
#' groups that hold the segments keeps a read to seconds. Parts are read in
#' place, unlike [wet_db_load()], which checks each one's size and md5 first:
#' a read during a publish can mix two builds, so retry once it completes.
#'
#' @section Flow under an emissions pathway:
#' `scenario = "rcp45"` or `"rcp85"` reads another tree,
#' `discharge_scenario/fwa/v1/segment_monthly`: PCIC's gridded runoff from six
#' CMIP5 climate models, added up over the Fraser's segments, with source
#' `"pcic_gridded"`. A pathway holds four periods, `"1981-2010"`,
#' `"2011-2040"`, `"2041-2070"` and `"2070-2099"`, so `period` is needed. (The
#' year 2070 is in the last two.) `forcing` is one of the models, as PCIC spells
#' it (`"ACCESS1-0"`, `"CanESM2"`, `"CCSM4"`, `"CNRM-CM5"`, `"HadGEM2-ES"`,
#' `"MPI-ESM-LR"`); left out, the read is the default, `"ensemble"`, the six
#' models' median. Each month and the year have their own median, so the
#' ensemble's twelve months need not add up to its year.
#'
#' A change is one model's period less the same model's own 1981-2010, under the
#' same pathway, and the change to quote is the median of the six (the example
#' works one out). The ensemble's own two rows subtracted are not that number:
#' the middle model of one period need not be the middle model of the other.
#' Never take a change from the historical flows or from the other pathway. The
#' models have no glaciers, so change at glacier-fed sites lacks glacier
#' retreat, and six models with one run each give a range that is not a
#' probability. Segments off their watershed polygon's own line (side channels
#' among them) have no value, and there are no daily values.
#'
#' @param conn `NULL`, or a [DBI::DBIConnection-class] to Postgres: the
#'   database [wet_db_load()] wrote to for `from = "published"`, fwapg for
#'   `from = "fwapg"`.
#' @param segments `linear_feature_id`s. Repeats are read once.
#' @param source Any of `"pcic_routed"` (PCIC's routed flow placed on the
#'   FWA) and `"wet_balance"` (wet's open water balance), or `"pcic_gridded"`
#'   under an emissions pathway. Left out, every source the scenario and `from`
#'   hold: both of the first two for `"published"`, `"pcic_routed"` for
#'   `"fwapg"`, `"pcic_gridded"` for a pathway.
#' @param from `"published"` or `"fwapg"`, as described above.
#' @param scenario `"historical"`, or an emissions pathway, `"rcp45"` or
#'   `"rcp85"` (below). fwapg's run is `"historical"` only.
#' @param groups Optional watershed group codes that hold the segments. A
#'   segment outside them reads as missing.
#' @param catalog For parts read without `conn`: the output of
#'   [wet_catalog()], which is read when `NULL`: for a pathway,
#'   `wet_catalog(tree = "discharge_scenario")`.
#' @param period For a pathway, the period to read, e.g. `"2041-2070"`.
#' @param forcing For a pathway, the climate model to read, or `NULL` for the
#'   default, the models' median.
#' @return `data.frame(linear_feature_id, month, q_m3s, source, pick)`, ordered by
#'   source as given, segment as given and month. `pick` is logical: `TRUE`
#'   where the source is the segment's default (`pick` in the published
#'   product) and `FALSE` where it is not.
#'   A segment with no value for a source has all 13 rows, with `q_m3s` and
#'   `pick` `NA` (not `FALSE`: no row says nothing about the default), so
#'   missing coverage stays visible after a join. With `from = "fwapg"`, whose
#'   table has no `pick`, `pick` is `NA` on every row. A table loaded by
#'   [wet_db_load()] with `pick_only` holds the picked rows alone, so its
#'   other source reads as missing.
#' @seealso [wet_flow_window()] for flow over a date window;
#'   [wet_station_monthly()] for the gauge's side of a comparison.
#' @examples
#' \dontrun{
#' # Buck Creek at its mouth, where gauge 08EE013 sits, from the published
#' # parts over HTTPS (about 3 s)
#' q <- wet_segment_monthly(NULL, 17094080, groups = "BULK")
#' q[q$month == 0 & q$pick %in% TRUE, ]  # the default source's mean annual flow
#' reshape(q[q$month > 0, c("linear_feature_id", "month", "q_m3s", "source")],
#'         idvar = c("linear_feature_id", "month"), timevar = "source", direction = "wide")
#'
#' # the same from Postgres, after wet_db_load()
#' conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg")
#' wet_segment_monthly(conn, 17094080)
#'
#' # the change in mean annual flow by 2070-2099 under RCP 8.5 on one of the
#' # Fraser's segments, on the Stuart River: within each model, then the median
#' # of the six
#' trees <- wet_catalog(tree = "discharge_scenario")
#' models <- setdiff(unique(trees$forcing), "ensemble")
#' year <- function(model, period) {
#'   q <- wet_segment_monthly(NULL, 703126467, scenario = "rcp85", groups = "STUR",
#'                            catalog = trees, period = period, forcing = model)
#'   q$q_m3s[q$month == 0]
#' }
#' change <- sapply(models, function(m) year(m, "2070-2099") - year(m, "1981-2010"))
#' median(change)
#' }
#' @export
wet_segment_monthly <- function(conn, segments, source = c("pcic_routed", "wet_balance"),
                                from = c("published", "fwapg"), scenario = "historical",
                                groups = NULL, catalog = NULL, period = NULL, forcing = NULL) {
  from <- match.arg(from)
  if (missing(source)) source <- NULL
  dataset <- wet_scenario_dataset(scenario)
  if (from == "fwapg") {
    # fwapg's table holds no pathway, and its reader says so, whichever of a pathway's runs was asked for
    if (wet_scenario_is(dataset)) period <- forcing <- NULL
    dataset <- "discharge/fwa/v1/segment_monthly"
  }
  wet_segment_read(conn, dataset, segments, source, from, scenario, groups, catalog, period, forcing)
}

# The tree of flow under an emissions pathway (#398): its ID, address, pathways and
# periods, and the forcing a read that names none gets, whose rows are the default.
wet_scenario_id <- "discharge_scenario/fwa/v1"
wet_scenario_catalog_url <- "https://fresh-bc.s3.us-west-2.amazonaws.com/discharge_scenario/fwa/v1/manifest.json"
wet_scenario_names <- c("rcp45", "rcp85")
wet_scenario_periods <- c("1981-2010", "2011-2040", "2041-2070", "2070-2099")
wet_scenario_forcing <- "ensemble"

# The monthly dataset a scenario lives in. One neither tree knows goes to the
# historical tree's, where the store's own error names it.
wet_scenario_dataset <- function(scenario) {
  tree <- if (is.character(scenario) && length(scenario) == 1L && scenario %in% wet_scenario_names) {
    wet_scenario_id
  } else {
    "discharge/fwa/v1"
  }
  paste(tree, "segment_monthly", sep = "/")
}
wet_scenario_is <- function(dataset) startsWith(dataset, paste0(wet_scenario_id, "/"))

# Where each source's values are, by store: a published dataset ID or a
# database table, what loads it (for the error when it is missing), and for a
# table that holds several runs, the run read (model, scenario, period; NA
# where the store has no runs). The one place a source is mapped to a table
# and a run.
wet_segment_sources <- function(dataset) {
  scenario_tree <- wet_scenario_is(dataset)
  out <- data.frame(
    from = "published", source = if (scenario_tree) "pcic_gridded" else c("pcic_routed", "wet_balance"),
    location = dataset,
    origin = "wet's published product (wet_catalog(), loaded into Postgres by wet_db_load())",
    model = NA_character_, scenario = NA_character_, period = NA_character_
  )
  if (wet_timebase(dataset)$col == "month" && !scenario_tree) {
    out <- rbind(out, data.frame(
      from = "fwapg", source = "pcic_routed", location = "pcic.discharge_monthly",
      origin = paste("the NewGraphEnvironment fork of fwapg (its newgraph branch, NewGraphEnvironment/fwapg#25):",
                     "load/pcic_schema.sql, load/pcic.sql, then load/pcic_run.sql for each run;",
                     "upstream fwapg does not load it"),
      model = "PNWNAmet", scenario = "historical", period = "1981-2010"
    ))
  }
  out
}

# The time column a dataset's timebase gives, and its values. The catchment
# traits (`segment_traits`) have none: `col` is NA (#274).
wet_timebase <- function(dataset) {
  tb <- sub("^.*_", "", wet_dataset_table(dataset)[["table"]])
  if (identical(sub("^.*/", "", dataset), "segment_traits")) return(list(col = NA_character_, values = NULL))
  switch(tb,
         monthly = list(col = "month", values = 0:12),
         daily = list(col = "doy", values = 1:365),
         stop("no reader for the ", tb, " timebase of ", dataset, call. = FALSE))
}

# The reader behind wet_segment_monthly(): one dataset ID, any store. Returns
# every source x segment x time value, NA where there is none. A dataset of the
# scenario tree holds several periods and forcings, and a read takes one of each.
wet_segment_read <- function(conn, dataset, segments, source, from, scenario, groups, catalog,
                             period = NULL, forcing = NULL) {
  if (!is.numeric(segments) || anyNA(segments) || any(segments != round(segments))) {
    stop("`segments` must be whole-number linear_feature_ids, none NA", call. = FALSE)
  }
  ids <- unique(as.integer(segments))
  stopifnot(is.character(scenario), length(scenario) == 1L, !is.na(scenario))
  if (!is.null(groups) && (!is.character(groups) || !length(groups) || anyNA(groups))) {
    stop("`groups` must be NULL or watershed group codes, none NA", call. = FALSE)
  }
  if (from == "fwapg" && is.null(conn)) stop("from = \"fwapg\" needs `conn`, a connection to fwapg", call. = FALSE)
  tb <- wet_timebase(dataset)
  # a daily part holds one watershed group, and segment IDs do not sort by
  # group, so without groups a read of the parts would fetch all of them
  if (tb$col == "doy" && is.null(conn) && from == "published" && is.null(groups)) {
    stop("reading ", dataset, " from its parts needs `groups`, the watershed groups that hold the segments",
         call. = FALSE)
  }
  one <- wet_segment_run(dataset, scenario, period, forcing)
  lk <- wet_segment_sources(dataset)
  lk <- lk[lk$from == from, , drop = FALSE]
  if (is.null(source)) source <- lk$source
  if (!is.character(source) || !length(source) || anyNA(source) || anyDuplicated(source) ||
        !all(source %in% lk$source)) {
    stop("`source` must be some of ", paste(lk$source, collapse = ", "), " for from = \"", from, "\"; got ",
         paste(source, collapse = ", "), call. = FALSE)
  }

  grid <- expand.grid(t = tb$values, linear_feature_id = ids, source = source, stringsAsFactors = FALSE,
                      KEEP.OUT.ATTRS = FALSE)
  grid <- grid[c("linear_feature_id", "t", "source")]
  names(grid)[2] <- tb$col
  if (!length(ids)) {
    return(cbind(grid[c("linear_feature_id", tb$col)], q_m3s = numeric(), grid["source"], pick = logical()))
  }

  got <- if (from == "fwapg") {
    wet_segment_fwapg(conn, lk[match(source, lk$source), , drop = FALSE], ids, scenario, groups)
  } else if (is.null(conn)) {
    wet_segment_parts(dataset, ids, source, scenario, groups, catalog, one)
  } else {
    wet_segment_pg(conn, dataset, ids, source, scenario, groups, one)
  }
  got$linear_feature_id <- as.integer(got$linear_feature_id)
  got[[tb$col]] <- as.integer(got[[tb$col]])
  if (!all(got[[tb$col]] %in% tb$values)) stop(dataset, " has a ", tb$col, " outside its timebase", call. = FALSE)
  key <- function(d) paste(d$source, d$linear_feature_id, d[[tb$col]])
  k <- key(got)
  if (anyDuplicated(k)) {
    d <- got[duplicated(k), ][1, ]
    stop(dataset, " has more than one row for source ", d$source, ", segment ", d$linear_feature_id, ", ",
         tb$col, " ", d[[tb$col]], " in scenario ", scenario, call. = FALSE)
  }
  # a read that named no forcing says its rows are the default: hold them to it
  if (!is.null(one) && is.null(forcing) && !all(got$pick %in% TRUE)) {
    stop(dataset, " ", scenario, " ", one$period, ": a row of ", one$forcing, " is not the default", call. = FALSE)
  }
  grid$q_m3s <- as.numeric(got$q_m3s[match(key(grid), k)])
  grid$pick <- as.logical(got$pick[match(key(grid), k)])
  out <- grid[c("linear_feature_id", tb$col, "q_m3s", "source", "pick")]
  rownames(out) <- NULL
  out
}

# The one period and forcing a read of the scenario tree takes, list(period,
# forcing), or NULL for a dataset that has neither to choose.
wet_segment_run <- function(dataset, scenario, period, forcing) {
  if (!wet_scenario_is(dataset)) {
    if (!is.null(period) || !is.null(forcing)) {
      stop("`period` and `forcing` choose among a pathway's (", paste(wet_scenario_names, collapse = ", "),
           "): scenario ", scenario, " takes neither", call. = FALSE)
    }
    return(NULL)
  }
  if (!is.character(period) || length(period) != 1L || !period %in% wet_scenario_periods) {
    stop("scenario ", scenario, " needs `period`, one of ", paste(wet_scenario_periods, collapse = ", "),
         if (!is.null(period)) paste0("; got ", paste(format(period), collapse = ", ")), call. = FALSE)
  }
  if (!is.null(forcing) && (!is.character(forcing) || length(forcing) != 1L || is.na(forcing))) {
    stop("`forcing` must be NULL or one climate model", call. = FALSE)
  }
  list(period = period, forcing = forcing %||% wet_scenario_forcing)
}

# The call that loads what a read did not find
wet_load_call <- function(dataset, scenario = NULL) {
  paste0("wet_db_load(conn, wet_catalog(", if (wet_scenario_is(dataset)) "tree = \"discharge_scenario\"", "), \"",
         dataset, "\"", if (!is.null(scenario)) paste0(", scenario = \"", scenario, "\""), ")")
}

wet_sql_in <- function(conn, x) {
  if (is.character(x)) paste(DBI::dbQuoteString(conn, x), collapse = ", ") else paste(x, collapse = ", ")
}

# the optional watershed-group filter, every table and part carrying the column
wet_sql_groups <- function(conn, groups) {
  if (is.null(groups)) "" else sprintf(" AND watershed_group_code IN (%s)", wet_sql_in(conn, groups))
}

# The filter on one run of a table keyed by run (wet_segment_sources()).
wet_sql_run <- function(conn, lk) {
  sprintf("(model, scenario, period) = (%s)", wet_sql_in(conn, c(lk$model, lk$scenario, lk$period)))
}

# The published dataset from the Postgres table wet_db_load() writes. `one` is
# wet_segment_run()'s.
# The filter of the last load of this scenario, or NA for a whole one: from the
# record of loads, which keeps every scenario's. Where the record is missing or
# may not be read, the table's comment answers, for the one scenario it names:
# of another the answer is NA with the attribute `unknown`.
wet_load_subset <- function(conn, dataset, scenario) {
  tbl <- wet_dataset_table(dataset)
  quoted <- function(table) {
    as.character(DBI::dbQuoteIdentifier(conn, DBI::Id(schema = tbl[["schema"]], table = table)))
  }
  log <- quoted("wet_load")
  can_read <- DBI::dbGetQuery(conn, "SELECT has_table_privilege(to_regclass($1), 'SELECT') AS ok",
                              params = list(log))$ok
  if (isTRUE(can_read)) {
    x <- DBI::dbGetQuery(conn, paste("SELECT DISTINCT subset FROM", log, "WHERE dataset = $1 AND scenario = $2"),
                         params = list(dataset, scenario))$subset
    if (length(x)) return(x[1])
  }
  comment <- DBI::dbGetQuery(conn, "SELECT obj_description(to_regclass($1), 'pg_class') AS c",
                             params = list(quoted(tbl[["table"]])))$c
  if (!length(comment) || is.na(comment)) return(NA_character_)
  if (grepl(" last loaded from ", comment, fixed = TRUE) &&
        !grepl(paste0(", scenario ", scenario, " last loaded from "), comment, fixed = TRUE)) {
    return(structure(NA_character_, unknown = TRUE))
  }
  if (!grepl("; subset ", comment, fixed = TRUE)) return(NA_character_)
  sub("^.*; subset ", "", comment)
}

wet_segment_pg <- function(conn, dataset, ids, source, scenario, groups, one = NULL) {
  tbl <- wet_dataset_table(dataset)
  name <- paste(tbl, collapse = ".")
  id <- DBI::Id(schema = tbl[["schema"]], table = tbl[["table"]])
  if (!DBI::dbExistsTable(conn, id)) {
    stop(name, " does not exist: load it with ", wet_load_call(dataset, if (!is.null(one)) scenario), call. = FALSE)
  }
  qid <- DBI::dbQuoteIdentifier(conn, id)
  subset <- wet_load_subset(conn, dataset, scenario)
  if (!is.na(subset)) {
    warning(name, " was loaded as a subset (", subset, "): a row outside it reads as missing", call. = FALSE)
  }
  # an unloaded scenario or source would read as every segment missing. The
  # loaded sources come from a walk of the key's distinct (forcing, source)
  # pairs, one index seek each: a DISTINCT, or an EXISTS whose source sits
  # behind another's rows in the table, would scan the table
  have <- DBI::dbGetQuery(conn, sprintf(
    "WITH RECURSIVE p AS (
       (SELECT forcing, source FROM %1$s WHERE scenario = %2$s ORDER BY forcing, source LIMIT 1)
       UNION ALL
       SELECT n.forcing, n.source FROM p, LATERAL (
         SELECT t.forcing, t.source FROM %1$s t
         WHERE t.scenario = %2$s AND (t.forcing, t.source) > (p.forcing, p.source)
         ORDER BY t.forcing, t.source LIMIT 1) n
     ) SELECT forcing, source FROM p WHERE forcing IS NOT NULL",
    qid, DBI::dbQuoteString(conn, scenario)
  ))
  absent <- setdiff(source, if (is.null(one)) have$source else have$source[have$forcing == one$forcing])
  # a table loaded for some watershed groups may hold no row of a source
  # there (no routed segment in the Liard): those read as missing, as the
  # warning above says. A subset of months, days or picks holds every source.
  # One of forcings does not, and in the scenario tree every model has the same
  # segments, so there a forcing with no rows is one that was not loaded
  by_groups <- is.null(one) && grepl("watershed_group_code IN", subset) && !grepl("forcing IN", subset)
  if (length(absent) && !by_groups) {
    stop(name, " has no rows for scenario ", scenario, if (!is.null(one)) paste0(", forcing ", one$forcing),
         ", source ", paste(absent, collapse = ", "), ": load it with ", wet_load_call(dataset, scenario),
         if (!is.null(one)) paste0("; it has forcing ", paste(unique(have$forcing), collapse = ", ")),
         call. = FALSE)
  }
  if (isTRUE(attr(subset, "unknown"))) {
    warning(name, " does not say what was loaded for scenario ", scenario, " (its comment names another, loaded ",
            "after it): a row that was not loaded reads as missing", call. = FALSE)
  }
  if (!"pick" %in% DBI::dbListFields(conn, id)) {
    stop(name, " has no `pick` column: reload it with ", wet_load_call(dataset, if (!is.null(one)) scenario),
         call. = FALSE)
  }
  sql <- sprintf(
    "SELECT linear_feature_id, %s, q_m3s, source, pick FROM %s
     WHERE scenario = %s AND source IN (%s) AND linear_feature_id IN (%s)%s%s",
    wet_timebase(dataset)$col, qid, DBI::dbQuoteString(conn, scenario), wet_sql_in(conn, source),
    wet_sql_in(conn, ids), wet_sql_groups(conn, groups),
    if (is.null(one)) "" else sprintf(" AND forcing = %s AND period = %s", DBI::dbQuoteString(conn, one$forcing),
                                      DBI::dbQuoteString(conn, one$period))
  )
  DBI::dbGetQuery(conn, sql)
}

# The published dataset straight from its parquet parts. `one` is
# wet_segment_run()'s: the parts of its forcing alone are opened.
wet_segment_parts <- function(dataset, ids, source, scenario, groups, catalog, one = NULL) {
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("install duckdb to read the parquet parts, or pass `conn` after wet_db_load()", call. = FALSE)
  }
  if (is.null(catalog)) catalog <- if (is.null(one)) wet_catalog() else wet_catalog(tree = "discharge_scenario")
  # by the dataset, not the catalogue's `id`: base subset() drops its attributes
  if (!is.null(one) && nrow(catalog) && !dataset %in% catalog$dataset) {
    stop("scenario ", scenario, " is in the tree ", wet_scenario_id, ", and the catalog is ",
         attr(catalog, "id") %||% paste("of", paste(unique(catalog$dataset), collapse = ", ")),
         ": give wet_catalog(tree = \"discharge_scenario\")", call. = FALSE)
  }
  parts <- catalog[catalog$dataset == dataset & catalog$scenario == scenario, , drop = FALSE]
  if (!nrow(parts)) {
    stop("the catalog has no parts for ", dataset, " ", scenario, "; it has: ",
         paste(unique(paste(catalog$dataset, catalog$scenario)), collapse = "; "), call. = FALSE)
  }
  if (!is.null(one)) {
    if (!one$forcing %in% parts$forcing) {
      stop("the catalog has no ", dataset, " ", scenario, " parts for forcing ", one$forcing, "; it has ",
           paste(unique(parts$forcing), collapse = ", "), call. = FALSE)
    }
    parts <- parts[parts$forcing == one$forcing, , drop = FALSE]
  }
  absent <- setdiff(source, parts$source)
  if (length(absent)) {
    stop("the catalog has no ", dataset, " ", scenario, " parts for source ", paste(absent, collapse = ", "),
         call. = FALSE)
  }
  parts <- wet_parts_groups(parts, groups)
  col <- wet_timebase(dataset)$col
  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  if (any(grepl("^https?://", parts$href))) DBI::dbExecute(duck, "INSTALL httpfs; LOAD httpfs;")
  out <- lapply(source, function(s) {
    href <- parts$href[parts$source == s]
    # a source whose groups hold no part has no rows there
    if (!length(href)) {
      return(stats::setNames(data.frame(integer(), integer(), numeric(), character(), logical()),
                             c("linear_feature_id", col, "q_m3s", "source", "pick")))
    }
    # the keys come from the catalog, as in wet_db_load()
    sql <- sprintf(
      "SELECT linear_feature_id, %s, q_m3s, pick FROM read_parquet([%s], hive_partitioning = false)
       WHERE linear_feature_id IN (%s)%s%s",
      col, wet_sql_in(duck, href), wet_sql_in(duck, ids), wet_sql_groups(duck, groups),
      if (is.null(one)) "" else sprintf(" AND period = %s", DBI::dbQuoteString(duck, one$period))
    )
    d <- DBI::dbGetQuery(duck, sql)
    if (nrow(d)) d$source <- s else d$source <- character()
    d
  })
  do.call(rbind, out)
}

# The parts that can hold `groups`: a part keyed by watershed group (a daily
# dataset's) only where its group is named; a part keyed by drainage code
# holds many groups, so all of those.
wet_parts_groups <- function(parts, groups) {
  by_group <- grepl("^[A-Z]{4}$", parts$code)
  if (is.null(groups)) return(parts)
  parts[!by_group | parts$code %in% groups, , drop = FALSE]
}

# pcic_routed from fwapg's routed table, the run wet_segment_sources() names,
# month 0 by the published rule. `lk` is that lookup's row for the source.
wet_segment_fwapg <- function(conn, lk, ids, scenario, groups) {
  stopifnot(nrow(lk) == 1L)
  if (scenario != lk$scenario) {
    stop("fwapg's routed run is the ", lk$scenario, " scenario only, not ", scenario, call. = FALSE)
  }
  there <- DBI::dbGetQuery(conn, "SELECT to_regclass($1) IS NOT NULL AS ok", params = list(lk$location))$ok
  if (!isTRUE(there)) stop(lk$location, " does not exist: it is loaded by ", lk$origin, call. = FALSE)
  run <- wet_sql_run(conn, lk)
  # a run never loaded would read as every segment missing; the run is the
  # primary key's prefix, so this is one index seek
  have <- DBI::dbGetQuery(conn, sprintf("SELECT EXISTS (SELECT 1 FROM %s WHERE %s) AS ok", lk$location, run))$ok
  if (!isTRUE(have)) {
    stop(lk$location, " has no rows for the run ", paste(lk$model, lk$scenario, lk$period),
         ": load it with fwapg's load/pcic_run.sql (", lk$origin, ")", call. = FALSE)
  }
  sql <- sprintf(
    "SELECT linear_feature_id::int AS linear_feature_id, month::int AS month, q_m3s FROM %s
     WHERE %s AND linear_feature_id IN (%s) AND month BETWEEN 1 AND 12%s
     ORDER BY 1, 2",
    lk$location, run, wet_sql_in(conn, ids), wet_sql_groups(conn, groups)
  )
  d <- DBI::dbGetQuery(conn, sql)
  d <- rbind(d, wet_segment_annual(d))
  d$source <- rep("pcic_routed", nrow(d))
  # fwapg's table has no pick: the pick is wet's rule, not fwapg's
  d$pick <- rep(NA, nrow(d))
  d
}

# Month 0 as the published product defines it: the plain mean of months 1-12,
# NA unless all twelve have flow. The mean adds the months in the order given,
# so callers pass them in month order, as scripts/segment_output.R sums them.
wet_segment_annual <- function(d) {
  d <- d[d$month %in% 1:12, , drop = FALSE]
  ids <- unique(d$linear_feature_id)
  by_id <- split(d$q_m3s, factor(d$linear_feature_id, levels = ids))
  q <- vapply(by_id, function(v) if (length(v) == 12L && !anyNA(v)) mean(v) else NA_real_, 0, USE.NAMES = FALSE)
  data.frame(linear_feature_id = ids, month = rep(0L, length(ids)), q_m3s = q)
}
