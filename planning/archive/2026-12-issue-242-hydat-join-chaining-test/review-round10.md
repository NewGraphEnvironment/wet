## Checklist read

- `code-check.md`, every H3 under `## Mechanisms`, prose read: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice".
- `code-check-r.md`, the sections whose index line names Rscript, commandArgs, source or interactive: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one", "`source()`ing a config into the render environment leaks it into the next render", "A `data-raw/` script must load the source tree, not the installed package".

## Scope

Round 9's fix (44b252e4): the `--file=` must be the literal `scripts/station_hydat_join.R`, and an interactive run with `sys.nframe() > 0` stops instead of quitting. Probed on R 4.5.2 (macOS) in a detached worktree at 44b252e4, removed afterwards.

## Probes

| Probe | Result |
|---|---|
| `scripts/station_hydat_join.R` a symlink to an identical copy | the md5 check now compares the path with itself (always equal), but `git diff --name-only HEAD` lists the script (typechange `T`): refused by the committed-code guard |
| `scripts/` a symlink to a directory holding copies | `git diff --name-only HEAD` lists every `scripts/` file the guard names: refused |
| case variant or other spelling of the path (`Scripts/...`, `./scripts/...`) | refused by `identical()` before R's decoding matters |
| `Rscript --file=scripts/station_hydat_join.R other.R` | two `--file=` values: refused |
| `R --file=scripts/station_hydat_join.R --interactive` | runs non-interactively, refused (`--interactive`) |
| `R --interactive --file=scripts/station_hydat_join.R` | nothing of the script runs |
| interactive `source()`, `sys.source()`, `eval(parse())`, `for (e in parse()) eval(e)` (stdin to `R --interactive`) | each stops at line 26; the session keeps its objects; outputs untouched |
| `R --interactive < scripts/station_hydat_join.R` | quits at line 28 |
| `R --interactive` on stdin, `.Last` that errors defined first | quit cancelled; the run continues and rewrites both outputs (below) |

## Findings

- **[severity: fragile]** scripts/station_hydat_join.R:28 — the top-level interactive route relies on `quit(save = "no", status = 1)` actually ending the session, and in interactive use R cancels a quit when `.Last()` signals an error (`?quit`: "If in interactive use there are errors in the .Last function, control will be returned to the command prompt"). Control then returns to the top-level input, and every later refusal is a top-level `stop()`, which an interactive session does not halt (the premise of this block). Probed end to end: stdin to `R --interactive -q --no-save --no-restore` holding `.Last <- function() stop("x")` followed by the script printed the refusal, `Error in .Last() : x`, then `Error: run scripts/station_hydat_join.R itself with Rscript, ... (not with --interactive)`, then ran `load_all()`, both candidate pairs and their verdicts, and rewrote `inst/extdata/station_sources/hydat_join_20261028.csv` and `data/checks/station_hydat_join_20261028.txt` (mtimes moved; bytes identical only because the tree was clean, and the committed-code refusal is a `stop()` too, so an uncommitted script or R/ edit would be written through the same way). The first attempt failed only by accident: duckdb's interactive "create the home directory?" prompt consumed the next stdin line; answered `no`, the run completed. The same holds for a session whose global environment defines `quit` (probed: `quit <- function(...) invisible()` lets the next line run), since the call is unqualified. Reach is low: both need the interactive session's own global environment to carry the object, which is close to the accepted `setHook`/`options` class; the caller may class it there. If not, `base::quit(save = "no", status = 1, runLast = FALSE)` closes both (`runLast = FALSE` skips `.Last`, and `base::` skips a masking `quit`). Round 9's question was whether every interactive route halts or quits before any output; this is the one route probed that does neither.
  - **Rule:** code-check.md "A guard that fails toward pass"

No defect found in the literal-path check itself: with the path fixed, R opens the file the committed-code guard later holds, and the symlink and case routes are caught there or by `identical()`.
