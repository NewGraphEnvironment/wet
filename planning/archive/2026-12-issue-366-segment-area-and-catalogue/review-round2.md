# Code review, round 2 (#366)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under "Mechanisms" (tables skipped), and 8 more sections: "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading", "Credentials", "Secrets in Committed Files", "\"Public bucket\" ≠ listable: GetObject vs ListBucket". 16 headings not read.
- `code-check-r.md`: 19 sections, very long lines cut short: Postgres row order, `::text` values, database driver values, helper between roxygen and function, `clusterApply()`, `ifelse()` with an all-NA test, testthat's failure snapshots, `R CMD build` and top-level directories, tests that silently do not run, tests under `R CMD check`, a fetcher's test helper, duckdb and `icu`, `tolerance` in testthat, Rscript reading a script as it runs, naming an artifact by a hash, float formatting, global options, normalization across functions. The other headings, about 120, were read as headings only.
- `code-check-spatial.md`: 5 sections, all on the FWA: `upstream_route_measure`, main flow and edge types, lookup area and side channels, codes and places, a main stem's downstream end. The rest not read.
- `code-check-shell.md`: 1 section, "Git plumbing calls whose default answers a different question". The rest not read; the diff adds no shell script.

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/active/task_plan.md:9 — The list of 11 decisions under "Decided at the gate" is gone, and the sentence that introduces it stops in the middle: "The owner's forks are under `## Decided by the owner", with the code span left open. The line now runs straight into the owner's four answers, so "these are mechanism, decided while planning" introduces nothing, and "Decided by the owner" is not a heading.
  - Evidence: `git show 3613db10:planning/active/task_plan.md` has the list; `git show fbf3463d -- planning/active/task_plan.md` removes it. The edit cut from the first match of `## Open decisions`, which is the mention inside that sentence, not the heading below the list. Nothing in the commit message or `progress.md` says the list was dropped.
  - Why it matters: this file is archived as the record of what was decided. The lost items include why the case is defined by codes, why off-line segments are outside it, why `scripts/segment_traits_lib.R` is not edited, why the station snap and the fit are not touched, and why `wet_catalog_files()` stays internal. `review-plan.md` says finding 13 was folded "under the decisions", which now holds nothing of it. Restore the list from 3613db10 and make "Decided by the owner" a heading after it.
  - **Rule:** code-check.md "A wrapper's exit is not the work" ; code-check-python.md "`re.match` with `$` accepts a trailing newline"

- **[severity: fragile]** R/wet_segment_traits.R:26 ("All eight traits are then the larger basin's"), R/wet_segment_monthly.R:29-31, R/wet_segment_daily.R:22-23, their `man/` pages, CLAUDE.md:91 ("there belong to a larger basin") and research/catchment_traits_segments.md:61 ("so they describe the same larger basin") — each says without exception that a segment in the case reads a larger basin. The report they rest on says otherwise for some: `data/checks/segment_lut_area.txt` counts 97 segments that read low by over 1 %, and 578 whose polygon's code lies above them on the line.
  - Evidence: recomputed from the published `log_area` and the tree's area, 53,278 of the 53,833 read larger than the tree's area, 170 equal and 385 smaller, 97 of those by over 1 %. The frame gauge 08JB002 is one of the 385 (4,000.76 against 4,003.10 km²). The research file states the exceptions beside its claim; the three help pages and CLAUDE.md do not.
  - Size: under 1 % of the case, so "nearly always a larger basin" is true and the shares beside it ("about two thirds", "one in seven") hold as written.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/active/progress.md:39 — private text, kind: the name of a private repository, in a tracked file of a public repo.
  - **Rule:** none

## The round 1 fixes, checked

- **The fingerprint covers what the results use.** The script reads `source` and `upstream_area_ha` from the tree, `local_area_ha` and `shared_area_ha` from the area table, and the polygon's id, segment, `area_ha` and `shared_ha` from the polygon table; `q_tree` holds all of them. No polygon is on a segment missing from the stream network, so none that is used falls outside a group.
- **It is stable and it moves.** For one group (SALR): the same md5 on two connections, one with hash joins, sequential scans and parallel workers turned off; another md5 when one segment's area moved by 1e-6 ha. Each `ORDER BY` ends on a unique key, and the groups are sorted bytewise. `concat_ws()` would not tell a missing `area_ha` from a missing `shared_ha`, but neither column holds a null in the 3,245,453 rows.
- **`was` and `now` are the same pairs.** Both calls take the same segments in the same order. Recomputed apart from the script's own read: 4,053 as published, 1,773 under the rule, 0 with the tree's area throughout; 2,642 mended, 1,411 left, 362 added. 1,290 of the 1,411 lie between two segments on polygons of their own codes, so "most of them" holds; all 362 pair a segment in the case with one outside it.
- **No name is shadowed.** `scripts/temp_baseline_lib.R` defines only `tb_*` names at top level, and none of the other three sourced files or the script defines one.
- **`planning/active/findings.md`:** 3,685 and 441 by the published area reproduce.
- **`Rplots.pdf`** is out of the tree and ignored.

## Checked, no finding

- Every number in the research files, help pages, `CLAUDE.md` and `NEWS.md` against `data/checks/segment_lut_area.txt`: they agree.
- The live digests: discharge 512 parts, air temperature 322, catchment 246; the discharge and catchment ones are those the report names.
- `wet_catalog_verify()` and `wet_catalog_digest()`: code unchanged; no rows given returns no rows, as the help says.
- `test-wet_catalog.R` (22 blocks), `test-segment_lut_area_lib.R` (7), `test-segment_traits_lib.R` (17), `test-air_publish_lib.R` (9): no failure, none skipped.
- Added lines searched for host names, home paths, addresses, credentials, remote-shell recipes and private repository names: only the finding above, and the script's database defaults, which the other scripts use.
- `scripts/segment_lut_area.R` was not run in full, with or without its planted error.
