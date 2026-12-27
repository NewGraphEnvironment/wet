# Code review, round 3 (#366)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of the 14 H3s under "Mechanisms" (tables skipped, very long lines cut short), and 10 more sections: "Do not edit files a long test run is reading", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it", "Secrets in Committed Files", "Firewall Defaults", "Credentials", "Gitleaks pre-commit hook", "\"Public bucket\" ≠ listable: GetObject vs ListBucket". 15 headings not read.
- `code-check-r.md`: 22 sections, long lines cut short: regenerated binaries, testthat's failure snapshots, tests that silently do not run, tests under `R CMD check`, `R CMD build` and top-level directories, database driver values, `::text` values, Postgres row order, `clusterApply()`, `ifelse()` with an all-NA test, `match()` and NA, `system2()`, a fetcher's test helper, a `function(...)` mock, helper between roxygen and function, duckdb and `icu`, `sort()` and `order()`, `c(name = x)`, naming an artifact by a hash, `[[` on a named atomic vector, `paste()` with zero length, `$` partial matching. About 115 read as headings only.
- `code-check-spatial.md`: 5 sections, all on the FWA: `upstream_route_measure`, main flow and edge types, lookup area and side channels, codes and places, a main stem's downstream end. The rest read as headings only.
- `code-check-shell.md`: 2 sections: "Git plumbing calls whose default answers a different question", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". The rest read as headings only; the diff adds no shell script.

index, diff and changed files read from file (the changed files through the diff, and in the checkout where a definition was needed)

## The mechanism

Two assumptions produced the earlier findings.

1. **A statement is taken to hold for a wider set than the one it was measured on.** The set here is defined by watershed code, and the prose often restates it by place. Both findings below are of this kind: one about where the segments are measured, one about how many connections a run opens.
2. **A scripted text edit is taken to have changed only what it was aimed at.** Checked for every file it could reach; nothing further is lost or doubled (below).

## Findings

- **[severity: fragile]** NEWS.md:3 — "On 53,833 main-flow segments (1.2 %) the published upstream area, and the flow that rests on it, are measured further down the river than the segment" is said of all of them, by place. The branch's own count says otherwise for some: `data/checks/segment_lut_area.txt` has the lowest segment carrying the polygon's code below the segment for 52,764, above it for 578, and on no segment of the line for 491, and `planning/active/findings.md` says of the 578 that "measured further down the river" is "true by code and not by place". `research/catchment_traits_segments.md` states the exception. `NEWS.md` is the public changelog and carries neither the exception nor "by code". The three help pages and `CLAUDE.md` write "coded further down the river", which holds for all 53,833.
  - The same wording is at research/discharge_publish.md:133 ("coded below the segment, so the flow is the river's further down") and research/catchment_traits_segments.md:19 (the `log_area` row), but each points to the section that states the exception.
  - Size: 578 is 1.1 % of the case, and their gaps are small (quartiles −0.1 %, 0.2 %, 1.2 %). "Coded further down the river", as the help pages have it, is true as it stands. This is the kind of claim round 2 fixed in the help pages; that round did not list this line.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** scripts/segment_lut_area.R:26-27 and :159 — The header says the database is read "on four connections beside the parts", and `planning/active/task_plan.md`:60 sets "four at most". The code does not hold it to four. The cluster has 7 workers, and `clusterApplyLB()` gives a worker its next job as soon as it is free, so each of the three that read the parts goes on to `pg` jobs and opens a connection of its own. That is up to 7, and the main process's `conn` stays open beside them.
  - Evidence: a stand-in with the same shape (7 workers, 3 longer jobs, then 246 short ones) ran `pg` jobs on all 7 workers. The real script was not run.
  - No count is affected. It matters to whoever relies on the limit to protect a shared database. The same sentence gives "one to two minutes", where the brief for this review gives 3 minutes for a full run; no run log here settles which.
  - **Rule:** code-check.md "A proxy is not the property"

## Scripted text edits, each file against its earlier version

- `planning/active/task_plan.md` against 3613db10: the 11 decisions are back word for word. What differs is the pointer sentence, the owner's four answers in place of the open questions, the boxes for the answers not chosen taken out (which the file says), and the ticks.
- `planning/active/findings.md` and `progress.md`, every line removed by each of the six later commits: each was replaced on purpose, none lost.
- `CLAUDE.md`, `NEWS.md`, `research/README.md`, both research files, `_pkgdown.yml`, `.gitignore` against the merge-base, word by word: only insertions and the intended replacements.
- `R/` against `man/`: regenerating the help pages in a separate worktree changes nothing.

## Checked, no finding

- Every other number in the research files, help pages, `CLAUDE.md`, `NEWS.md` and `planning/active/findings.md` against `data/checks/segment_lut_area.txt`: they agree, and the report's own tables add up (edge types, sources, falls, polygons, the 71,402).
- How the lookup is made ("the polygon that carries its own two watershed codes", else "the polygon the segment's midpoint lies in"): as the fwapg fork's load script does it.
- `?wet_catalog_verify` against the function: each `reason`, the order of the rows, no error on an unreachable file. `?wet_segment_monthly`: the function does not return `runoff_mm`, and "The recipe" is a section of `?wet_segment_traits`.
- `tb_frame_read()` recomputes the frame's key over its content, and the script calls it with the right folder.
- The planted error's report: two checks fail, as `progress.md` says.
- `test-wet_catalog.R` (22 blocks), `test-segment_lut_area_lib.R` (7), `test-segment_traits_lib.R` (17), `test-air_publish_lib.R` (9): no failure, no error, none skipped. `pkgdown::check_pkgdown()` finds no problem.
- Added lines searched for home paths, host names, network and email addresses, credentials and the names of private repositories: none found, bar the script's database defaults, which the other scripts use. The other repository `planning/active/` names is public.
- `scripts/segment_lut_area.R` was not run in full.
