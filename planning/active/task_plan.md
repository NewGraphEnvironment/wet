# Task: Backlog move 36: Archived planning text that names internal tooling (#293)

**If we do it:** the planning archives read cleanly for an outside reader, and new archive READMEs keep to the same wording. **If we never do:** lines in archived planning files keep naming internal tooling that a reader of this repo cannot open, which is harmless but confusing.

Order: `planning/backlog.md`, move 36. One phase, one PR. Moves 33, 34, 37, 38 and 40 wait on this move, since each also edits `CLAUDE.md`.

Batch 43 (member #282, "Archived planning READMEs name internal tooling by repository"): one wording pass over the archive, no rerun and no code. Each line naming an internal checker or the private repository that holds it is reworded by what the check does. This is a public repo, so this plan names neither the repository nor its scripts, in any spelling: the search pattern is kept in a file outside the repo and described here in words. The plan's own files are held to that by a bare-substring search before each commit (Phase 1).

## Decided at the gate

No plan gate in this pane (the coordinator's plan gate reads this park, after a Plan review that found one blocker, now folded in). Decided here, mechanism only:

- **Reword by what the check does, never delete the evidence.** Each line keeps its numbers and its claim; only the name of the tool or repository goes. The checker's counts stay labelled as the checker's: its prose-word count is not `wc -w` (on one file it read 16,210 where `wc` reads 17,681), so a label like "prose words (the research-file check's count)" keeps the number meaning what it meant. One phrase for the check on all three lines that carry it: "the research-file size and section check" (it flags a file for its prose words and its issue-headed sections; "staleness" would misdescribe what its flag column holds).
- **The match is the repository word plus the checker and helper scripts the repository owns**, not every shell script in the archive: the other script names are this repo's own run scripts and stay.
- **A line naming a cross-repo issue stays as it is** (`link#356` in the issue 101 README and its kind): a different pass, and rewording it widens one wording pass into two.
- **A reworded line must still read alone.** The issue 145 README's line 18 names the same private repository's writing file by file name with no repository word, so the pattern does not match it; it is reworded with line 3 ("the writing convention"), or the first becomes a dangling reference.
- **`planning/backlog.md` is out of this pass.** It also names the repository and a checker (8 lines); it is the live order, rewritten by every sweep, and #282 is about the archive.
- **Width of the pass (answered on #293, 2026-12-07): (a), the eight archive READMEs**, plus the one line of the issue 145 README that names the writing convention by its file. The PR body says what stays (115 lines in 61 files at the plan; recounted at Phase 1), and one follow-up issue naming move 36 is filed for those lines, placed in no move.
- **Where the wording rule is written (answered on #293, 2026-12-07): (a), a `CLAUDE.md` entry** under "Working Conventions" in that section's form (heading, `**Why:**`, `**How to apply:**`): an archive README names a check by what it does, never by the tool or the private repository that runs it. Only `CLAUDE.md`, not `research/README.md`.
- **The other private name (answered on #293, 2026-12-07): (a), reword line 19 of the issue 145 README** with the other edits to that file.

## Phase 1: Reword the archive READMEs

- [x] Measure first and record before and after in the PR body, with the pattern: the repository's name as a whole word, or one of its checker and helper script names. Over the archive READMEs (8 lines in 8 files at the plan; #282's "about eleven" counted looser matches, so say which count the PR reports) and over `planning/archive` (123 lines in 69 files). Run it again before editing: a later archive README may add lines.
- [x] Reword each line by what the check does, per "Decided at the gate": the writing, README and research conventions become "the writing convention", "the README convention", "the research-file size and section check"; the issue 188 README's line becomes "the research-file size and section check read 1,727 prose words ..."; the issue 189 research README's column header "the check's flag after" and its water-balance row label "prose words (the research-file check's count)"; "No ... convention covers it yet" becomes "No shared convention covers it yet"; the issue 107 README's "filed as a ... issue" becomes "filed as an issue in the shared conventions". Read each line whole first (the issue 107 and 145 lines are long and carry other claims) and change only the name.
- [x] Hold it mechanically: `git diff --word-diff=porcelain` shows only the names and their connecting words changed; for every changed line a short script compares the number tokens (`[0-9][0-9,.]*`) and the backtick spans of old and new, ignoring the names removed, and they are equal; the pattern over the archive READMEs returns nothing; no other file under `planning/archive` is in the diff.
- [x] Read each changed README line once more as a stranger would, for a reference left with nothing to point at (the issue 145 README's lines 3 and 18 together are the case that was found).
- [x] Add the entry to `CLAUDE.md`'s "Working Conventions" in that section's form; `git diff --stat CLAUDE.md` shows insertions only and `git diff --word-diff CLAUDE.md` one block.
- [x] Before every commit of this branch, a case-insensitive search of `planning/active` for each private name as a bare substring (no word boundary; the list is kept outside the repo) returns nothing, so the plan's own files add no name.
- [ ] `/code-check` once over the diff.
- [ ] `/planning-archive`, then the same bare-substring search over the new `planning/archive/2026-12-issue-293-*` directory: it returns nothing (the archive step moves the plan's files in, and writes a README the rule covers too). Then `/gh-pr-push`, the PR body carrying `Closes #293` and `Closes #282`, outside any code span, the before and after counts, and what stays.

## Owed at the end (reported, done after merge)

- [ ] In `planning/backlog.md`: tick move 36's row (`done: <this PR's url>`) and the batch's `Carried by move 36` box with the same url (`/gh-pr-merge` step 9c may do both; read the diff to see it did).
- [ ] File the one follow-up issue for the lines that stay, naming move 36 and placed in no move.

## Validation

- [ ] Tests pass (none touched; the R package is unchanged)
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: the pattern over the READMEs and over the new archive directory returns nothing; the word diff shows only names changed and the number-token script finds no number moved; the counts before and after are in the PR body.

## Measured at the plan (2026-12-06)

Eight archive READMEs name the repository or one of its scripts. Across `planning/archive` (924 tracked files): 123 lines in 69 files by the pattern in Phase 1 (the repository word alone: 55 lines in 35 files; the issue's 66 lines in 43 files were taken two days earlier, before further archives landed, and I did not reproduce them). Local paths: 141 lines in 85 files (`/Users/<name>/` alone 55 lines, #282's 54 at its count); 4 of them in READMEs, none in the eight. The other `.sh` names in the archive (the run and load scripts) are this repo's own and stay.
