# Review round 6: the merge of origin/main (v0.13.0) into the branch (53f15604)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). The rule that bears most on this diff is in "A fix lands in one of two callers that share a harness": after a merge, grep main's added lines for the old form of an invariant the branch changes. No `## Rules that stand alone` or Security sections were read. None apply to a NEWS and prose merge.
- code-check-shell.md: two headings read, "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "A failed `git fetch` leaves the comparison you make next reading stale refs". The rest (about 160 headings) were not read: they cover tools this diff does not use.
- code-check-r.md: no headings read. The merged tree adds no R code to origin/main: `git diff origin/main 53f15604 -- R man tests DESCRIPTION NAMESPACE _pkgdown.yml` lists only `man/figures/readme-pick.png`.
- code-check-spatial.md: no headings read, since there is no spatial code in the resolution.

## What was checked

1. **NEWS.md as resolved.** The headings run `# wet (development version)` (line 1), `# wet 0.13.0` (line 5), `# wet 0.12.1` and so on. The branch's bullet is the only thing under the development heading. Main's 0.13.0 section matches origin/main byte for byte: `git diff origin/main 53f15604 -- NEWS.md` adds only the top four lines. `# wet 0.13.0` appears once, and the merged tree has no conflict markers (`git grep` for `<<<<<<<`, `>>>>>>>` and `=======` found none).
2. **DESCRIPTION and CITATION.cff.** Both are main's as they stand (Version 0.13.0, Date 2026-12-16), and the merge does not change them. The branch's "No function changed" still holds against 0.13.0, because the merge adds no R code to main.
3. **CLAUDE.md, auto-merged.** The two sides edited separate paragraphs:
   - main: the catchment-traits paragraph, where `wet_db_load()` now loads the traits;
   - branch: the `wb_validate.R` bullet (`wb_share_snow.R`'s guard), the `wb_gauge_diversion.R` bullet (Amendment 2), the `wb_small_basin.R` bullet (Amendment 4) and the segment-discharge vignette's limits.

   Neither side's sentence contradicts the other's. No text outside the archives still says the traits are not loaded. The last such sentence ("`wet_db_load()` does not load it yet") was replaced on main.
4. **research/discharge_publish.md, auto-merged.** Main added one paragraph, "A dataset with no time column", in the Postgres section after "Cost of a load". The branch rewrote "What is published now" and the build-state sentences for the blended build now live. The added paragraph describes `wet_db_load()` on the traits. It makes no claim about which discharge build is live, so nothing the branch wrote is made stale, and the paragraph appears once.
5. **Main's added lines against the branch's invariants** (the "A fix lands in one of two callers that share a harness" check). I grepped `git diff d7e3573f origin/main`, archives excluded, for `768876badf`, `a0318b7`, `not yet live`, `owed`, `indicator`, `blended`, `042b51cc4a`, `live build`, `2026-11-15` and `upload`. The only hits are the catchment-traits lines. They cite `segment_traits_768876badf.txt`, which is correct: the traits tree was built on that run and is a different product from the discharge fit. The hits also say the traits were published on 2026-12-15. None of this contradicts the branch.
6. **Release convention.** `/gh-pr-merge` promotes `# wet (development version)` and bumps from 0.13.0. The NEWS layout matches the one main itself had before v0.13.0 (`git show 53f15604^1:NEWS.md`), so the release step finds what it expects.
7. **Base currency.** `git ls-remote origin` puts `refs/heads/main` at f2e660bf, which is the merge's second parent, so the merge took main's current tip.

Two things are outside this review. The `**Issues:**` header line of `research/discharge_publish.md` leaves out #274 although main's new paragraph cites it. That is main's own edit and not something the merge introduced. The test run is not covered either.

## Clean

No issues found.

index, diff and changed files read from file
