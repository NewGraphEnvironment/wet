## Outcome

The backlog pass of 2026-12-14 placed the one issue the file did not: #312, the two station water temperature pointer
lines in `CLAUDE.md` and `research/README.md`, joined open move 37 (#294) as batch 50, which waits on move 43 (#313) for
the station count that move's re-read posted on #312. No new move, no closure proposed; #309 and #313 closed with move
43's merge before the pass landed and were written under "Closed and transferred". By the owner's answer at the plan
gate, moves 24 and 25 no longer wait on PCIC's answer on bulk reads (none had come by the date the owner set): their
state cells, batch 26's, 27's and 40's sections and the umbrellas #240, #241 and #291 say how PCIC's paths are read is
settled when each move is planned. The review found the pass had fixed copies of each changed fact from a remembered
list rather than a search; an enumeration over every tracked file and open issue body then found five lines outside the
backlog in no move's Touches, which the owner sent to a pull request of their own, #322. Four issues filed after the
report (#316, #317, #319, #321) are left for the next pass.

## Measurement

52 open issues frozen at the report, 52 placed (19 batch members, 12 umbrellas, 20 singles, #315); the re-list at the go
read 54, and again after move 43's merge 54 (#309 and #313 closed, #316, #317, #319 and #321 filed). `lanes` read 26
clashes before and after, so the fold changed no lane. Code-check ended on an enumeration after four rounds: 5 facts
changed, 32 copies found, each consistent or named in #322 or in move 24's or 25's Touches (`review-enumeration.md`).

Closed by: the pull request for branch 315-backlog-sweep-2026-12-14
