# Code-check round 13: round 12's fixes (#267)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows. Read closely: "A guard that fails toward pass" ("Where the guard sits", "Provenance, and repair"), "A proxy is not the property" (its "at an irreversible write, every guard reads the live target ... never a snapshot, a local file" sentence), "Verification that reads its own output", "A guard's scope, escape hatches, and remedies" (remedies), "Written data outlives the fix", "One fact derived twice". No heading under "Rules that stand alone" applies, so none was read.
- code-check-r.md, by heading (5 read): "`identical()` on two reader results tests the reader, not the file", "`download.file(quiet = TRUE)` never tells you the HTTP status", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising", "`sort()` and `order()` collate by `LC_COLLATE`", "A database driver's value is not a base R type". The others (about 120) were not read: the round-12 diff adds a vectorised `tools::md5sum()`, `stats::setNames()` and two calls into the rule's functions, which no other heading names.
- code-check-spatial.md: no heading applies (the round-12 diff touches no spatial code), so none was read.
- code-check-shell.md: no heading applies, so none was read.
- Probes, read-only; nothing in the repository was edited but this file, the crosswalk script was not run, and no Q chunk was read, decoded or fetched:
  - `NOT_CRAN=true` test_file: 22 blocks, 0 failed, 0 errors, 0 skipped.
  - Lines 1-186 of the rule are a byte prefix of the file at a5e867c (10,095 bytes, cmp); the rule is unchanged from b4f0cd48 to HEAD, the script's `amend_commit`; the rule file's md5 begins df98a56d, as the report prints.
  - The fetch log: `Q/.zarray` and `Q/.zattrs` were fetched with a 200 at 18:45:50Z (318 and 59 bytes); every md5 in the report's Inputs block equals the mirror copy's and that key's fetch-log row. `river_id`'s digest is the md5 of the one line "<full bucket key> <chunk md5>" plus writeLines' trailing newline (recomputed by hand: 58f18687...).
  - The report differs from b0a74511's only in the header line, the six new Inputs rows and the cached table's file name; the table's canonical text md5 (76da1cfb...) is unchanged, so no pick, ratio, distance or area moved.
  - The mirror's `Q/` now holds `.zarray` and `.zattrs` and no chunk.

## Findings

- **[severity: fragile, low; moves no pick; could move a relied-on value only after a publisher rewrite]** scripts/runoff_products_rule.R:369-373 (the re-registered Provenance tie) with 226-228 and 257-260 (the Q chunk clauses), against the scoring run as planned (task_plan.md Phase 5: Q chunks "through `fetch()`" into the mirror, decoded from the local copy, then "Run again and `cmp`").
  - What the fix assumes of its neighbour: the tie "so the reaches matched and the store scored are one version" holds only if the Q chunks are read from the same bucket version as the freshly fetched `.zmetadata` and river_id. The new sentence requires the fresh fetch of those two alone, "(not read from an earlier copy)", beside line 227's "has been fetched with a 200", which allows a Q chunk fetched in an earlier run. Read together, the text now says by contrast that a Q chunk may come from the mirror. The planned reader is the crosswalk's `get_key()` pattern, which never refetches a key it holds, and the planned second run (the `cmp`) fetches no Q chunk at all: in that run "the run that fetches the Q chunks" names nothing.
  - The silent path is the round-12 one moved to the other half. A scoring run fetches Q chunks while the bucket's yearly store holds river_id order R2, then stops (the fresh river_id differs from the report's R1, if that check comes after the Q fetches, which the text leaves open) or fails partway (a non-200 on a later chunk). The mirror keeps those chunks. Then either the bucket returns to R1, or the operator follows the stop and clears the mirror's `.zmetadata` and river_id and reruns the crosswalk. The next scoring run's fresh river_id equals the report's, and the Q chunks from the mirror are paired with it by index under another order. The same holds for a values-only rewrite (same shape and river_id) between an aborted run and the next, which mixes two model versions across chunks, with no check able to see it.
  - The plumbing check does not close it. If the daily store's Q chunks come from the mirror under the same rule and its river_id is fetched fresh, both stores are mis-paired the same way and yearly and daily still agree at the checked reaches.
  - Fix, before any Q value is read. Either a sentence the scoring run implements, which is stricter than the rule and needs no re-registration: every Q chunk read, in either store, is fetched in the same run as `.zmetadata` and river_id, with no mirror copy reused, and the `cmp` run refetches them too. Or a re-registered clause saying so. A HEAD of each mirror Q chunk, with its single-part ETag held to the fetch-log md5 in that run, would do the same.
  - **Rule:** code-check.md "A proxy is not the property" ("at an irreversible write, every guard reads the live target, its ETag or an explicit 404, never a snapshot, a local file or the first run's backup standing in for the live object"); code-check.md "A guard's scope, escape hatches, and remedies" (a remedy in the stop message that repairs only the subset it names)

