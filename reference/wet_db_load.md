# Load one scenario of a published dataset into Postgres

Fetches the parts of one dataset and scenario listed by
[`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md),
checks each against the manifest's size and md5, and writes them to the
Postgres table the dataset ID names: `discharge/fwa/v1/segment_monthly`
becomes `discharge.fwa_v1_segment_monthly`, and the catchment traits,
`catchment/fwa/v1/segment_traits`, become
`catchment.fwa_v1_segment_traits`. The scenario's rows already in the
table are replaced, in one transaction, so a reload never duplicates and
a failed load leaves the table as it was.

## Usage

``` r
wet_db_load(
  conn,
  catalog,
  dataset = "discharge/fwa/v1/segment_monthly",
  scenario = "historical",
  months = 0:12,
  pick_only = FALSE,
  cache_dir = tools::R_user_dir("wet", "cache"),
  doys = 1:365,
  groups = NULL,
  forcing = NULL
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  to Postgres (RPostgres).

- catalog:

  The parts, from
  [`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md).

- dataset:

  Dataset ID, e.g. `"discharge/fwa/v1/segment_monthly"` or
  `"catchment/fwa/v1/segment_traits"`.

- scenario:

  Scenario to load, e.g. `"historical"`.

- months:

  Months to keep, from `0` (annual) to `12`, for a monthly dataset.
  Ignored for a dataset with no time column.

- pick_only:

  Keep only the default source's rows (`pick`), about half the segment
  table. Datasets without `pick` refuse it.

- cache_dir:

  Where fetched parts are kept between loads. A cached part is reused
  only while its md5 matches the manifest.

- doys:

  Days of the common year to keep, `1` to `365`, for a daily dataset.
  Ignored for a dataset with no time column.

- groups:

  `NULL`, or the watershed group codes to keep.

- forcing:

  `NULL`, or the forcings to load, e.g. `"ensemble"`: only their parts
  are fetched.

## Value

Invisibly, `data.frame(key, rows)`: the rows loaded from each part.

## Details

A load with `months`, `doys`, `groups`, `forcing` or `pick_only` set
still replaces the whole scenario, so it leaves only that subset for
every reader of the table; `<schema>.wet_load` records it. A load of the
catchment traits with `groups` holds only those groups. The daily
dataset (`discharge/fwa/v1/segment_daily`, about 2.9 billion rows) is
meant to be loaded for the groups a job needs: its parts hold one
watershed group each, and only the named groups' parts are fetched; the
catchment traits' parts do too.

The table holds the files' columns plus `scenario`, `forcing` and
`source`. Where the dataset has `pick`, the load is refused unless each
feature and month (or day) has at most one picked row in the scenario,
or, in the scenario tree, whose pathways hold several periods, in the
scenario and period. On the first load it is created with a primary key
on `(scenario, forcing, source, <id>, <month or doy>, period)`, or on
`(scenario, forcing, source, linear_feature_id)` for the catchment
traits, which have no time column. A table loaded before a column was
added to the dataset is refused and left as it is: drop it and load
again. `<id>` is `linear_feature_id` for a segment dataset and
`watershed_feature_id` for a watershed one. It also gets an index on the
feature ID and, where a monthly dataset has `pick`, a partial index on
`(scenario, <id>)` for the annual default, which fresh's join reads.
fresh then joins the default annual flow per segment with
`frs_col_join(from = "(select linear_feature_id, q_m3s as mad_m3s from discharge.fwa_v1_segment_monthly where scenario = 'historical' and month = 0 and pick)")`.

## Flow under an emissions pathway

The parts of `discharge_scenario/fwa/v1/segment_monthly`
(`wet_catalog(tree = "discharge_scenario")`) are one per climate model
and one for their median, the default, each with four periods. A pathway
loaded whole is about 364 million rows; `forcing = "ensemble"` fetches
and loads the default's part alone, about 52 million. A join for the
annual default needs the period too, or it gives four rows a segment:
`where scenario = 'rcp85' and period = '2041-2070' and month = 0 and pick`.

## Which parts a table holds

Each load also writes one row per part it loaded to `<schema>.wet_load`
(`discharge.wet_load`, `catchment.wet_load`), replacing the dataset and
scenario's rows in the same transaction as the data: `dataset`,
`scenario`, `key`, `md5`, `rows`, `subset` (the filter of a partial
load, `NULL` for a full one), `manifest`, `built` and `wet_commit` (the
build the parts came from), `recipe_id` (its receipt's, where the
manifest names one) and `loaded_at`. Unlike the table comment, which
names only the scenario loaded last, it keeps every dataset and
scenario's load, so a consumer reading the historical rows can key on
the historical load:
`select key, md5 from discharge.wet_load where dataset = 'discharge/fwa/v1/segment_monthly' and scenario = 'historical'`.

## See also

[`wet_catalog()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg")
wet_db_load(conn, wet_catalog())
DBI::dbGetQuery(conn, "
  select linear_feature_id, q_m3s as mad_m3s
  from discharge.fwa_v1_segment_monthly
  where scenario = 'historical' and month = 0 and pick
  limit 5")
# the catchment traits of two watershed groups
traits <- wet_catalog(tree = "catchment")
wet_db_load(conn, traits, "catchment/fwa/v1/segment_traits", groups = c("BULK", "MORR"))
} # }
```
