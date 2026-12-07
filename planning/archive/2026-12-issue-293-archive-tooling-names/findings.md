# Findings — Backlog move 36: Archived planning text that names internal tooling (#293)

## Issue context

Move 36's umbrella body (#293): batch 43, one member, #282 "Archived planning READMEs name internal tooling by repository" (body: several archived READMEs name an internal checker script and the repository that holds it, the latest added 2026-12-04; reword by what the check does and keep new archive READMEs to that wording). Gate decisions the issue leaves: the archive READMEs alone or every archived planning file with the local paths; where the wording rule is written down. No comments on #282 or #293 beyond the claim.

## The eight lines (2026-12-06)

Issue 101 README line 7 ("No ... convention covers it yet"); issue 110 README line 1 (title: "brought to ...'s writing convention"); issue 107 README line 56 (long line, carries the `kableExtra` claim); issue 145 README line 3 (long line); issue 75 README line 3 ("rewritten to ...'s readme convention"); issue 188 README line 34 (the staleness check's word and section counts); issue 189 research README line 19 (table header) and the 189 water-balance README line 11 (row label). The two long lines are read whole in Phase 1 before editing.

## Phase 1 measurements (2026-12-06)

By the plan's pattern, `planning/archive` before the edit: 8 lines in 8 files in READMEs, 123 lines in 69 files in all. After: 0 in READMEs, 115 lines in 61 files in all. Counting the other private name too: 119 lines in 62 files after (that name alone: 6 lines in 3 files).

10 lines changed in 8 READMEs. For each, the number tokens and the backtick spans (less the two script and file names removed) are equal before and after; the script went red on one digit changed by hand, then green on the restored file.

One choice made here: the plan gave "the check's flag after" and "the research-file check's count" for the two issue 189 lines, and also one phrase for all three check lines. The one phrase was used, since nothing earlier in the issue 189 research README names a check, so "the check" would have pointed at nothing.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The plan wrote each private name with one letter in a character class, and its grep used a word boundary: a reader still saw every name, and two spellings inside longer identifiers passed the grep (branch review, round 1) | Pattern kept outside the repo, described in words; bare-substring search. The pushed baseline commit 45dcf1b2 keeps the old spelling; history not rewritten. The Phase 1 commit, not yet pushed, was folded together with the fix (round 2) |
| The plan said none of the eight READMEs holds a local path, and that every other script name in the archive is this repo's own; both false (round 2) | Corrected, found short again (round 3), then cut |
| The search that counted the remaining lines is narrower than the words used for it (round 3) | Remaining counts are stated as floors; the follow-up issue lists the other forms without counting them |
