# Plan review for #293 (backlog move 36), run 2026-12-07 by a Plan agent, probed and folded in by the planning session

Blockers raised: 1
Owner forks: 1

Each finding below was probed before it was folded or declined.

- **Blocker B1, the plan named the private checker scripts in a public repo** (its pattern and one wording line spelled them). Reproduced by grep: lines 26 and 27 of the draft. Folded: every name in the pattern was written with a one-character class (the branch review found that still spells them to a reader; the pattern now lives outside the repo), the wording line says "the checker", the plan's own files are held by a grep before each commit and the new archive directory by the same grep after `/planning-archive`.
- **Gap G1, the pattern misses forms.** Probed: identifiers built on the repository's name always sit on lines the scripts already match; the pattern now takes any checker script. Another private repository's name stands in the issue 145 README (line 19, 7 lines in 4 files in the archive): written as Open decision 3 (the owner fork), recommended reword. The live `planning/backlog.md` names the repository or one of its checker scripts on 8 lines: declared out of scope in "Decided at the gate". "About eleven" in #282 against 8 in the pattern: the PR body reports which count it uses.
- **Gap G2, wording.** Probed and accepted: "staleness" misdescribes the check (the review's reading; the check also flags a file's age, as the branch review found); one phrase, "the research-file size and section check", used on all three lines. The issue 189 water-balance row's 16,210 is the check's count, not `wc -w` (17,681 for the same file), so the label keeps "the check's count". The issue 107 line ends "filed as a ... issue": wording given. The issue 145 README's line 18 names the repository's writing file with no repository word, so line 3's rewording would leave it dangling: reworded with line 3; a read-as-a-stranger box added.
- **Ordering O1, O2.** The greps run again after `/planning-archive`, over the new directory; both backlog boxes (the move's row and the batch's `Carried by` box) are named in "Owed at the end".
- **Scope S1, S2.** Under (a) the lines that stay (115 in 61 files) are named in the PR body and one follow-up issue is filed; the `CLAUDE.md` entry takes the section's form (heading, Why, How to apply). Probed: `research/README.md` is not touched by this move.
- **Counts.** Held: 8 and 123/69 and 141/85 and 4 and 924. Corrected: `/Users/<name>/` alone is 55 lines, not 54; the plan's explanation of the issue's 66/43 was unproven and is dropped.
- **Acceptance.** Added: a number-token and backtick-span comparison of old and new for each changed line; `git diff --stat` and `--word-diff` for `CLAUDE.md`.
- **Assumption not probed:** whether the repository `link#356` names is public (the plan leaves that line alone, as decided).

## Files the plan names

planning/backlog.md
CLAUDE.md
planning/archive/2026-10-issue-101-pcic-schema-read/README.md
planning/archive/2026-10-issue-110-articles-writing-convention/README.md
planning/archive/2026-10-issue-107-monthly-flow-article-chinook-windows/README.md
planning/archive/2026-10-issue-145-station-flow-retitle-cite-writing/README.md
planning/archive/2026-10-issue-75-readme/README.md
planning/archive/2026-11-issue-188-small-basin-error/README.md
planning/archive/2026-11-issue-189-research-around-current-state/README.md
planning/archive/2026-12-issue-189-water-balance-method/README.md
