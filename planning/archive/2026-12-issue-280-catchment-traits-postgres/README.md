## Outcome

Move 33, batch 38 (#274): `wet_db_load()` now loads the catchment traits (`catchment/fwa/v1/segment_traits`), the one published dataset with no time column, into `catchment.fwa_v1_segment_traits`, keyed on `(scenario, forcing, source, linear_feature_id)` (the owner's decision 1, a), each loaded part recorded in `catchment.wet_load`. `wet_timebase()` names `segment_traits` as its one no-time case, by the whole unit word, its stop kept for every other word; the feature ID column comes from the unit's first word (`segment` → `linear_feature_id`, `watershed` → `watershed_feature_id`) rather than a `*_feature_id` pattern, since the traits carry both; the load's filter is built from its terms, the time term always in it for a timed dataset, so every discharge load's filter, key, stored subset and table comment are as before (a new test holds the group-only discharge subset word for word). A group load of the traits holds only those groups, as for discharge. Docs: `CLAUDE.md`'s catchment paragraph, `research/catchment_traits_segments.md` ("What it is", dated) and `research/discharge_publish.md` (Postgres, dated), the reference index's section text, NEWS. Tested on the example tree built from the bundled CSV; the province tree is not uploaded yet, so it has not been loaded.

## Measurement

- Six guard mutations, each turning its test red and restored after (`findings.md`, "Guard mutations"): keying the no-time case on `traits` alone or on the full ID, the id column by pattern, the time term only on a partial `keep`, `keep <- months` for a no-time dataset, and the missing-id stop removed.
- `devtools::test()` in full with fwapg reachable: 755 tests, 0 failed, 5 skipped elsewhere; all 16 loader and 6 traits tests ran.
- `/code-check branch`: three rounds, all clean, no defect inside a fix (`review-verdict.md`).

## Owed

- The merge waits on decision 2 (a): after both the air and the catchment trees' uploads.

Closed by: the pull request for branch 280-backlog-move-33-the-catchment-traits-in
