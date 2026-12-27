# Backlog sweep, 2026-12-22 (#369)

## Outcome

The pass placed the two issues filed since the last one, so all 45 open issues sit in a move, a single, an umbrella or this sweep, and closed none. #370 (the shipped province run, lost with the worktree it was built in) and #368 (the discharge build's code check, which stops on files no segment table reads) are move 48, filed as #371, which waits on nothing and shares only `CLAUDE.md` with moves 25, 44, 45 and 47. Move 47 needs it first if its owner's answer has the flow tables change now, and move 44 if batch 56 rebuilds the fit. The review ran four rounds. A list of the scripts that need the older run was found short twice, so batch 61 now tells the builder to read the scripts instead; a round over all 160 claims the pass wrote then found three more errors, corrected in the file and in the bodies of #370 and #371.

## Measurement

- #370: the run key worked out from the code at 01ae2839 and the cached inputs' names is still `042b51cc4a`, so a rerun should reproduce the run. The loss is wider than the issue said: the fit's directory, the balance output and the segment tables went too, and batch 61 brings back all but the tables.
- The province run takes about 19 min from an empty directory, not the 14.6 min first quoted, which followed a smoke run that had made its layers. The scoring chain takes 10 min and the daily shape 1 min.
- #368: 37 files outside the exclusion list have changed since both table reports' commits, and none is sourced or called by the three table scripts. A check over every file would also name 91 unchanged since, among them the scripts that make the run and the fit, so batch 62's check is bounded to files added or changed since the tables.

Not checked by the review: the run key and what copies are held, since the inputs and the full runs are not on the machine it ran on; both rest on the plan session's measurement.

## Evidence

`findings.md`, "What was measured"; `review-round3.md`, the enumeration.

Closed by: the pull request for branch 369-backlog-sweep-2026-12-22
