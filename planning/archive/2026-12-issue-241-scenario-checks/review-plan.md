# Plan review for #241 (2026-12-19)

Blockers raised: 4
Owner forks: 1

A read-only review of `task_plan.md` against #241, #4, #205 and the code, run before the baseline.
No request was made to PCIC and no pipeline script was run.

## Findings and verdicts

- **B1, Blocker: new tests could send real requests to PCIC.** `scripts/scenario_basis_lib.R`
  sources the shared reader into the global environment, so a stub placed in a test's environment
  is never seen. **Confirmed** (line 6 uses `source()`'s default). Folded into Phase 1.
- **B2, Blocker: a user-agent edit in `R/wet_pcic_fetch.R` stales two tracked checks.**
  **Confirmed** (`scripts/wb_term_diagnose.R` hashes that file into the cache key
  `scripts/wb_small_basin.R` reads). Folded: `R/` is left alone and the fetch run replaces the
  transport in the loaded namespace.
- **B3, Blocker: #205's grid reads cannot run once the fetch holds the lock.** **Confirmed** by the
  lock's design. Folded: they run first, in Phase 2.
- **B4, Blocker: rule 4's code reports less than its registered rule asks** (B by domain and flag,
  placed A by domain, the disagreeing outlets). **Confirmed** against the rule block and the
  verdict code. Folded into Phase 1.
- **G1, owner: decision 1's option (b) contradicted its default.** **Confirmed.** Folded into open
  decision 1 and a `listings` value of the fetch switch.
- **G2, Gap: a 404 is cached as "no series" for good.** **Confirmed** in `listing()`. Folded.
- **G3, Gap: an unattended run stops unnoticed.** **Confirmed** (no transient retry on the gridded
  path). Folded.
- **G4, Gap: `wet_pcic_fetch()`'s own retries are not paced.** Folded.
- **G5, Gap: the cache-only mode was underspecified.** Folded.
- **G6, Gap: relative log paths go with the detached worktree.** Folded.
- **G7, Gap: write-up items missed.** Folded into Phase 4.
- **G8, Gap: the member re-check's `T` was not runnable as written.** Folded as "How to get `T`".
- **O1, O2, O3, Ordering: commit before the rerun; review before the final reports; wait for the
  subsets before reading their headers.** Folded.
- **A1, Assumption: the temperature report does not name the shared reader's md5.** **Confirmed**;
  the md5 it takes is `scripts/temp_baseline_lib.R`'s, and it names a code commit. The plan's
  reason is corrected.
- **A2, Assumption: a 2,000-outlet sample of `rule4()` would stop on the pilot's markers.** Folded:
  the sample comparison is dropped for A3's check.
- **A3, Acceptance: reproduce rule 4's dry check on the pilot's 247 listings before the long run.**
  Folded into Phase 1.

The review verified the rule block unchanged since 4fd260e, the listing and file counts, that no
test reads `scripts/scenario_basis.R`, and that the publish scripts' file list already excludes the
files being changed. It could not verify anything needing the database, a byte-identical rerun, or
PCIC's behaviour.

## Files the plan names

```
scripts/scenario_basis.R
scripts/scenario_basis_lib.R
scripts/channel_scale_lib.R
scripts/pcic_coverage.R
scripts/pcic_coverage_map.R
scripts/channel_temp_compare.R
scripts/wb_term_diagnose.R
R/wet_pcic_fetch.R
data/checks/scenario_basis_20260717.txt
data/checks/pcic_coverage_20260717.txt
research/pcic_hydrology.md
research/pcic_scenarios.md
research/pcic_coverage.png
research/README.md
CLAUDE.md
NEWS.md
planning/backlog.md
```
