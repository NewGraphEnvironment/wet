## Checklist read

- code-check-python.md: in full (index; nothing in the diff is Python).
- code-check-r.md, by heading: "Postgres row order is never fixed unless the query fixes it...", "An `information_schema` lookup by the literal table name misses what Postgres resolves", "A database driver's value is not a base R type — and it fails twice", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`paste()` with a zero-length argument returns length ONE, not zero", "`sprintf(\"%g\", x)` writes `Inf` and `NA` into SQL as bare words...". The rest (about 130 headings) were not read in full, because none names a tool or shape that the merge resolution touches.
- code-check-shell.md and code-check-spatial.md: index only. The merge resolution has no shell or spatial code.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, table rows skipped. "A fix lands in one of two callers that share a harness" applied directly: I grepped main's added lines since the merge base for the branch's invariants.

## Clean

The merge resolution introduced no issues.

What I checked:

- **CLAUDE.md, catchment paragraph.** The result is main's paragraph with its #296 clause kept ("#283; the air build reads the same constant, #296"). The only change is the branch's last sentence, which replaces main's "`wet_db_load()` does not load it yet (#274)". Everything else main changed in CLAUDE.md came through the auto-merge unchanged: the air paragraph, the two new script bullets, the bcenv join sentence, the PCIC lines, the archive-README convention and the agent-operations edits. No copy of "does not load it yet" is left anywhere in the tree.
- **NEWS.md.** Main's entries for 0.11.1, 0.11.2, 0.11.3, 0.12.0 and 0.12.1 are byte-identical to main (section C). The branch's bullet sits under `# wet (development version)` above them. DESCRIPTION stays at 0.12.1, the same as main.
- **research/catchment_traits_segments.md.** The header line combines both sides correctly:
  - main's 2026-12-07 Verified date and its "#283 and #296" are kept;
  - the branch's #274 entry is kept;
  - main's rewritten point paragraph (92,881 segments, 2.48e-5 degrees, `air_point_compare_2025.txt`) is kept.
- **The extra edit ("uploaded on 2026-12-15").** It is true. Main's 02341dad ("Record the live air-temperature and catchment-trait builds", dated 2026-12-15) rewrote the report's live-build line. That line now reads "parts identical to the published build 930a3e36: 246 of 246 here, 246 published (...); live parts md5 e03da9dd". The cited report shows the upload but does not itself carry the date, which comes from the commit; that does not make the claim false.
- **Main's new code against the branch's `R/wet_db_load.R`.**
  - `scripts/discharge_network_join.R` (#292) reads `discharge.wet_load`'s `manifest, built, wet_commit, recipe_id, subset` and the table comment. The branch leaves `cols_load`, the subset rule and the comment format unchanged for discharge: `paste(c(...), collapse = " AND ")` produces the same string as the old `sprintf`, and the new test pins it word for word.
  - `research/discharge_publish.md`'s new `wet_db_load(months = 0, pick_only = TRUE)` recipe still holds.
  - The air-tree refusal is still checked before `wet_timebase()` and `wet_dataset_id_col()`, so `air_temperature/fwa/v1/cell_daily`, which would otherwise parse as a daily timebase, still stops with "wet_air_daily". The test at `tests/testthat/test-wet_db_load.R:202` still holds.
  - No other code main added calls `wet_timebase()` or `wet_db_load()`.

## Pre-existing (not the merge's)

- `research/catchment_traits_segments.md:5` (**Status**) still says "not yet published: `catchment/*` needs anonymous reads opened on the bucket before the upload". Main went stale here when 02341dad recorded the upload. The merge's new sentence at line 11 ("uploaded on 2026-12-15") now contradicts it two paragraphs above. The caller accepted the Status line as main's text; it should be corrected when the release bookkeeping runs, or on main.
- The same staleness from 02341dad is in three more places:
  - `research/air_temperature_segments.md:5` ("not yet published: `air_temperature/*` needs anonymous reads opened...");
  - `research/temperature_network_model.md:18` and `:22` ("published once anonymous reads are opened on the tree (#249)").

## Note (expected, no action)

`R/wet_db_load.R` is in both `trait_code_files` (`scripts/segment_traits_lib.R:194`) and `air_code_files` (`scripts/air_publish_lib.R:29`), and `R/wet_segment_monthly.R` is in `trait_code_files`. Once this PR lands, the committed reports of both live trees name build commits whose code files have since changed. A later `WET_PUBLISH=1` of either tree would therefore need a fresh BUILD and a committed report first. Both trees were uploaded before this merge, so nothing live is affected. This is the "lands after the uploads" outcome that the backlog gate for move 38 anticipated.

index, diff and changed files read from file
