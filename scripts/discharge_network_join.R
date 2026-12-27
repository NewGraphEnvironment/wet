# wet's mean annual discharge on a network cut from the FWA, by its FWA key (#292, #279).
#
# link cuts its full and minimal networks from the FWA with fresh's frs_break_apply() under
# segment_id = "id_segment", which shortens each broken row in place and copies its
# linear_feature_id to the pieces it inserts, so the annual pick joins onto their segments by
# that key: research/discharge_publish.md, "Postgres". This script measures the join.
#
#   Rscript scripts/discharge_network_join.R
#   WET_MINIMAL_SCHEMA=fresh_default_minimal Rscript scripts/discharge_network_join.R
#
# Part 1, always run, against wet's loaded segment table (discharge.fwa_v1_segment_monthly,
# from wet_db_load()) and the FWA: the build loaded (discharge.wet_load, else the table
# comment); the annual pick (historical, month 0, pick), which must be 4,532,843 rows unique on
# linear_feature_id, else the script stops; its zeros and NAs by source; and the FWA lines of
# fwa_stream_networks_sp with no annual-pick row, by edge type; and the seams between an FWA
# line's upstream measure and the next segment's downstream measure on its blue line.
#
# Part 2, when WET_MINIMAL_SCHEMA names a schema holding link's streams table and its run log
# (<schema>.log): the link and fresh releases and the cut token the log records; then per
# watershed group the segments, those with a NULL linear_feature_id, those whose key is no FWA
# line, those with an annual-pick row, a 0 or an NA there, and containment: each segment lies on
# its FWA line's blue line, starting no lower than the line's downstream measure and ending no
# higher than the line's own upstream measure or the next FWA segment's downstream measure on that
# blue line, whichever is higher, within 1 mm (part 1's seams say how far the two differ). A
# segment with a missing measure fails, and an empty streams table stops the script.
#
# Connects through WET_PG* (host, port, database, user, password). Every query is ordered on a
# unique key, so a rerun on the same database writes the same report. Writes
# data/checks/discharge_network_join_<release>.txt, or with WET_JOIN_REPORT another path.

source("scripts/wb_fit_lib.R")       # wb_release()
stamp <- function(...) message(format(Sys.time(), "%H:%M:%S"), " ", ...)
release <- wb_release()
f_report <- Sys.getenv("WET_JOIN_REPORT", file.path("data", "checks", sprintf("discharge_network_join_%s.txt", release)))
minimal <- Sys.getenv("WET_MINIMAL_SCHEMA")
pick_rows <- 4532843

conn <- DBI::dbConnect(
  RPostgres::Postgres(),
  host = Sys.getenv("WET_PGHOST", "localhost"), port = as.integer(Sys.getenv("WET_PGPORT", "5432")),
  dbname = Sys.getenv("WET_PGDATABASE", "fwapg"), user = Sys.getenv("WET_PGUSER", "postgres"),
  password = Sys.getenv("WET_PGPASSWORD", "postgres"), connect_timeout = 10
)
# counts arrive as integer64, which format() writes without separators
q <- function(sql) {
  d <- DBI::dbGetQuery(conn, sql)
  d[] <- lapply(d, function(x) if (inherits(x, "integer64")) as.numeric(x) else x)
  d
}
out <- character()
say <- function(...) out <<- c(out, paste0(...))
tbl <- function(df) {
  df[] <- lapply(df, function(x) {
    x <- if (is.numeric(x)) format(x, big.mark = ",", scientific = FALSE, trim = TRUE) else as.character(x)
    ifelse(is.na(x), "NA", x)   # a missing string has no width: wet_load's subset, on a whole load
  })
  w <- pmax(nchar(names(df)), vapply(df, function(x) max(nchar(x), 0L), integer(1)))
  line <- function(v) paste(mapply(function(x, k) formatC(x, width = k), v, w), collapse = "  ")
  c(line(names(df)), apply(df, 1, line))
}
fmt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

pick_sql <- "(select linear_feature_id, source, q_m3s from discharge.fwa_v1_segment_monthly
  where scenario = 'historical' and month = 0 and pick)"

say("# wet's annual pick on a network cut from the FWA (#292)")
say("")
say("## Part 1: wet's loaded table and the FWA")
say("")

