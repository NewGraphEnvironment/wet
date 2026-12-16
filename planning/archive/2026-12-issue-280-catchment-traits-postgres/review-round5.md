## Checklist read

- code-check-python.md: in full.
- code-check.md: every H3 under `## Mechanisms` read in prose (table rows skipped); under "Rules that stand alone", "Documentation Staleness". Other stand-alone, Security and Spreadsheets headings not read (none names a tool or shape this diff uses).
- code-check-r.md: "`paste()` with a zero-length argument returns length ONE, not zero" (the `where` builder's `paste(c(...), collapse = " AND ")` over possibly-NULL terms); the rest not read (none names a tool or shape the merge's resolution touches: the R files are the branch's, unchanged by the merge).
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" (used to compare each side with the merge base); the rest not read.
- code-check-spatial.md: no heading read (nothing spatial in the resolution).

index, diff and changed files read from file

## What was checked

- Section A, B and C of the diff; the live CLAUDE.md, NEWS.md, research/catchment_traits_segments.md, R/wet_db_load.R and R/wet_segment_monthly.R.
- Merge parents: HEAD 95844435 = 016ca3b3 + d7e3573f (origin/main). No conflict markers in any of the four files.
- CLAUDE.md "Catchment traits on segments": keeps main's "; the air build reads the same constant, #296" and the branch's `wet_db_load(conn, catalog, "catchment/fwa/v1/segment_traits", groups = )` sentence in place of "does not load it yet". The air paragraph and every other main hunk (new scripts bullets, PCIC lines, bcenv join sentence, archive-README convention, synced conventions) are main's text unchanged.
- NEWS.md: the branch's development heading and bullet above main's 0.12.1, 0.12.0, 0.11.3, 0.11.2 and 0.11.1 entries, each byte-equal to main's. DESCRIPTION Version is 0.12.1 on both HEAD and origin/main: no bump.
- research/catchment_traits_segments.md: header keeps main's 2026-12-07 date and "#283 and #296" and the branch's "#274 (`wet_db_load()` loads it into Postgres, 2026-12-05, move 33, #280)"; main's point paragraph (92,881, 2.48e-5, air_point_compare) kept; the branch's Postgres paragraph kept.
- The two edits beyond the hunks, against their sources:
  - Status line "published on 2026-12-15, its parts the live ones (... "The live build")": `data/checks/segment_traits_768876badf.txt` line 300 reads "parts identical to the published build 930a3e36: 246 of 246 here, 246 published (...manifest.json); live parts md5 e03da9dd...", matching the line's own 930a3e36 and e03da9dd; main's 02341dad (2026-12-15) message says both trees "were uploaded to fresh-bc on 2026-12-15 and verified file by file through anonymous reads". Holds.
  - Postgres paragraph "uploaded on 2026-12-15 (...), has not yet been loaded": the upload date holds by the same commit; nothing in the repo records a province load. Holds.
- Main's auto-merged code against the branch's R/wet_db_load.R: main changes R/wet_bcenv_daily.R, R/wet_station_daily.R, R/wet_station_list.R and tests only; none calls `wet_db_load()`, `wet_timebase()` or `wet_dataset_id_col()`. main's added lines (merge base..origin/main, planning excluded) carry no copy of the old "does not load it yet" / "refuses the catchment tree" form outside the conflicted CLAUDE.md paragraph, which the resolution replaced. The air-tree refusal in `wet_db_load()` still runs before `wet_timebase()`, so CLAUDE.md's "`wet_db_load()` refuses the air tree" stays true.
- research/discharge_publish.md's branch subsection ("A dataset with no time column") agrees with the CLAUDE.md, NEWS and research wording on key, schema and load record.

## Clean

No issues found in what the merge wrote or changed.

## Pre-existing (not the merge's)

- research/catchment_traits_segments.md:66 — main's "Its time over HTTPS is measured once the tree is uploaded." The tree is now uploaded (line 5, as this merge rewrote it, and the report's "The live build"), and no HTTPS time is given, so the sentence reads as if the upload were still to come. Not false and not introduced by the merge, but it now sits in a file whose Status says published; worth a reword when the time is measured.
  - **Rule:** code-check.md "Written data outlives the fix" (enumerate every artifact quoting a changed fact)
- Already known and accepted: research/air_temperature_segments.md:5 and research/temperature_network_model.md ~18 and ~22.
