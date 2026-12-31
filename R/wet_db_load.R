#' Load one scenario of a published dataset into Postgres
#'
#' Fetches the parts of one dataset and scenario listed by [wet_catalog()],
#' checks each against the manifest's size and md5, and writes them to the
#' Postgres table the dataset ID names: `discharge/fwa/v1/segment_monthly`
#' becomes `discharge.fwa_v1_segment_monthly`, and the catchment traits,
#' `catchment/fwa/v1/segment_traits`, become `catchment.fwa_v1_segment_traits`.
#' The scenario's rows already in the table are replaced, in one transaction,
#' so a reload never duplicates and a failed load leaves the table as it was.
#'
#' A load with `months`, `doys`, `groups`, `forcing` or `pick_only` set still replaces
#' the whole scenario, so it leaves only that subset for every reader of the
#' table; `<schema>.wet_load` records it. A load of the catchment traits with
#' `groups` holds only those groups. The daily dataset
#' (`discharge/fwa/v1/segment_daily`, about 2.9 billion rows) is meant to be
#' loaded for the groups a job needs: its parts hold one watershed group each,
#' and only the named groups' parts are fetched; the catchment traits' parts
#' do too.
#'
#' The table holds the files' columns plus `scenario`, `forcing` and
#' `source`. Where the dataset has `pick`, the load is refused unless each
#' feature and month (or day) has at most one picked row in the scenario, or,
#' in the scenario tree, whose pathways hold several periods, in the scenario
#' and period. On
#' the first load it is created with a primary key on
#' `(scenario, forcing, source, <id>, <month or doy>, period)`, or on
#' `(scenario, forcing, source, linear_feature_id)` for the catchment traits,
#' which have no time column. A table loaded before a column was added to the
#' dataset is refused and left as it is: drop it and load again. `<id>` is `linear_feature_id` for a segment
#' dataset and `watershed_feature_id` for a watershed one. It also gets an
#' index on the feature ID and, where a monthly dataset has `pick`, a partial
#' index on `(scenario, <id>)` for the annual default, which fresh's join
#' reads. fresh then joins the default annual flow per segment with
#' `frs_col_join(from = "(select linear_feature_id, q_m3s as mad_m3s from
#' discharge.fwa_v1_segment_monthly where scenario = 'historical' and
#' month = 0 and pick)")`.
#'
#' @section Flow under an emissions pathway:
#' The parts of `discharge_scenario/fwa/v1/segment_monthly`
#' (`wet_catalog(tree = "discharge_scenario")`) are one per climate model and
#' one for their median, the default, each with four periods. A pathway loaded
#' whole is about 364 million rows; `forcing = "ensemble"` fetches and loads the
#' default's part alone, about 52 million. A join for the annual default needs
#' the period too, or it gives four rows a segment:
#' `where scenario = 'rcp85' and period = '2041-2070' and month = 0 and pick`.
#'
#' @section Which parts a table holds:
#' Each load also writes one row per part it loaded to `<schema>.wet_load`
#' (`discharge.wet_load`, `catchment.wet_load`), replacing the dataset and scenario's rows in the
#' same transaction as the data: `dataset`, `scenario`, `key`, `md5`, `rows`,
#' `subset` (the filter of a partial load, `NULL` for a full one), `manifest`,
#' `built` and `wet_commit` (the build the parts came from), `recipe_id` (its
#' receipt's, where the manifest names one) and `loaded_at`. Unlike the table
#' comment, which names only the scenario loaded last, it keeps every
#' dataset and scenario's load, so a consumer reading the historical rows can
#' key on the historical load: `select key, md5 from discharge.wet_load where
#' dataset = 'discharge/fwa/v1/segment_monthly' and scenario = 'historical'`.
#'
#' @param conn A [DBI::DBIConnection-class] to Postgres (RPostgres).
#' @param catalog The parts, from [wet_catalog()].
#' @param dataset Dataset ID, e.g. `"discharge/fwa/v1/segment_monthly"` or
#'   `"catchment/fwa/v1/segment_traits"`.
#' @param scenario Scenario to load, e.g. `"historical"`.
#' @param months Months to keep, from `0` (annual) to `12`, for a monthly
#'   dataset. Ignored for a dataset with no time column.
#' @param doys Days of the common year to keep, `1` to `365`, for a daily
#'   dataset. Ignored for a dataset with no time column.
#' @param groups `NULL`, or the watershed group codes to keep.
#' @param pick_only Keep only the default source's rows (`pick`), about half
#'   the segment table. Datasets without `pick` refuse it.
#' @param forcing `NULL`, or the forcings to load, e.g. `"ensemble"`: only
#'   their parts are fetched.
#' @param cache_dir Where fetched parts are kept between loads. A cached part
#'   is reused only while its md5 matches the manifest.
#' @return Invisibly, `data.frame(key, rows)`: the rows loaded from each part.
#' @seealso [wet_catalog()]
#' @examples
#' \dontrun{
#' conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg")
#' wet_db_load(conn, wet_catalog())
#' DBI::dbGetQuery(conn, "
#'   select linear_feature_id, q_m3s as mad_m3s
#'   from discharge.fwa_v1_segment_monthly
#'   where scenario = 'historical' and month = 0 and pick
#'   limit 5")
#' # the catchment traits of two watershed groups
#' traits <- wet_catalog(tree = "catchment")
#' wet_db_load(conn, traits, "catchment/fwa/v1/segment_traits", groups = c("BULK", "MORR"))
#' }
#' @export
wet_db_load <- function(conn, catalog, dataset = "discharge/fwa/v1/segment_monthly",
                        scenario = "historical", months = 0:12, pick_only = FALSE,
                        cache_dir = tools::R_user_dir("wet", "cache"), doys = 1:365, groups = NULL,
                        forcing = NULL) {
  if (!requireNamespace("duckdb", quietly = TRUE)) {
    stop("install duckdb to read the parquet parts", call. = FALSE)
  }
  stopifnot(is.character(dataset), length(dataset) == 1L, is.character(scenario), length(scenario) == 1L,
            is.numeric(months), length(months) > 0L, all(months %in% 0:12), !anyNA(months),
            is.numeric(doys), length(doys) > 0L, all(doys %in% 1:365), !anyNA(doys),
            isTRUE(pick_only) || isFALSE(pick_only),
            is.null(groups) || (is.character(groups) && length(groups) > 0L && !anyNA(groups)),
            is.null(forcing) || (is.character(forcing) && length(forcing) > 0L && !anyNA(forcing)))
  tbl <- wet_dataset_table(dataset)
  # the air temperature tree is read by wet_air_daily(), not loaded (#216): its cell_daily
  # would otherwise be read as a day-of-year table and fail after the download
  if (startsWith(dataset, paste0(wet_air_id, "/"))) {
    stop("wet_db_load() does not load the air temperature tree; read ", dataset, " with wet_air_daily()",
         call. = FALSE)
  }
  tb <- wet_timebase(dataset)
  id_col <- wet_dataset_id_col(dataset)
  # a dataset with no time column ignores months and doys
  keep <- if (is.na(tb$col)) NULL else if (tb$col == "month") months else doys
  parts <- catalog[catalog$dataset == dataset & catalog$scenario == scenario, , drop = FALSE]
  if (!nrow(parts)) {
    have <- unique(paste(catalog$dataset, catalog$scenario))
    stop("the catalog has no parts for ", dataset, " ", scenario, "; it has: ",
         paste(have, collapse = "; "), call. = FALSE)
  }
  # only the named forcings' parts, and those that can hold the groups, are fetched
  if (!is.null(forcing)) {
    absent <- setdiff(forcing, parts$forcing)
    if (length(absent)) {
      stop("the catalog has no ", dataset, " ", scenario, " parts for forcing ", paste(absent, collapse = ", "),
           "; it has ", paste(unique(parts$forcing), collapse = ", "), call. = FALSE)
    }
    # every forcing named is the whole scenario, so it is not recorded as a subset
    all_named <- setequal(forcing, parts$forcing)
    parts <- parts[parts$forcing %in% forcing, , drop = FALSE]
    if (all_named) forcing <- NULL
  }
  parts <- wet_parts_groups(parts, groups)
  if (!nrow(parts)) {
    stop("the catalog has no ", dataset, " ", scenario, " parts for groups ", paste(groups, collapse = ", "),
         call. = FALSE)
  }
  paths <- vapply(seq_len(nrow(parts)), function(i) wet_part_fetch(parts[i, ], cache_dir), "")

  duck <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(duck, shutdown = TRUE), add = TRUE)
  # the keys come from the catalog: duckdb would otherwise read them out of a
  # local path that is laid out as the tree
  cols <- DBI::dbGetQuery(duck, "SELECT * FROM read_parquet(?, hive_partitioning = false) LIMIT 0",
                          params = list(paths[1]))
  if (pick_only && !"pick" %in% names(cols)) stop(dataset, " has no `pick` column", call. = FALSE)
  if (!id_col %in% names(cols)) stop(dataset, ": the parts have no ", id_col, " column", call. = FALSE)
  template <- cbind(data.frame(scenario = character(), forcing = character(), source = character()), cols)

  # the time term stays in for a timed dataset whatever `keep` is, so a
  # group-only load records the subset it always has
  where <- paste(c(
    if (!is.na(tb$col)) sprintf("%s IN (%s)", tb$col, paste(as.integer(keep), collapse = ", ")),
    if (pick_only) "pick",
    if (!is.null(groups)) sprintf("watershed_group_code IN (%s)",
                                  paste0("'", gsub("'", "''", groups), "'", collapse = ", "))
  ), collapse = " AND ")
  id <- DBI::Id(schema = tbl[["schema"]], table = tbl[["table"]])
  qid <- DBI::dbQuoteIdentifier(conn, id)
  loaded <- DBI::dbWithTransaction(conn, {
    DBI::dbExecute(conn, paste("CREATE SCHEMA IF NOT EXISTS", DBI::dbQuoteIdentifier(conn, tbl[["schema"]])))
    created <- !DBI::dbExistsTable(conn, id)
    if (created) {
      DBI::dbCreateTable(conn, id, template)
    } else {
      have <- DBI::dbListFields(conn, id)
      if (!setequal(have, names(template))) {
        stop(paste(tbl, collapse = "."), " has columns ", paste(have, collapse = ", "),
             ", but the parts give ", paste(names(template), collapse = ", "),
             ": it was loaded from parts with other columns; drop the table and load again (a column added",
             " within a version changes the table, and another version has its own)", call. = FALSE)
      }
    }
    DBI::dbExecute(conn, paste("DELETE FROM", qid, "WHERE scenario = $1"), params = list(scenario))
    n <- numeric(nrow(parts))
    for (i in seq_len(nrow(parts))) {
      res <- DBI::dbSendQuery(duck, paste0("SELECT * FROM read_parquet(?, hive_partitioning = false)",
                                           if (nzchar(where)) paste0(" WHERE ", where)),
                              params = list(paths[i]))
      while (!DBI::dbHasCompleted(res)) {
        chunk <- DBI::dbFetch(res, n = 1e6)
        if (!nrow(chunk)) next
        chunk <- cbind(data.frame(scenario = scenario, forcing = parts$forcing[i], source = parts$source[i]),
                       chunk)
        DBI::dbAppendTable(conn, id, chunk[names(template)])
        n[i] <- n[i] + nrow(chunk)
      }
      DBI::dbClearResult(res)
    }
    # recorded before the checks, so a refused load rolls the record back with the rows
    # `forcing` chose parts, not rows, so it is not in `where`
    limits <- c(if (pick_only || !setequal(keep, tb$values) || !is.null(groups)) where,
                if (!is.null(forcing)) sprintf("forcing IN (%s)", paste0("'", gsub("'", "''", forcing), "'",
                                                                         collapse = ", ")))
    subset <- if (length(limits)) paste(limits, collapse = " AND ") else NA_character_
    wet_load_record(conn, tbl[["schema"]], dataset, scenario, parts, n, subset, catalog)
    got <- DBI::dbGetQuery(conn, paste("SELECT count(*)::float8 AS n FROM", qid, "WHERE scenario = $1"),
                           params = list(scenario))$n
    if (got != sum(n)) stop("loaded ", got, " rows but read ", sum(n), call. = FALSE)
    # a selected part is no proof a named group is in it (a drainage part holds
    # many groups): every named group must have loaded rows, or the load is
    # refused and the scenario's old rows stay
    if (!is.null(groups)) {
      have_g <- DBI::dbGetQuery(conn, paste("SELECT DISTINCT watershed_group_code AS g FROM", qid, "WHERE scenario = $1"),
                                params = list(scenario))$g
      if (length(setdiff(groups, have_g))) {
        stop("the parts hold no ", dataset, " ", scenario, " rows for groups ",
             paste(setdiff(groups, have_g), collapse = ", "), call. = FALSE)
      }
    }
    if ("pick" %in% names(cols)) {
      # the default is one source per feature and month (or day) within a scenario, and within a
      # period too in the scenario tree. By the tree and not for every load: two sources of different
      # periods must not both be the default in the historical one
      by_period <- identical(attr(catalog, "id"), wet_scenario_id) || wet_scenario_is(dataset)
      sql_dup <- sprintf(
        "SELECT %s AS id, %s AS t, %s AS p FROM %s WHERE scenario = $1 AND pick GROUP BY 1, 2%s
         HAVING count(*) > 1 LIMIT 1",
        DBI::dbQuoteIdentifier(conn, id_col), tb$col, if (by_period) "period" else "NULL::text", qid,
        if (by_period) ", 3" else ""
      )
      dup <- DBI::dbGetQuery(conn, sql_dup, params = list(scenario))
      if (nrow(dup)) {
        stop(id_col, " ", dup$id, " ", tb$col, " ", dup$t, if (by_period) paste0(" of ", dup$p),
             " has more than one picked row", call. = FALSE)
      }
    }
    if (created) {
      key_cols <- c("scenario", "forcing", "source", id_col, if (!is.na(tb$col)) c(tb$col, "period"))
      DBI::dbExecute(conn, sprintf("ALTER TABLE %s ADD PRIMARY KEY (%s)", qid,
                                   paste(DBI::dbQuoteIdentifier(conn, key_cols), collapse = ", ")))
      DBI::dbExecute(conn, sprintf("CREATE INDEX ON %s (%s)", qid, DBI::dbQuoteIdentifier(conn, id_col)))
      # fresh's join reads the annual default per feature: without this it
      # scans every row (measured 197 s against 6.7 s on the province table)
      if ("pick" %in% names(cols) && tb$col == "month") {
        DBI::dbExecute(conn, sprintf("CREATE INDEX ON %s (scenario, %s) WHERE month = 0 AND pick", qid,
                                     DBI::dbQuoteIdentifier(conn, id_col)))
      }
    }
    DBI::dbExecute(conn, paste("ANALYZE", qid))
    DBI::dbExecute(conn, sprintf(
      "COMMENT ON TABLE %s IS %s", qid,
      DBI::dbQuoteLiteral(conn, sprintf(
        "wet_db_load(): %s, scenario %s last loaded from %s (built %s, wet %s)%s",
        dataset, scenario, attr(catalog, "manifest") %||% "?", attr(catalog, "built") %||% "?",
        attr(catalog, "provenance")$wet_commit %||% "?",
        if (is.na(subset)) "" else paste0("; subset ", subset)
      ))
    ))
    data.frame(key = parts$key, rows = n, stringsAsFactors = FALSE)
  })
  invisible(loaded)
}

