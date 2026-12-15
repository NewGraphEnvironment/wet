# Code-check round 14: round 13's fixes (#267)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms`, without the `|` table rows or evidence blocks. Read closely: "A guard that fails toward pass" ("Where the guard sits", "Provenance, and repair"), "A proxy is not the property" (its "at an irreversible write, every guard reads the live target ... never a snapshot, a local file" sentence), "The probe is broken before the world is" ("Fetch the authoritative copy of anything a claim rests on"), "A guard's scope, escape hatches, and remedies" ("the class recurs one axis over"), "Verification that reads its own output", "One fact derived twice". No heading under "Rules that stand alone" applies; none read.
- code-check-r.md, by heading (4 read): "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`identical()` on two reader results tests the reader, not the file", "`paste()` with a zero-length argument returns length ONE, not zero", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising". The others (about 120) not read: the round-13 diff changes a comment, a commit constant and rule prose.
- code-check-spatial.md, code-check-shell.md: no heading applies to the diff; none read.
- Probes (read-only; nothing in the repository edited but this file; the crosswalk script not run; no Q chunk read, decoded or fetched):
  - (1) `wet:::wet_md5_text()` (R/wet_climr_normals.R:108) is `writeLines(x, f, useBytes = TRUE)` then `tools::md5sum(f)`, so `chunk_digest()`'s one string of "key md5" lines joined by "\n" is hashed with a trailing "\n": every line ends in a newline, as the rule now says. Recomputed by hand from the mirror: `printf '%s %s\n' "<full key of river_id/0>" "<md5 of the mirror copy>" | md5` gives 58f18687..., the report's river_id digest; the chunk's md5 equals its fetch-log row (200, 17,619,425 bytes). The key is the bucket key (no scheme, no bucket, no leading slash), as "full bucket key" reads.
  - (3) Rule file at HEAD: `cmp` equal to `git show b43f8c12:scripts/runoff_products_rule.R`; its first 10,095 bytes `cmp` equal to the file at a5e867c, and `head -186` equal to it too; no commit after b43f8c12 touches the file; md5 554b1f37..., as the report prints; `amend_commit` is b43f8c12's full sha; `code_commit` 9f0d38ad is the last commit under `code_paths`, as the report prints.
  - Report's Inputs block: every md5 equals the mirror copy's (zmetadata, the six standalone metadata copies, vpu_boundaries, model_table) and its fetch-log row; the log holds 15 rows, all 200, none a Q chunk.
  - (4) The cached table the report names (`geoglows_xwalk_261e4ec9e3.rds`): its canonical text, rebuilt by `xwalk_text()`'s recipe, has md5 76da1cfb..., the report's and b0a74511's; 217 of 315 matched.
  - `NOT_CRAN=true` test_file on tests/testthat/test-runoff_products_rule.R: 22 blocks, 0 failed, 0 errors, 0 skipped.
  - `scripts/runoff_products_compare.R` still holds the rule to a5e867c by md5 and so refuses the amended file: PR 2's, as task_plan.md's "Decided at the resume" records; fails toward stop.

## Findings

