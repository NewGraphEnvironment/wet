# Monthly and annual flow on FWA segments

Reads mean flow per month on Freshwater Atlas stream segments, by
source, in the shape of
[`wet_station_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_station_monthly.md)
(`month` 1-12, and 0 for the mean annual flow), so a gauge comparison is
a join on `month` after
[`wet_station_snap()`](https://newgraphenvironment.github.io/wet/reference/wet_station_snap.md).

## Usage

``` r
wet_segment_monthly(
  conn,
  segments,
  source = c("pcic_routed", "wet_balance"),
  from = c("published", "fwapg"),
  scenario = "historical",
  groups = NULL,
  catalog = NULL,
  period = NULL,
  forcing = NULL
)
```

## Arguments

- conn:

  `NULL`, or a
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  to Postgres: the database
  [`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
  wrote to for `from = "published"`, fwapg for `from = "fwapg"`.

- segments:

  `linear_feature_id`s. Repeats are read once.

- source:

  Any of `"pcic_routed"` (PCIC's routed flow placed on the FWA) and
  `"wet_balance"` (wet's open water balance), or `"pcic_gridded"` under
  an emissions pathway. Left out, every source the scenario and `from`
  hold: both of the first two for `"published"`, `"pcic_routed"` for
  `"fwapg"`, `"pcic_gridded"` for a pathway.

- from:

  `"published"` or `"fwapg"`, as described above.

- scenario:

  `"historical"`, or an emissions pathway, `"rcp45"` or `"rcp85"`
  (below). fwapg's run is `"historical"` only.

- groups:

  Optional watershed group codes that hold the segments. A segment
  outside them reads as missing.

- catalog:

  For parts read without `conn`: the output of
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md),
  which is read when `NULL`: for a pathway,
  `wet_catalog(tree = "discharge_scenario")`.

- period:

  For a pathway, the period to read, e.g. `"2041-2070"`.

- forcing:

  For a pathway, the climate model to read, or `NULL` for the default,
  the models' median.

## Value

`data.frame(linear_feature_id, month, q_m3s, source, pick)`, ordered by
source as given, segment as given and month. `pick` is logical: `TRUE`
where the source is the segment's default (`pick` in the published
product) and `FALSE` where it is not. A segment with no value for a
source has all 13 rows, with `q_m3s` and `pick` `NA` (not `FALSE`: no
row says nothing about the default), so missing coverage stays visible
after a join. With `from = "fwapg"`, whose table has no `pick`, `pick`
is `NA` on every row. A table loaded by
[`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
with `pick_only` holds the picked rows alone, so its other source reads
as missing.

## Where the values come from

With `from = "published"` (the default) the values are wet's published
product, `discharge/fwa/v1/segment_monthly`
([`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md)):
from the Postgres table `discharge.fwa_v1_segment_monthly` that
[`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
writes when `conn` is given, otherwise straight from the parquet parts
the manifest lists, through duckdb. Its routed month 0 is the plain mean
of the twelve months, and fresh joins the same rows.

With `from = "fwapg"`, `pcic_routed` is read from fwapg's own routed
table (`pcic.discharge_monthly`), the run PCIC's hydromosaic made with
PNWNAmet forcing, `historical`, averaged over 1981-2010 (`model`,
`scenario` and `period` `PNWNAmet`, `historical`, `1981-2010`), with
month 0 computed by the same rule as the published one: the mean of the
twelve months, `NA` unless all twelve have flow. That table is loaded by
the NewGraphEnvironment fork of fwapg (`load/pcic_schema.sql`,
`load/pcic.sql`, then `load/pcic_run.sql` per run), not by upstream
fwapg; a table without the run's rows is an error. Scoring the table
before it is published (`scripts/pcic_routed_compare.R`) reads it this
way.

The balance's flow on a segment is the flow at the outlet of the
fundamental watershed polygon the Freshwater Atlas's lookup gives it,
with one exception. On 1.2 % of main-flow segments that polygon is on
the segment's own line but coded further down the river, nearly always
with a larger basin. There the flow is the polygon's depth of runoff
over the segment's own upstream area, the main-flow tree's that
[`wet_segment_traits()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_traits.md)
gives. `pcic_routed` is not adjusted there: the flow generated above
each of PCIC's outlets is shared out by the area at the polygon's
outlet, so it is still the flow at that outlet, except on a segment that
holds one of PCIC's own. In the published rows, though not here,
`area_source` reads `"mainflow_tree"` on the adjusted rows and
`"polygon"` on every other, and the `runoff_mm` and `coverage` of a
`wet_balance` row are its polygon's, adjusted or not.