No other finding.

## Each round-12 fix: what it assumes a neighbouring step reads

- F1, the six metadata copies (scripts/geoglows_crosswalk.R:207-217, 326). The decoder (GDAL's Zarr driver, consolidated metadata) reads `.zmetadata` and nothing standalone. So the standalone copies only confirm that the bucket's two descriptions agree, and each is now held to its entry and listed. No neighbour reads a standalone copy, so nothing the listing omits reaches a value. Q's checks here (`rp_geo_zarray()` with Q's shape and dtype, which returns its fill through `rp_geo_fill()`; `rp_geo_zattrs()` with Q's dims and attributes) read no discharge value and fail toward stop. The report's reader (the scoring run, not built) must pick `zmetadata` and `river_id` out of an Inputs block that now holds `yearly/river_id/...` rows too. A loose match finds two or more rows, and an exact name finds one, so any error there is toward stop. Closed.
- F2, the fresh fetch (rule 369-373). It assumes the scoring run's Q chunks are fetched in that run: the finding above. The digest the fresh river_id is held to is the md5 of the full bucket key, the chunk md5 and writeLines' trailing newline. The text says "key md5" lines joined by newlines, not the trailing newline or the key's root. A scoring run that builds it otherwise stops, toward stop, so this is not a finding. Writing it down in PR 2 saves a run.

## Round 12's open rows

| Row | Verdict | Evidence |
|---|---|---|
| R3q (standalone copy of each Q entry read) | closed | script 207-212 fetch and compare `Q/.zarray` and `Q/.zattrs`; fetch log 200 at 18:45:50Z; md5s in the report equal the mirror's and the log's |
| P1 (every bucket object read named with its md5) | closed | Inputs now lists vpu_boundaries, model_table, zmetadata, the six standalone metadata copies, the river_id chunk digest and five streams files, all 15 keys the fetch log holds; GDAL reads no other key (the mirror holds no other file it could) |
| P6 (matched reaches and scored store one version) | reopened, low (finding above) | the fresh fetch now covers `.zmetadata` and river_id; the Q chunks it is meant to tie to may still come from an earlier copy |

The other 36 rows are not moved by the fixes. R6 is now stronger, because Q's shape is checked through `rp_geo_zarray()` with dtype, order, filters, compressor, separator and fill as well. K1 still holds: the two new calls are `rp$` calls. G1 still holds: `amend_commit` b4f0cd48, and the rule is byte-equal to it at HEAD. P4 still holds: the canonical text md5 is unchanged.

## Is anything open that could move a pick, the table's text, or a relied-on value

- A pick or the crosswalk table's text: no. The canonical text md5 is unchanged across the fixes, and every new check in the crosswalk run fails toward stop.
- A value the compare script will rely on: only the finding above. It needs a bucket rewrite between a run that left Q chunks in the mirror and the scoring run, and the fix belongs to PR 2 (or a sentence in the rule) before any Q value is read.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

F1 reopens P6 inside round 12's fix, low severity, and moves no pick. Fixed in the rule; no GEOGLOWS discharge value had been read, so this re-registers Amendment 1.

- F1: registered. Every Q chunk the scoring run reads, in either store, is fetched from the bucket in that run, none read from an earlier copy. So is every Q chunk of a run made to compare its report.
- The river_id digest's form: registered as built. One line per chunk, holding its full bucket key, a space and its md5; each line ends in a newline; keys sorted by radix. The crosswalk's `chunk_digest()` comment now says the same.

With R3q and P1 closed by round 12's fixes (confirmed here) and P6 by this sentence, no row of round 12's 39-row enumeration is open. Nothing open can move a pick, the table's text or a value the compare script relies on.