- **[severity: fragile, low; moves no pick and no crosswalk text; could move a relied-on value only after a publisher rewrite between two runs]** scripts/runoff_products_rule.R:363-376 (Provenance), with 238-249 (time's pairing by index) and 352-361 (the daily store).
  - What the new sentence assumes of its neighbour: Q's value at index t takes its year from time's stamp at index t, and at index j its reach from river_id's value at j. The text now requires fresh fetches, in the scoring run, of the yearly `.zmetadata`, river_id's chunks and every Q chunk in either store, and nothing of the time array's chunks (either store) or the daily store's `.zmetadata` and river_id chunks. Naming the three and leaving time out reads, by contrast, as allowing time from an earlier copy, the same reading round 13 found for Q. The planned reader (task_plan.md Phase 5, the crosswalk's `get_key()` pattern: fetch only if absent) would do exactly that.
  - The silent path: the time check (lines 238-240: 85 stamps, 1 January of 1940-2024, in order) pins a passing time array completely, so a stale copy that passes gives the same stamps as a live one that passes. The two differ only when the live time would fail. Example: an aborted scoring run leaves time's chunk in the mirror. The publisher then rewrites the yearly store with a time axis shifted a year, same shape [85, ...], same units and river_id. The next run's fresh `.zmetadata` and river_id match the report, its fresh Q chunks hold the new years, the stale time still decodes to 1940-2024 and passes, and the "1981-2010" mean is 1982-2011. The live time would have stopped the run. This is the guard reading a local snapshot in place of the live object, one axis over from round 13's F1.
  - The plumbing check does not close it. If the daily store moved the same way and its time also comes from the mirror, both stores are mis-windowed alike and agree. The daily store's own `.zmetadata` and river_id from the mirror fail toward stop: a reach mis-paired in the daily store gives a large plumbing difference. So the daily half is not a finding on its own. It is named so one sentence can cover it.
  - Fix, before any Q value is read: say that every object the scoring run (and a run made to compare its report) decodes from either store is fetched from the bucket in that run, none read from an earlier copy: `.zmetadata`, time's chunks, river_id's chunks and Q's chunks. Either in the rule (a fifth re-registration, still before any discharge value) or as a stricter sentence PR 2 implements. Nothing in this branch reads time, so no committed output moves.
  - **Rule:** code-check.md "A proxy is not the property" ("at an irreversible write, every guard reads the live target, its ETag or an explicit 404, never a snapshot, a local file ..."); code-check.md "A guard's scope, escape hatches, and remedies" ("the class recurs one axis over")

No other finding.

## The four checks

1. `chunk_digest()` computes the digest the rule's words describe: one line per chunk (the full bucket key, a space, the chunk's md5), each ending in a newline (the last from `writeLines()`), keys sorted by radix (`sort(method = "radix")`, locale-free). Recomputed by hand from the mirror and the report: equal. Closed.
2. The new Q-chunk sentence assumes the index-to-reach map (river_id, registered fresh) and the index-to-year map (time, not registered fresh) come from the same bucket version as the Q chunks. The finding above covers the second. The "run made to compare its report" fetches Q chunks, so the Provenance clause's "the run that fetches the Q chunks" also requires it to fetch `.zmetadata` and river_id fresh. That run is covered.
3. The guard holds the rule file byte-equal to b43f8c12 and its first 186 lines (10,095 bytes) byte-equal to a5e867c; the report names both commits and the md5. Closed.
4. Open items: a pick or the crosswalk table's text, none (canonical text md5 unchanged, every new check fails toward stop). A value the compare script will rely on: only the finding above. It needs a publisher rewrite of the time axis, keeping the shape, between a run that left time's chunk in the mirror and the scoring run, and the fix belongs before any Q value is read.

index, diff and changed files read from file

## Triage (session, 2026-12-06)

F1 is round 13's class one axis over: the fresh-fetch sentence named objects, and time was not among them. No GEOGLOWS discharge value had been read, so the fix re-registers Amendment 1. It closes the class by construction rather than adding a name.

- F1: registered. Every object the scoring run, or a run made to compare its report, reads from either store is fetched from the bucket in that run, none read from an earlier copy. That covers `.zmetadata`; each standalone `.zgroup`, `.zattrs` and `.zarray`; and every chunk of time, river_id and Q it decodes. The md5 hold on the yearly `.zmetadata` and river_id chunks stays.

Enumeration of the set the sentence quantifies over: every object a scoring run reads from the bucket. The scoring run takes river_id and DSContArea from the crosswalk table, so it reads no hydrography and no model table. Its objects, per store (yearly, daily), are:

| Object | Read for | Fetched in the run |
|---|---|---|
| `.zmetadata` | the metadata the decoder uses | yes, "every object" |
| `.zgroup`, `.zattrs` (root) | the decoder opens the store | yes |
| `time/.zarray`, `time/.zattrs`, time's chunks | stamps, calendar, pairing by index | yes |
| `river_id/.zarray`, `river_id/.zattrs`, river_id's chunks | ids, their order, the md5 hold | yes |
| `Q/.zarray`, `Q/.zattrs`, the Q chunks it decodes | values | yes |

No object of either store is left to an earlier copy. The crosswalk reads from its mirror, which is not the scoring run; every object it reads is named with its md5 in its report.
