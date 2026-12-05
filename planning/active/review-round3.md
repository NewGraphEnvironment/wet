# Code-check round 3: #280 (wet_db_load() for a dataset with no time column)

## Checklist read

- code-check-python.md: in full (nothing in it applies; the diff has no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". No heading under "Rules that stand alone" or "Security" read in full (none names a shape this diff uses beyond the index line).
- code-check-r.md: read by heading: "`paste()` with a zero-length argument returns length ONE, not zero", "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it", "A database driver's value is not a base R type — and it fails twice", "A `skip_if_not()` skips only its own `test_that()` block", "`identical()` on two reader results tests the reader, not the file". Not read: every other heading (about 150).
- code-check-shell.md: no heading read (the diff has no shell).
- code-check-spatial.md: no heading read (the diff touches no spatial code).

## The mechanism

The change breaks two assumptions that the loader held implicitly, each of which several places in the package relied on:

1. **Every dataset has a time column.** `wet_timebase()` used to return a time column or stop. Now it can return `col = NA`, `values = NULL`. Any caller that compares `tb$col` with `==`, interpolates it into SQL, or uses `tb$values` as a grid would get `if (NA)`, the SQL word `NA`, or an empty grid, if it were ever handed the traits ID.
2. **The feature ID column is the single `*_feature_id` column in the parts.** This was replaced by deriving the column from the unit's first word. That is a second parse of the dataset ID's last part, alongside `wet_timebase()`'s (which takes everything after the last `_` of the table name, and now also the whole last part for the no-time case) and `wet_dataset_table()`'s regex. Those parses agree only because `wet_dataset_table()` (`[a-z]+_[a-z]+$`) guarantees exactly one `_` in the last part, and because every caller validates through it first.

## Where the mechanism reaches, and whether it holds

### Callers of `wet_timebase()`

| site | what it does with `col` / `values` | reachable with a no-time ID? | holds |
|---|---|---|---|
| `R/wet_db_load.R:95` | `keep` (L98), `where` (L126), `subset` (L163, `setequal(NULL, NULL)` is TRUE, so a full load records NA), `key_cols` (L189) | yes | yes: each branches on `is.na(tb$col)`. The `pick` duplicate check (L179–186) and the partial index (L195, `&&` short-circuits when there is no `pick`) still assume a time column, but only behind `"pick" %in% names(cols)`, which the traits lack (decided; not re-flagged) |
| `R/wet_segment_monthly.R:94` `wet_segment_sources()` | `col == "month"` in `if` | no: called only from `wet_segment_read()` and `scripts/pcic_routed_lib.R:16`, both with discharge IDs | yes |
| `R/wet_segment_monthly.R:129` `wet_segment_read()` | `tb$col == "doy"`, grid over `tb$values` | no: called by `wet_segment_monthly()`/`wet_segment_daily()` with fixed discharge IDs, and by tests with discharge IDs | yes |
| `R/wet_segment_monthly.R:238` `wet_segment_pg()`, `:261` `wet_segment_parts()` | `col` interpolated into SQL | no: reached only through `wet_segment_read()` | yes |
| `scripts/discharge_publish_lib.R:127,145` `publish_part_prepare()` | `y[[time]]`, `%in% values` | no: discharge publish only; `scripts/segment_traits*.R` never calls `wet_timebase()` | yes |
| `tests/testthat/test-wet_db_load.R:171–176`, `test-wet_segment_traits.R:67` | assert NA for traits, the old values for monthly/daily, and errors for `segment_weekly` and `watershed_traits` | n/a | yes: the special case is exact on the last part, so `watershed_traits` still stops |

### Callers of `wet_dataset_table()`

- `R/wet_db_load.R:88`: validates first, before the air refusal, `wet_timebase()` and `wet_dataset_id_col()`. Holds. The throwaway test schema `wet_test_<letters>` matches `^[a-z][a-z_]*`.
- `R/wet_segment_monthly.R:109` (inside `wet_timebase()`, before the no-time return, so a malformed ID still stops with the ID message) and `:193` (`wet_segment_pg()`, discharge only). Hold.
- `tests/testthat/test-wet_db_load.R:194–195`. Holds.

### Callers of `wet_dataset_id_col()`

- `R/wet_db_load.R:96`: runs after the air refusal (L91), so `air_temperature/fwa/v1/segment_cell`, whose unit word is also `segment`, never reaches it. For every dataset that loaded before (`segment_monthly` → `linear_feature_id`, `segment_daily` → `linear_feature_id`, `watershed_monthly` → `watershed_feature_id`) it names the column the old pattern found: the old pattern required exactly one `*_feature_id` column, so those parts carried only that one. The parts check at L120 runs before `conn` is touched, as the new test with `conn = NULL` relies on. Holds.
- tests (`test-wet_db_load.R:177–180`, `test-wet_segment_traits.R:68`). Hold.

### Other places that parse a dataset ID's last part, or a key's unit

- `R/wet_catalog.R:218`: the key regex `^([a-z]+_[a-z]+)/scenario=…` is the same shape as `wet_dataset_table()`'s last part, so the catalog's `dataset` column always passes the validation. Unchanged. Holds.
- `R/wet_catalog.R:397` (receipt summary names `rows_<unit>_<timebase>`). Unchanged; the catchment tree already reads through `wet_catalog()`. Holds.
- `R/wet_segment_traits.R:62` builds the ID as `paste(wet_traits_id, "segment_traits")`, the exact string `wet_timebase()` keys on. Holds.
- `R/wet_db_load.R:301` `wet_part_fetch()` takes the cache directory from the dataset ID minus its last part. No unit is parsed. Holds.
- `wet_parts_groups()` (`R/wet_segment_monthly.R`) selects by a `^[A-Z]{4}$` part code. The traits parts are `part-<GROUP>` in both the example (`R/wet_segment_traits.R:113`) and the province build (`scripts/segment_traits.R:16,295`), so a group load fetches only the named groups' parts, as the roxygen says. Holds.

### Discharge filter, subset and comment unchanged

The new `paste(c(...), collapse = " AND ")` gives `month IN (…)[ AND pick][ AND watershed_group_code IN (…)]`, byte for byte the old `sprintf`. For the traits, a full load gives `""` (paste of a zero-length vector with `collapse` is `""`, not a phantom), and the query then omits `WHERE`. The new test pins the group-only subset string. Holds.

### Prose against code

- NEWS, roxygen and man: the table name, the key, `<schema>.wet_load`, `months`/`doys` ignored (they are still validated by `stopifnot`, which accepts the defaults), the index on the feature ID, and group loads fetching only the named groups' parts all match the code.
- CLAUDE.md: the `wet_db_load(…, groups = )` line, the key, `catchment.wet_load`, and `wet_timebase()`'s one no-time case all match.
- `research/discharge_publish.md`: "no time column or `period`" matches `key_cols`, and "A discharge load's filter, key, subset string and comment are unchanged" holds, as shown above.
- `research/catchment_traits_segments.md` says "Tested on the bundled example tree". The tree is laid out at call time from the bundled CSV rather than shipped as a tree, but the file's header already uses the same phrase, so nothing a reader acts on is wrong. Not a finding.
- `_pkgdown.yml`: the description matches.

## Clean

No issues found.

index, diff and changed files read from file
