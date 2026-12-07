# Code-check round 15: round 14's fix (#267)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows or evidence blocks. Read closely: "A guard that fails toward pass" ("Where the guard sits", "Provenance, and repair"), "A proxy is not the property" (the "at an irreversible write, every guard reads the live target ... never a snapshot" sentence), "The probe is broken before the world is" ("Fetch the authoritative copy of anything a claim rests on"), "A guard's scope, escape hatches, and remedies" ("the class recurs one axis over"; "Compression runs both ways"), "One fact derived twice". No heading under "Rules that stand alone" applies; none read.
- code-check-r.md, by heading (3 read): "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`identical()` on two reader results tests the reader, not the file", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising". The others (about 120) not read: the round-14 diff changes rule prose, a comment, a commit constant and the report's header and table name.
- code-check-spatial.md, code-check-shell.md: no heading applies to the diff; none read.
- Probes (read-only; nothing in the repository edited but this file; the crosswalk script not run; no Q chunk read, decoded or fetched):
  - Rule file at HEAD `cmp` equal to `git show d8233ea3:scripts/runoff_products_rule.R`; its first 10,095 bytes `cmp` equal to the file at a5e867c; md5 7651ebec..., as the report prints. No commit after d8233ea3 touches the file. `amend_commit` is d8233ea3's full sha. `code_commit` caab39c0 is the last commit under `code_paths`, as the report prints. Tree clean but `planning/active/`.
  - The cached table the report names (`geoglows_xwalk_9dc25d21d7.rds`) rebuilds by `xwalk_text()`'s recipe to canonical md5 76da1cfb..., the report's; 217 of 315 matched. The new key comes from the rule's md5 alone.
  - The fetch log holds 15 rows (plus header), all 200; none is a Q chunk (`/Q/[0-9]` matches 0).
  - The yearly store's `.zmetadata` (mirror copy) lists exactly `.zgroup`, `.zattrs`, `time/`, `Q/` and `river_id/` entries: three arrays, so the parenthetical in the new sentence names every array of the yearly store. Root `.zattrs` is empty; Q's dims are `["time", "river_id"]`.
  - `NOT_CRAN=true` test_file on tests/testthat/test-runoff_products_rule.R: 22 blocks, 0 failed, 0 errors, 0 skipped.

## Findings