Reading parts with no `groups` reads the segment ID column of every part
(about half a minute for a few segments over HTTPS, and nearly the whole
1.8 GB for many). The parts are sorted by watershed group, so naming the
groups that hold the segments keeps a read to seconds. Parts are read in
place, unlike
[`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md),
which checks each one's size and md5 first: a read during a publish can
mix two builds, so retry once it completes.

## Flow under an emissions pathway

`scenario = "rcp45"` or `"rcp85"` reads another tree,
`discharge_scenario/fwa/v1/segment_monthly`: PCIC's gridded runoff from
six CMIP5 climate models, added up over the Fraser's segments, with
source `"pcic_gridded"`. A pathway holds four periods, `"1981-2010"`,
`"2011-2040"`, `"2041-2070"` and `"2070-2099"`, so `period` is needed.
(The year 2070 is in the last two.) `forcing` is one of the models, as
PCIC spells it (`"ACCESS1-0"`, `"CanESM2"`, `"CCSM4"`, `"CNRM-CM5"`,
`"HadGEM2-ES"`, `"MPI-ESM-LR"`); left out, the read is the default,
`"ensemble"`, the six models' median. Each month and the year have their
own median, so the ensemble's twelve months need not add up to its year.

A change is one model's period less the same model's own 1981-2010,
under the same pathway, and the change to quote is the median of the six
(the example works one out). The ensemble's own two rows subtracted are
not that number: the middle model of one period need not be the middle
model of the other. Never take a change from the historical flows or
from the other pathway. The models have no glaciers, so change at
glacier-fed sites lacks glacier retreat, and six models with one run
each give a range that is not a probability. Segments off their
watershed polygon's own line (side channels among them) have no value,
and there are no daily values.

## See also

[`wet_flow_window()`](https://newgraphenvironment.github.io/wet/reference/wet_flow_window.md)
for flow over a date window;
[`wet_station_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_station_monthly.md)
for the gauge's side of a comparison.

## Examples

``` r
if (FALSE) { # \dontrun{
# Buck Creek at its mouth, where gauge 08EE013 sits, from the published
# parts over HTTPS (about 3 s)
q <- wet_segment_monthly(NULL, 17094080, groups = "BULK")
q[q$month == 0 & q$pick %in% TRUE, ]  # the default source's mean annual flow
reshape(q[q$month > 0, c("linear_feature_id", "month", "q_m3s", "source")],
        idvar = c("linear_feature_id", "month"), timevar = "source", direction = "wide")

# the same from Postgres, after wet_db_load()
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg")
wet_segment_monthly(conn, 17094080)

# the change in mean annual flow by 2070-2099 under RCP 8.5 on one of the
# Fraser's segments, on the Stuart River: within each model, then the median
# of the six
trees <- wet_catalog(tree = "discharge_scenario")
models <- setdiff(unique(trees$forcing), "ensemble")
year <- function(model, period) {
  q <- wet_segment_monthly(NULL, 703126467, scenario = "rcp85", groups = "STUR",
                           catalog = trees, period = period, forcing = model)
  q$q_m3s[q$month == 0]
}
change <- sapply(models, function(m) year(m, "2070-2099") - year(m, "1981-2010"))
median(change)
} # }
```