# the build loaded: the load table where the loader wrote one, else the table comment
stamp("loaded build")
has_load <- nrow(q("select 1 from information_schema.tables where table_schema = 'discharge' and table_name = 'wet_load'")) > 0
if (has_load) {
  ld <- q("select manifest, built, wet_commit, recipe_id, subset, count(*)::int as parts, sum(rows)::bigint as rows
    from discharge.wet_load
    where dataset = 'discharge/fwa/v1/segment_monthly' and scenario = 'historical'
    group by manifest, built, wet_commit, recipe_id, subset
    order by manifest, built, wet_commit, recipe_id, subset")
  say("loaded build (discharge.wet_load, historical; subset NA: every row):")
  say(tbl(ld))
} else {
  say("loaded build: discharge.wet_load absent (a load by an older wet); the table comment reads")
}
say("table comment: ", q("select obj_description('discharge.fwa_v1_segment_monthly'::regclass) as c")$c)
say("")

stamp("annual pick")
n <- q(sprintf("select count(*)::bigint as n, count(distinct linear_feature_id)::bigint as nd from %s p", pick_sql))
say("annual-pick rows: ", fmt(n$n), "; distinct linear_feature_id: ", fmt(n$nd))
if (n$n != pick_rows || n$nd != n$n) {
  stop("the annual pick has ", fmt(n$n), " rows and ", fmt(n$nd), " distinct keys, not ", fmt(pick_rows),
       " unique: the loaded table is not one whole build's annual pick", call. = FALSE)
}
say("check: ", fmt(pick_rows), " rows, unique on linear_feature_id: PASS")
src <- q(sprintf("select source, count(*)::bigint as rows, sum((q_m3s = 0)::int)::bigint as zero,
  sum((q_m3s is null)::int)::bigint as na from %s p group by source order by source", pick_sql))
say("")
say("by source (zero: q_m3s = 0; na: q_m3s missing):")
say(tbl(src))
orphan <- q(sprintf("select count(*)::bigint as n from %s p
  where not exists (select 1 from whse_basemapping.fwa_stream_networks_sp s where s.linear_feature_id = p.linear_feature_id)", pick_sql))$n
say("annual-pick rows whose key is no line of fwa_stream_networks_sp: ", fmt(orphan))
say("")

stamp("FWA lines with no annual-pick row")
et <- q(sprintf("select s.edge_type, coalesce(c.edge_description, '') as description, count(*)::bigint as lines,
    sum((p.linear_feature_id is null)::int)::bigint as no_row
  from whse_basemapping.fwa_stream_networks_sp s
  left join %s p on p.linear_feature_id = s.linear_feature_id
  left join whse_basemapping.fwa_edge_type_codes c on c.edge_type = s.edge_type
  group by s.edge_type, c.edge_description order by s.edge_type", pick_sql))
et <- et[et$no_row > 0, , drop = FALSE]
et$edge_type <- as.character(et$edge_type)
tot <- q(sprintf("select count(*)::bigint as lines, sum((p.linear_feature_id is null)::int)::bigint as no_row
  from whse_basemapping.fwa_stream_networks_sp s left join %s p on p.linear_feature_id = s.linear_feature_id", pick_sql))
say("FWA lines (fwa_stream_networks_sp): ", fmt(tot$lines), "; with no annual-pick row: ", fmt(tot$no_row))
say("edge types with any line lacking a row:")
say(tbl(et))
say("")

# how far a line's upstream measure and the next segment's start on its blue line differ, which
# sets how loose part 2's upper bound (the higher of the two, + 1 mm) is
stamp("FWA measure seams")
seam <- q("with s as (
    select upstream_route_measure as urm, lead(downstream_route_measure) over (partition by blue_line_key
      order by downstream_route_measure, linear_feature_id) as nxt
    from whse_basemapping.fwa_stream_networks_sp)
  select count(*)::bigint as seams,
    sum((nxt > urm)::int)::bigint as urm_short, sum((nxt < urm)::int)::bigint as urm_over,
    sum((abs(nxt - urm) > 0.001)::int)::bigint as over_1mm, sum((abs(nxt - urm) > 0.01)::int)::bigint as over_10mm,
    round(max(nxt - urm)::numeric, 4)::double precision as max_short_m, round(max(urm - nxt)::numeric, 4)::double precision as max_over_m
  from s where nxt is not null")
say("seams (an FWA line and the next segment on its blue line): ", fmt(seam$seams), "; next start above the line's ",
    "upstream measure: ", fmt(seam$urm_short), " (largest ", seam$max_short_m, " m); below it: ", fmt(seam$urm_over),
    " (largest ", seam$max_over_m, " m); apart by more than 1 mm: ", fmt(seam$over_1mm), "; by more than 10 mm: ",
    fmt(seam$over_10mm))
say("")

say("## Part 2: link's network")
say("")
if (!nzchar(minimal)) {
  say("not run: no minimal build named (WET_MINIMAL_SCHEMA)")
} else {
  if (!grepl("^[a-z_][a-z0-9_]*$", minimal)) stop("WET_MINIMAL_SCHEMA must be a plain schema name", call. = FALSE)
  for (t in c("streams", "log")) {
    if (nrow(q(sprintf("select 1 from information_schema.tables where table_schema = '%s' and table_name = '%s'", minimal, t))) == 0) {
      stop(minimal, ".", t, " does not exist", call. = FALSE)
    }
  }
  stamp("run log")
  lg <- q(sprintf("select config_name, link_version, link_sha, link_dirty, fresh_version, fresh_sha, fresh_dirty,
      token_cut, discharge_source, discharge_fill, count(*)::int as groups,
      min(date_start)::date::text as first, max(date_end)::date::text as last
    from %s.log
    group by config_name, link_version, link_sha, link_dirty, fresh_version, fresh_sha, fresh_dirty,
      token_cut, discharge_source, discharge_fill
    order by first, config_name, link_version, link_sha, link_dirty, fresh_version, fresh_sha, fresh_dirty,
      token_cut, discharge_source, discharge_fill", minimal))
  say("schema: ", minimal)
  say("run log (", minimal, ".log), one row per distinct build setting:")
  say(tbl(lg))
  unlogged <- q(sprintf("select count(*)::int as n from (select distinct watershed_group_code from %1$s.streams
    except select distinct watershed_group_code from %1$s.log) x", minimal))$n
  say("watershed groups in streams that the run log does not name: ", unlogged)
  say("")

  stamp("coverage and containment (one pass over both networks)")
  per <- q(sprintf("with pick as %s,
    fwa as (
      select linear_feature_id, blue_line_key, downstream_route_measure as drm,
        greatest(upstream_route_measure, coalesce(lead(downstream_route_measure) over (partition by blue_line_key
          order by downstream_route_measure, linear_feature_id), upstream_route_measure)) as top
      from whse_basemapping.fwa_stream_networks_sp)
    select m.watershed_group_code as wsg, count(*)::bigint as segments,
      sum((m.linear_feature_id is null)::int)::bigint as key_null,
      sum((m.linear_feature_id is not null and f.linear_feature_id is null)::int)::bigint as key_not_fwa,
      sum((p.linear_feature_id is not null)::int)::bigint as pick_row,
      sum((p.q_m3s = 0)::int)::bigint as pick_zero,
      sum((p.linear_feature_id is not null and p.q_m3s is null)::int)::bigint as pick_na,
      sum((f.linear_feature_id is not null and m.blue_line_key is distinct from f.blue_line_key)::int)::bigint as other_blue_line,
      sum((f.linear_feature_id is not null and coalesce(m.downstream_route_measure >= f.drm - 0.001, false) is false)::int)::bigint as below_start,
      sum((f.linear_feature_id is not null and coalesce(m.upstream_route_measure <= f.top + 0.001, false) is false)::int)::bigint as above_end
    from %s.streams m
    left join fwa f on f.linear_feature_id = m.linear_feature_id
    left join pick p on p.linear_feature_id = m.linear_feature_id
    group by m.watershed_group_code order by m.watershed_group_code", pick_sql, minimal))
  if (nrow(per) == 0) stop(minimal, ".streams holds no segments", call. = FALSE)
  num <- setdiff(names(per), "wsg")
  totals <- as.data.frame(lapply(per[num], sum))
  say("all groups (", nrow(per), "):")
  say(tbl(cbind(wsg = "all", totals)))
  say("")
  bad <- totals$key_null + totals$key_not_fwa + totals$other_blue_line + totals$below_start + totals$above_end
  say("check: every segment carries a key that is an FWA line, on its blue line, within its measures: ",
      if (bad == 0) "PASS" else paste0("FAIL (", fmt(bad), " exceptions)"))
  say("segments with no annual-pick row: ", fmt(totals$segments - totals$pick_row),
      "; with a 0 there: ", fmt(totals$pick_zero), "; with an NA there: ", fmt(totals$pick_na))
  say("")
  say("per watershed group:")
  say(tbl(per))
}

dir.create(dirname(f_report), recursive = TRUE, showWarnings = FALSE)
writeLines(out, f_report)
stamp("wrote ", f_report)
DBI::dbDisconnect(conn)
