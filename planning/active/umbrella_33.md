**If we do it:** the catchment traits per segment load into Postgres in their own `catchment` schema, so fresh and SQL readers join them by segment. **If we never do:** they are read through `wet_segment_traits()` or duckdb only.

Order: `planning/backlog.md`, move 33. Run `/planning-init <this issue>`: one phase, one PR. It starts once move 32 has merged: that move publishes the dataset, its reader and the example tree this move's test reads.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 33, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` places it in another move.

## Batch 38: the catchment traits in Postgres

**Why here:** one change to the loader serves the one dataset with no time column. `wet_timebase()` gains a named no-time case keyed on the unit word `segment_traits` (the tests rename the dataset's first part), its stop kept for every other word; the load drops its time term; the id column is named for the dataset rather than found by pattern; and a test runs on move 32's example tree. The table is `catchment.fwa_v1_segment_traits`, as `wet_dataset_table()` derives it, and each loaded part is recorded in `catchment.wet_load`. The loader is called `wet_db_load(conn, catalog, dataset, ...)`; a second load of the same parts replaces them, leaving the row count and the load table's rows unchanged. Move 32's test that the loader refuses this dataset flips, the loader's roxygen ("published discharge", a key with a time column) is rewritten, and the sentence move 32 writes in `CLAUDE.md` saying the loader does not load it yet is corrected. It was filed by move 32, so it joins a move other than that one. `R/wet_db_load.R`, `R/wet_segment_monthly.R` and `R/wet_catalog.R` are on the discharge publish guard's exclusions, so no segment table is rebuilt; but they are in both the air temperature build's and the catchment build's code lists, so an edit to them refuses either tree's upload while it is built and not uploaded.

**Touches:** `R/wet_db_load.R`, `R/wet_segment_monthly.R`, `tests/testthat/test-wet_db_load.R`, `tests/testthat/test-wet_segment_traits.R`, `man/wet_db_load.Rd`

**Decided at the gate:** stored data, the owner's: the table's key (proposed: scenario, forcing, source and `linear_feature_id`); whether it lands after both the air and the catchment trees' uploads, or reruns both builds with it.

| issue | title |
|---|---|
| #274 | wet_db_load() for the catchment traits, a dataset with no time column |
