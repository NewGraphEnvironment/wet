# Plan review for #307: move 41, the rest of the archived planning text (2026-12-19)

Blockers raised: 2
Owner forks: 2

One review by a Plan-type subagent against the parked draft. Its counts matched the draft's for internal names, local
paths, slash commands and host labels. Each finding below was folded into `task_plan.md`; those marked "checked" were
reproduced by a search or by reading the lines first.

| id | finding | verdict |
|---|---|---|
| B1 | the path example would misstate evidence on the two README lines that cite numbered worktrees | checked, folded: the checkout the old path names is kept |
| B2 | "numbers and code spans equal per line" cannot pass, since the removed text is itself a code span and holds digits | folded: removed spans are stripped as pairs, compared per hunk, with two hand-made failures |
| S1 | `planning/backlog.md` has 9 lines to reword, not 4 | checked, folded into decision 1: 14 lines in all |
| S2 | move 36's own archive was neither in nor out | folded: left out |
| S3 | this issue's own records add lines of the kinds being removed | folded into the archive box |
| G1 | closing the issues was unstated for 1(a) and 1(b) | folded |
| G2 | the 1(c) path skipped verification, commit and decision 4 | folded |
| G3 | the recount could not be reproduced for four classes | folded: every pattern added to the private memory note, stop if absent |
| G4 | "ask what is left" contradicted the defaults | folded |
| G5 | a fifth README holds a home-relative path | checked, folded: it names a config file, decision 2(b)'s class |
| 1(b) | no threshold for splitting the pull request | folded: one pull request |
| 2(a) | the further private name and the missed path forms were neither in nor out | folded: both in, config files in 2(b) |
| 2(b) | which names count, whether READMEs are included, what replaces a host label (an owner fork on the first two) | folded into decision 2 and the decided list; slash commands moved wholly to decision 4 |
| 3(b) | no commit for "existed when #301 was counted" | checked (91 archive directories), folded |
| A1 | a later sweep can write the names back into the backlog | folded: accepted |
| C1 | the rerun had no expected result | folded |
| C2 | the leak check missed added lines, commit bodies and posted text | folded |

Counts the review did not reproduce: local config files depend on how wide the search is (25 to 59 lines, a few in
READMEs), and it found more temporary-path forms (about 67 missed path lines in all). Every count in the plan is a
floor.

## Files the plan names

```
planning/backlog.md
CLAUDE.md
planning/archive/2026-10-issue-101-pcic-schema-read/README.md
planning/archive/2026-10-issue-103-routed-pcic-1981-2010/README.md
planning/archive/2026-10-issue-77-publish-snow-monthly/README.md
planning/archive/2026-10-issue-99-segment-daily/README.md
planning/archive/2026-12-issue-293-archive-tooling-names/README.md
planning/archive
```
