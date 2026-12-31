# Published discharge, air temperature and catchment traits: the parts a manifest lists

Reads the `manifest.json` of a published tree and returns one row per
parquet part, with where to fetch it and how to check it. wet publishes
four trees, read anonymously over HTTPS and named here by `tree`:

- `"discharge"`:

  Flow per stream segment and per watershed,
  `s3://fresh-bc/discharge/fwa/v1/`, the default
  ([`wet_segment_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_monthly.md)
  and
  [`wet_segment_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_daily.md)
  read it).

- `"air_temperature"`:

  Daily air temperature per segment,
  `s3://fresh-bc/air_temperature/fwa/v1/`
  ([`wet_air_daily()`](https://newgraphenvironment.github.io/wet/reference/wet_air_daily.md)
  reads it).

- `"catchment"`:

  Catchment traits per segment, `s3://fresh-bc/catchment/fwa/v1/`
  ([`wet_segment_traits()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_traits.md)
  reads it).

- `"discharge_scenario"`:

  Flow per stream segment of the Fraser under two emissions pathways,
  `s3://fresh-bc/discharge_scenario/fwa/v1/`
  ([`wet_segment_monthly()`](https://newgraphenvironment.github.io/wet/reference/wet_segment_monthly.md)
  reads it); option `wet.scenario_catalog_url` names another manifest to
  read in its place.

## Usage

``` r
wet_catalog(
  manifest = getOption("wet.catalog_url", wet_catalog_url),
  tree = NULL
)
```

## Arguments

- manifest:

  Path or URL of a `manifest.json`. The default is option
  `wet.catalog_url`, or else the published discharge manifest. A
  manifest of any of the trees is read.

- tree:

  `NULL`, or the published tree to read, `"discharge"`,
  `"air_temperature"`, `"catchment"` or `"discharge_scenario"`, in place
  of `manifest`: its manifest is option `wet.catalog_url`,
  `wet.air_catalog_url`, `wet.traits_catalog_url` or
  `wet.scenario_catalog_url`, or else the one at its published address,
  and a manifest there that is another tree's is refused.

## Value

`data.frame(dataset, scenario, forcing, source, code, drainage, key, href, rows, bytes, md5)`,
one row per part. `key` is the part's path below the manifest, and
`href` is where to fetch it. Attributes: `manifest` (where it was read
from), `id` (e.g. `discharge/fwa/v1`), `built` (UTC), `provenance` (a
named list: wet version and commit, and the code that built and
published it), `sources` (a data frame describing each `source`, with
its citation), `source_provenance` (a list by source: what each source's
rows were built from, e.g. the routed table's fingerprint or the
balance's fit release), `receipt` (the build's `receipt.json`, written
by crate: its `key`, `href`, `bytes`, `md5` and `recipe_id`) and `fit`
(the shipped fit published beside the product: `release`,
`province_run`, `score_code_md5`, `description`, `citation` and `files`,
a data frame of `key`, `role`, `bytes`, `md5` and `href`). `receipt` and
`fit` are `NULL` for a build published without them.

## Details

The bucket allows no listing, so the manifest is how a reader finds the
keys.

## Layout

A dataset ID is `<variable>/<network>/<version>/<unit>_<timebase>`, e.g.
`discharge/fwa/v1/segment_monthly`. The same ID is the S3 prefix, the
crate schema key (`crate::crt_schema_conform(df, "nge", <ID>)`), and,
with the variable as the schema and the rest joined by `_`, the Postgres
table
[`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
writes (`discharge.fwa_v1_segment_monthly`). Under each dataset, parts
sit at `scenario=<s>/forcing=<f>/source=<src>/part-<code>.parquet`:

- scenario:

  `historical`, or in the scenario tree the emissions pathway, `rcp45`
  or `rcp85`.

- forcing:

  The climate data that drove the estimate: `PNWNAmet` (PCIC's
  historical run) or `climr` (the open water balance's 1981-2010
  normals); in the scenario tree a climate model as PCIC spells it, or
  `ensemble`, the median of the pathway's models.

- source:

  Who made the estimate and how, `<group>_<method>`: `pcic_routed`
  (PCIC's routed flow placed on the FWA), `wet_balance` (wet's open
  water balance) or, in the scenario tree, `pcic_gridded` (PCIC's
  gridded runoff, added up down the FWA by wet).

- code:

  What the part holds. A monthly dataset's part holds one FWA top-level
  drainage, the first field of `fwa_watershed_code` (`100` for the
  Fraser); a daily dataset's holds one watershed group (`BULK`).
  `drainage` names it.

The three keys are in the path, not in the files: duckdb's
`read_parquet(<hrefs>, hive_partitioning = true)` reads them back from
the hrefs. Files are overwritten in place when the data are rebuilt, so
`md5` identifies a build, and a read during a publish can find a part
that no longer matches its manifest entry: retry once the publish
completes. Each publish rewrites the whole manifest from one local tree.

## Receipt and fit

Beside the parts, a build lists `receipt.json`, its provenance record in
crate's shared shape (what was built, from which code and inputs, and
each file's SHA-256; see
[`crate::crt_receipt_read()`](https://newgraphenvironment.github.io/crate/reference/crt_receipt_read.html)),
and under `fit/` the shipped water-balance fit (`fit/fits.rds`) and each
watershed group's sample of the province's layers
(`fit/sample/part-<GROUP>.parquet`), so one group's balance rows can be
rebuilt away from the machine that made them (`scripts/segment_group.R`
with `WET_GROUP_FROM=published`).

## See also

[`wet_catalog_verify()`](https://newgraphenvironment.github.io/wet/reference/wet_catalog_verify.md)
to check the files against the manifest, and
[`wet_db_load()`](https://newgraphenvironment.github.io/wet/reference/wet_db_load.md)
to load one scenario of a dataset into Postgres.

## Examples

``` r
# the manifest of a tiny made-up tree, laid out as the published one
cat <- wet_catalog(system.file("extdata", "discharge_manifest.json",
                               package = "wet"))
cat[c("dataset", "scenario", "forcing", "source", "code", "rows")]
#>                              dataset   scenario  forcing      source code rows
#> 1     discharge/fwa/v1/segment_daily historical    climr wet_balance SALR  730
#> 2     discharge/fwa/v1/segment_daily historical PNWNAmet pcic_routed SALR  730
#> 3   discharge/fwa/v1/segment_monthly historical    climr wet_balance  100   26
#> 4   discharge/fwa/v1/segment_monthly historical PNWNAmet pcic_routed  100   26
#> 5 discharge/fwa/v1/watershed_monthly historical    climr wet_balance  100   13
attr(cat, "sources")[c("source", "description")]
#>        source             description
#> 1 pcic_routed  Made-up routed values.
#> 2 wet_balance Made-up balance values.
if (FALSE) { # \dontrun{
# the published catchment traits, by the tree's name
traits <- wet_catalog(tree = "catchment")
} # }
```