`%||%` <- function(x, y) if (is.null(x)) y else x

# The load table: one row per part a load holds, keyed on dataset, scenario
# and key, beside the data in the dataset's schema (#88). Its columns take the
# receipt's names (crate#43): key and md5 are the parts, manifest, built and
# wet_commit name the build, recipe_id is its receipt's, loaded_at is context.
cols_load <- c(
  dataset = "text NOT NULL",
  scenario = "text NOT NULL",
  key = "text NOT NULL",
  md5 = "text NOT NULL",
  rows = "double precision NOT NULL",
  subset = "text",
  manifest = "text",
  built = "timestamptz",
  wet_commit = "text",
  recipe_id = "text",
  loaded_at = "timestamptz NOT NULL"
)

# Replace (dataset, scenario)'s rows of the load table with these parts, in the
# caller's transaction, so the record and the data move together.
wet_load_record <- function(conn, schema, dataset, scenario, parts, rows, subset, catalog) {
  id <- DBI::Id(schema = schema, table = "wet_load")
  qid <- DBI::dbQuoteIdentifier(conn, id)
  qcols <- DBI::dbQuoteIdentifier(conn, names(cols_load))
  DBI::dbExecute(conn, sprintf("CREATE TABLE IF NOT EXISTS %s (%s, PRIMARY KEY (dataset, scenario, key))", qid,
                               paste(qcols, cols_load, collapse = ", ")))
  have <- DBI::dbListFields(conn, id)
  if (!setequal(have, names(cols_load))) {
    stop(schema, ".wet_load has columns ", paste(have, collapse = ", "), ", not ",
         paste(names(cols_load), collapse = ", "), call. = FALSE)
  }
  DBI::dbExecute(conn, paste("DELETE FROM", qid, "WHERE dataset = $1 AND scenario = $2"),
                 params = list(dataset, scenario))
  built <- attr(catalog, "built")
  built <- if (is.null(built)) as.POSIXct(NA) else as.POSIXct(built, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  rec <- data.frame(
    dataset = dataset, scenario = scenario, key = parts$key, md5 = parts$md5, rows = as.numeric(rows),
    subset = subset, manifest = attr(catalog, "manifest") %||% NA_character_, built = built,
    wet_commit = attr(catalog, "provenance")$wet_commit %||% NA_character_,
    recipe_id = attr(catalog, "receipt")$recipe_id %||% NA_character_,
    stringsAsFactors = FALSE
  )
  # one statement run once per part; now() is the transaction's start, one
  # instant for the whole load
  sql <- sprintf("INSERT INTO %s (%s) VALUES ($1, $2, $3, $4, $5, $6, $7, $8::timestamptz, $9, $10, now())", qid,
                 paste(qcols, collapse = ", "))
  DBI::dbExecute(conn, sql, params = list(rec$dataset, rec$scenario, rec$key, rec$md5, rec$rows, rec$subset,
                                          rec$manifest, format(rec$built, "%Y-%m-%d %H:%M:%S+00", tz = "UTC"),
                                          rec$wet_commit, rec$recipe_id))
  invisible(nrow(rec))
}

# The feature ID column of a dataset, from its unit's first word: a segment
# dataset is keyed on linear_feature_id even where its parts also carry the
# segment's watershed_feature_id, as the catchment traits do (#274).
wet_dataset_id_col <- function(dataset) {
  unit <- sub("_.*$", "", sub("^.*/", "", dataset))
  switch(unit,
         segment = "linear_feature_id",
         watershed = "watershed_feature_id",
         stop("no feature ID column for the ", unit, " unit of ", dataset, call. = FALSE))
}

# "discharge/fwa/v1/segment_monthly" -> schema "discharge", table "fwa_v1_segment_monthly"
wet_dataset_table <- function(dataset) {
  re <- "^([a-z][a-z_]*)/([a-z][a-z0-9]*)/(v[0-9]+)/([a-z]+_[a-z]+)$"
  if (!is.character(dataset) || length(dataset) != 1L || !grepl(re, dataset)) {
    stop("a dataset ID is `<variable>/<network>/v<n>/<unit>_<timebase>`; got ",
         paste(format(dataset), collapse = " "), call. = FALSE)
  }
  c(schema = sub(re, "\\1", dataset), table = sub(re, "\\2_\\3_\\4", dataset))
}

# One part as a local file whose size and md5 match the manifest: a local
# href is checked in place, a URL is fetched into the cache (reused while it
# still matches).
wet_part_fetch <- function(part, cache_dir) {
  ok <- function(f) {
    file.exists(f) && file.size(f) == part$bytes && unname(tools::md5sum(f)) == part$md5
  }
  if (!grepl("^https?://", part$href)) {
    if (!ok(part$href)) stop(part$href, " does not match the manifest's size and md5", call. = FALSE)
    return(part$href)
  }
  dest <- file.path(cache_dir, sub("/[^/]*$", "", part$dataset), part$key)
  if (ok(dest)) return(dest)
  dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
  tmp <- paste0(dest, ".part")
  on.exit(unlink(tmp), add = TRUE)
  r <- curl::curl_fetch_disk(part$href, tmp)
  if (r$status_code != 200L) stop("could not fetch ", part$href, ": HTTP ", r$status_code, call. = FALSE)
  if (!ok(tmp)) stop(part$href, " does not match the manifest's size and md5", call. = FALSE)
  if (!file.rename(tmp, dest)) stop("could not move ", tmp, call. = FALSE)
  dest
}