- **[severity: fragile, low; moves no pick and no crosswalk text; could move a relied-on value only if the publisher rewrites the store while one scoring run is fetching]** scripts/runoff_products_rule.R:370-376 (Provenance), with 225-228 (the order: checks and fetches before any Q value is decoded).
  - What the sentence assumes of its neighbour: "so the reaches matched and the store scored are one version" now rests on every object being fetched "in that run", and on the md5 hold of `.zmetadata` and river_id. That holds only if the bucket does not change between the fetch the md5 hold reads and the fetch of the last Q chunk. Nothing registers when the held fetch happens relative to the Q fetches. A run needs `.zmetadata` first (to know Q's chunk grid), so the natural order is: `.zmetadata`, river_id, md5 hold (passes), then the Q chunks of both stores, about a hundred or more objects over minutes. The Q chunks have no md5 to be held to.
  - The silent path is round 13's, moved from between two runs to inside one run. The publisher rewrites the yearly store with river_id in another order, same shape and layout, after the md5-held fetch and before the Q chunk fetches. Every Q chunk then decodes under the held `.zmetadata` (same grid, dtype, compressor) and is paired by index with the held river_id under the old order, so each matched reach takes another reach's values. The daily store's river_id is held to the yearly's and its own Q chunks are not bracketed either, so a rewrite of both stores agrees with itself and passes the plumbing check. A rewrite that changes Q's shape or chunk size fails toward stop (decompressed size), so only an in-place reorder or reassignment is silent.
  - Fix, before any Q value is read: bracket the Q fetches. After the last Q chunk of either store is fetched, fetch the yearly `.zmetadata` and river_id chunks again (and the daily river_id), and stop unless they have the same md5s as the first fetch and the report's. One clause in the rule (a re-registration, still before any discharge value) or a stricter step PR 2 implements. A values-only rewrite with ids in place stays undetectable by any check, but it changes no pairing: each reach's 85 years come from one chunk.
  - **Rule:** code-check.md "A proxy is not the property" ("every guard reads the live target ... never a snapshot ... standing in for the live object"); code-check.md "A guard that fails toward pass" ("Where the guard sits": a precondition evaluated where the operation cannot influence it)

- **[severity: fragile, low; moves no pick today; could move a pick silently on a fit whose calibration areas differ from the table's]** scripts/runoff_products_rule.R:305-309 and 323-328 (A_FWA is `cal$area_km2`; scores on the shipped fit "with its calibration gauges"), with 367-370 (the table held to its canonical text md5).
  - The value: the pick depends on A_FWA (eligibility within 10 %, the |log ratio| order). The crosswalk computed it from the calibration gauges of province run 768876badf (the report's header says so; gauges md5 df455356), and the scoring run scores on the shipped fit, 042b51cc4a. The amendment holds the table to the committed report's text md5, which pins the table's bytes, and holds nothing of the table's station set and `area_km2` against the scoring fit's `cal$station_number` and `cal$area_km2`. So on a fit whose areas differ, the scoring run takes picks the rule would not make on that fit, with no stop. A gauge missing from the table presumably fails toward stop in the implementation; a changed area does not.
  - Why no pick moves today: `cal$area_km2` is `upstream_area_m2 / 1e6` from the release's stations file (scripts/wb_cv_lib.R:44), and `rp_release` pins 20260717; cal's membership also depends on the run's upstream files, and #266's acceptance (R1) held every value of 042b51cc4a other than the zone shares `identical()` to 768876badf's. Not measured here: the machine reviewed holds only 768876badf.
  - Fix (PR 2, stricter than the rule, no re-registration needed): the scoring run stops unless its cal's station numbers and `area_km2` (and the HYDAT lon/lat) equal the table's columns, or equivalently its gauges text md5 equals the one the crosswalk report prints.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a guard that reads a coarser grain than its property: the table's bytes, not the table's fit); code-check.md "Written data outlives the fix" (a cache keyed by fewer inputs than the write depends on)

No other finding.

## (3) Old and new text, word for word

| Old (b43f8c12) | New (d8233ea3) | Verdict |
|---|---|---|
| table "held to the canonical text md5 the committed crosswalk report prints" | same words | kept |
| "stops unless the yearly store's .zmetadata and river_id chunks ... have the md5s that report prints" | "the run stops unless the yearly store's .zmetadata and river_id chunks so fetched have the md5s the crosswalk report prints" | kept |
| "fetched again from the bucket in the run that fetches the Q chunks (not read from an earlier copy)" | "is fetched from the bucket in that run, none read from an earlier copy" over every object, `.zmetadata` and river_id among them | kept, widened |
| "Every Q chunk the scoring run reads, in either store, is fetched from the bucket in that run too, none read from an earlier copy" | covered by "Every object ... reads from either store ... every chunk of ... Q it decodes" | kept |
| "and so is every Q chunk of a run made to compare its report" | "the scoring run, or a run made to compare its report" | kept |
| the md5 hold binds "the run that fetches the Q chunks", so the compare run too | "the run stops", after a subject naming both runs | kept on the natural reading. If a reader took "the run" as the scoring run alone, the compare run would read a moved bucket unheld; its report would then differ from the scoring run's and the comparison fails, toward stop |
| "so the reaches matched and the store scored are one version" | same words | kept (finding 1 is what it still assumes) |

Nothing dropped. "reads ... is fetched ... in that run" also says the copy decoded is the fetched one, which the old Q sentence said with "fetched ... too, none read from an earlier copy".

## (1) Every object or value a scoring run reads, and how the amendment pins it

| Object or value | Pinned by | Open? |
|---|---|---|
| yearly `.zmetadata` | fetched in the run; md5 held to the report | finding 1 (no bracket) |
| yearly root `.zgroup`, `.zattrs` | fetched in the run ("each standalone .zgroup, .zattrs") | no |
| `time/.zarray`, `time/.zattrs` | the `.zmetadata` entries (held); standalone fetched in the run | no |
| time's chunks | fetched in the run; stamps checked 1940-2024, 1 January, in order | no (a passing time array is fully determined) |
| `river_id/.zarray`, `.zattrs`, standalone and entry | fetched in the run; entry held via `.zmetadata` md5 | no |
| river_id's chunks | fetched in the run; digest held to the report | finding 1 |
| `Q/.zarray`, `Q/.zattrs` | entries held via `.zmetadata`; standalone fetched and compared | no |
| yearly Q chunks | fetched in the run, 200, before decoding; no md5 reference | finding 1 |
| daily store: all of the above | fetched in the run; river_id held to the yearly's values and order; stamps consecutive days | finding 1 (same window) |
| other arrays of either store | "every object" (the parenthetical names all three of the yearly's, measured) | no |
| crosswalk table (rds) | canonical text md5 = the committed report's | its bytes no; its fit, finding 2 |
| crosswalk report | committed; names the rule's md5 and both commits | no |
| `cal` (stations, `area_km2`, `obs`, `zone`) of the shipped fit | the compare script's existing fit guards (scoring md5, province run) | `area_km2` against the table's: finding 2 |
| HYDAT 20260717 (complete years behind `cal$obs`) | `rp_release`, `wet_hydat()`'s version check | no |
| the rule's own functions and constants | byte prefix and equality at the amendment's commit; base-parented environment | no |

No hydrography, model table or vpu file is read by the scoring run (river_id and DSContArea come from the table).

## (4) The crosswalk's guard

`rule_md5` stops unless the rule file begins with a5e867c's 10,095 bytes and equals d8233ea3's file; both hold at HEAD (cmp). The report names caab39c0, 7651ebec, a5e867cf and d8233ea3. The cache key moved with the rule's md5; the table's canonical text did not (76da1cfb..., recomputed from the rds). Closed.

## Is anything open that could move a pick, the table's text, or a relied-on value

- The crosswalk table's text: no. Canonical text md5 unchanged; every check in the crosswalk run fails toward stop.
- A pick: not today. Finding 2 could make the scoring run use picks made on another fit's areas, which differ from today's fit in no value (by #266's R1), so nothing moves now.
- A value the compare script will rely on: only finding 1, which needs the publisher to reorder river_id in place inside one scoring run's fetch window. Both fixes belong before any Q value is read; nothing in this branch reads discharge, so no committed output moves.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

Neither finding moves a pick, the table's text or any committed output. Both are obligations of the scoring run, which is PR 2's code, and the reviewer offers PR 2 as the place for each. They are written into Phase 5 of `task_plan.md` and into PR 2's issue, not into the rule. A stop either one adds comes before any Q value is decoded, which the timing clause already requires, so neither needs a re-registration. PR 2 may still register either as a sentence before its first Q value is read.

- F1, the window inside one run: PR 2's scoring run fetches the yearly `.zmetadata` and river_id chunks, and the daily river_id, again after the last Q chunk of either store and before decoding, and stops unless they equal the first fetch and the crosswalk report.
- F2, the table against the scoring fit: PR 2's scoring run stops unless its `cal`'s station numbers, `area_km2` and HYDAT lon/lat equal the table's columns (on 042b51cc4a they should, by #266's acceptance check; not measurable where the crosswalk ran, which holds only 768876badf).

## How the loop ended

On an enumeration. Rounds 2-15 each found a defect inside the previous round's fix. The terminating set is round 15's table above: the 15 objects and values a scoring run reads. Thirteen are pinned by the rule's text. Two (the in-run window over `.zmetadata`, river_id and Q chunks, and the table against `cal`) are the scoring run's obligations above. Rounds 8-11 ended the amendment's own walk from each scored number to the bucket's bytes, and round 12's 39-row table did the same for the crosswalk script against every clause that governs it.
