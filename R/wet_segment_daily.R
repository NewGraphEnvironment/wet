#' Daily flow on FWA segments, by day of a common year
#'
#' Reads mean flow per day of the year on Freshwater Atlas stream segments, by
#' source, from wet's published `discharge/fwa/v1/segment_daily`
#' ([wet_catalog()]): `doy` 1-365 on a common year, 29 February folded into 28
#' February. Each day is the mean flow on that day over the period, so
#' [wet_flow_window()] gives a window's flow from the days themselves
#' (`basis = "daily"`) rather than from monthly means.
#'
#' @section What the days are:
#' For `wet_balance` the days are its published months laid out with a
#' within-month shape fitted at HYDAT gauges (`scripts/wb_shape_daily.R`), so
#' the mean of a calendar month's days is the month [wet_segment_monthly()]
#' reads. For `pcic_routed` they are PCIC's routed day-of-year climatology,
#' placed on the FWA by fwapg and routed and clamped at zero day by day, so
#' where a clamp applied the mean of a month's days can sit above the
#' published month; and 28 February also carries 29 February's flow, which
#' the month weights by how often the period holds each day, so February's
#' plain day mean can sit above or below it. Neither has an annual row: month
#' 0 is not the mean of the 365 days.
#'
#' On the 1.2 % of main-flow segments whose watershed polygon is on their own
#' line but coded further down the river, the `wet_balance` days are over the
#' segment's own upstream area and the `pcic_routed` days are not adjusted, as
#' the months are ([wet_segment_monthly()]).
#'
#' @section Where the values come from:
#' From the Postgres table `discharge.fwa_v1_segment_daily` that
#' [wet_db_load()] writes when `conn` is given, otherwise from the parquet
#' parts the manifest lists, through duckdb. Each part holds one watershed
#' group, so a read of the parts needs `groups` and opens only those groups'
#' parts.
#'
#' @inheritParams wet_segment_monthly
#' @param source Any of `"pcic_routed"` (PCIC's routed flow placed on the
#'   FWA) and `"wet_balance"` (wet's open water balance); both when left out.
#' @param scenario Scenario of the published product, `"historical"`. The
#'   emissions pathways [wet_segment_monthly()] reads have no daily values.
#' @param catalog For parts read without `conn`: the output of
#'   [wet_catalog()], which is read when `NULL`.
#' @param groups Watershed group codes that hold the segments: required when
#'   reading the parts (no `conn`), optional with `conn`. A segment outside
#'   them reads as missing.
#' @return `data.frame(linear_feature_id, doy, q_m3s, source, pick)`, ordered
#'   by source as given, segment as given and day. `pick` is logical, `TRUE`
#'   where the source is the segment's default, as in [wet_segment_monthly()].
#'   A segment with no value for a source has all 365 rows, with `q_m3s` and
#'   `pick` `NA`.
#' @seealso [wet_flow_window()] for flow over month-day windows;
#'   [wet_segment_monthly()] for monthly and annual flow.
#' @examples
#' \dontrun{
#' # Buck Creek at its mouth, where gauge 08EE013 sits, from the published
#' # parts over HTTPS
#' q <- wet_segment_daily(NULL, 17094080, groups = "BULK")
#' wet_flow_window(q, wet_windows_calendar())
#' }
#' @export
wet_segment_daily <- function(conn, segments, source = c("pcic_routed", "wet_balance"), scenario = "historical",
                              groups = NULL, catalog = NULL) {
  if (missing(source)) source <- NULL
  if (is.character(scenario) && length(scenario) == 1L && scenario %in% wet_scenario_names) {
    stop("scenario ", scenario, " has monthly and annual flow only, no days: read it with wet_segment_monthly()",
         call. = FALSE)
  }
  wet_segment_read(conn, "discharge/fwa/v1/segment_daily", segments, source, "published", scenario, groups,
                   catalog)
}
