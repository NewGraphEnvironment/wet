# Review round 9: the closed set of R arguments (c1cfcd71, b8ab3158)

## Checklist read

- `code-check.md`, `## Mechanisms`: the prose of all fourteen H3s (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice).
- `code-check-r.md`: "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument by one" (its second paragraph: R's Unix front end rewrites a space in `--file=` as `~+~`).

Read for the probes: `$R_HOME/bin/R` (R 4.5.2, macOS arm64), the front-end shell script, its argument loop and its `exec`.

## Method

The guard section of `scripts/station_hydat_join.R` at 3fd7148d (line 24 up to `pkgload::load_all`) was copied into a scratch directory as `scripts/station_hydat_join.R` (guard, then `cat("RAN TRACKED")`) and `old.R` (the same guard, then `cat("RAN OLD")`): a stand-in for another version that carries this guard. Controls: `Rscript scripts/station_hydat_join.R` prints RAN TRACKED, exit 0; `Rscript old.R` is refused, exit 1. Nothing in the repository was edited apart from this file.

## The allowed flags

None of the thirteen flags makes R read more or read input from another place. In the front-end script, `--no-environ`, `--vanilla`, `--no-site-file` and `--no-init-file` only clear `R_ENVIRON`, `R_ENVIRON_USER`, `R_PROFILE` and `R_PROFILE_USER`. The rest pass to the binary unchanged and take no value. The front end splits and globs the words before `--args` (`exec "${R_binary}" ${args} "${@}"`, unquoted), but `commandArgs(FALSE)` gives the binary's argv after that splitting and globbing, so the guard sees the words R sees. The front end itself takes `-d`/`--debugger*` and `--arch`, which never reach the binary. A debugger is another program run in R's place (the same class as the environment, accepted), and `--arch` picks the binary, not the file.

## Findings

- **[severity: bug]** scripts/station_hydat_join.R:49-52: the guard checks the md5 of the `--file=` argument's text, but R does not open that text. It opens a path it decodes itself, so a planted file can let another script that carries this guard through. Probed with R 4.5.2. In each case below, `old.R`'s guard passes and RAN OLD prints with exit 0:
  - `--file=-` makes R read its code from stdin, with `interactive()` FALSE, while `tools::md5sum("-")` reads a file named `-` in the working directory. With a copy of the tracked script saved as `-`, both `Rscript - < old.R` and `R --no-echo --no-restore --file=- < old.R` run `old.R`. This is the route the brief asked about: `interactive()` FALSE while R reads input from somewhere other than the `--file=` file.
  - R's binary decodes `~+~`, `~t~` and `~n~` in the `--file=` path to a space, a tab and a newline (`unescape_arg`, the reverse of the front end's escaping), and `md5sum()` reads the literal name. With the tracked script saved as `x~+~y.R` and `old.R` saved as `x y.R`, `Rscript 'x~+~y.R'` runs `x y.R`. The same works with `~t~`.
  - R does not expand a leading `~` in `--file=`, but `md5sum()` does (it reads `$HOME/...`). With `old.R` at `./~/zz9.R` and the tracked script at `$HOME/zz9.R`, `R --file=~/zz9.R` runs the copy under `./~`. This was probed with `HOME` pointed at a scratch directory.

  The closed set fixed the option axis, but its one free element, the `--file=` value, carries R's own decoding, so the guard still checks a path rather than the file opened. Remedy, probed: require the literal value the refusal message already asks for, `identical(running, "scripts/station_hydat_join.R")`, in place of `length(running) != 1L`. That string has no `-`, `~` or escape, so R opens exactly the file the md5 reads. With that change the `-` and `~+~` routes were refused and `Rscript scripts/station_hydat_join.R` still ran. The md5 comparison could stay as a belt, or be dropped as redundant.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** scripts/station_hydat_join.R:24-26: `quit(save = "no", status = 1)` ends the user's interactive R session and throws away their workspace without asking. That includes the common case where the script is `source()`d (RStudio's Source button, or `source("scripts/station_hydat_join.R")`), and there a top-level `stop()` already halts the run cleanly. Probed: `keep <- 42; source("scripts/station_hydat_join.R"); cat(keep)` under `R --interactive` prints the refusal message, and the session exits before `cat`, with `keep` lost. The same session with a `stop()` inside `source()` halts that call and stays alive, with `keep = 42`. The comment's premise ("An interactive session does not halt on a top-level stop()") is true only of lines pasted or run one at a time, not of `source()`. So the fix turns the clean refusal a sourced run used to get into a lost session. Options: refuse with `stop()` when `sys.nframe() != 0` (a sourced run, as `code-check-r.md` notes) and keep `quit()` for top-level line-by-line runs only, or `quit(save = "ask")`. The owner should weigh protecting the outputs against the session.
  - **Rule:** none

No other defect was found inside the fix's lines. `args[-1]` drops the binary. An empty or missing `--file=` is refused through `md5sum()` returning NA. `setdiff()` compares whole words, not prefixes. A word before `--args` that the front end splits or globs reaches `commandArgs(FALSE)` as the binary saw it.
