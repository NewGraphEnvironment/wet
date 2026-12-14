# Review round 8: round 7's fix and the startup enumeration (#227)

## Checklist read

- `code-check.md`, every H3 under `## Mechanisms`: A guard that fails toward pass; A fixture that
  cannot reach the failure mode; A proxy is not the property; Verification that reads its own
  output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that
  share a harness; Restore the bug and prove the guard fires; A shared working tree, and what
  generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are
  three different things; The probe is broken before the world is; Written data outlives the
  fix; Serialization loses meaning silently; One fact derived twice.
- `code-check-r.md`: "Rscript reads a script as it runs, so never edit a script while a run of it
  is in flight"; "`Rscript -e` supplies `--args` itself, so adding your own shifts every argument
  by one".
- Sources read: `R --help`, `Rscript --help`, `tools::Rd_db("base")[["Startup.Rd"]]`, and the
  argument loop of R's Unix shell front end (`$R_HOME/bin/R`), R 4.5.2 on macOS.

Probes ran in a detached worktree of HEAD (9030d8d8), removed afterwards. The "copy" is the
tracked script's lines through the end of the `--file=` guard, then
`cat("COPY RAN PAST GUARD\n"); quit(save = "no")`, so it carries the guard verbatim.

## Findings

- **[severity: bug]** `scripts/station_hydat_join.R:38-41` — The guard reads every word that
  starts `--file=` before the first literal `--args` as R's input, but R does not. Two things in
  R's own argument handling make R skip the `--file=` the guard read, while the guard still sees
  exactly one `--file=` naming the tracked script, no `-f` and no `-e`, so it passes and R runs
  something else (stdin, or a later `-f`):
  1. **Options that take their value as the next word.** `R --help` documents
     `--encoding ENC` with a space; the others behave the same way: `--max-ppsize`,
     `--min-nsize`, `--min-vsize` and `--max-connections` given without `=` consume the
     following word as their value. Probed:
     - `Rscript --max-ppsize scripts/station_hydat_join.R < copy` prints `COPY RAN PAST GUARD`
       (Rscript passes the option before the `--file=` it builds, so R takes the file name as
       the ppsize value and reads stdin);
     - `R --no-restore --no-echo --min-nsize --file=scripts/station_hydat_join.R < copy`, and
       the same with `--min-vsize`, `--max-ppsize` and `--max-connections`: each prints
       `COPY RAN PAST GUARD`;
     - `--encoding` is refused only by accident: R rejects `--file=...` as an encoding name
       before any code runs.
     - The consumed word can also be `--args`: `R --no-restore --no-echo
       --file=scripts/station_hydat_join.R --max-ppsize --args -f copy` prints
       `COPY RAN PAST GUARD`. The guard truncates at the literal `--args` and never sees the
       `-f`; R took `--args` as the ppsize value, kept processing, and the later `-f` won.
  2. **`--interactive` stops R's own argument processing** (the C loop breaks there, like
     `--args`, but the guard does not truncate at it). `Rscript --interactive
     scripts/station_hydat_join.R < copy` and `R --no-restore --interactive
     --file=scripts/station_hydat_join.R < copy` both print `COPY RAN PAST GUARD`.

  Why it matters: this is the same threat rounds 6 and 7 closed (a copy carrying the guard runs
  while the arguments name the tracked file), reachable through plain `Rscript` with one extra
  option. The guard tests a shape of the argument list (one `--file=`, no `-f`, no `-e`) as a
  proxy for "R's input is this file", and R's grammar has words that change which word is the
  input. A remedy that does not depend on enumerating R's grammar: require every one of R's own
  arguments (`args[-1]` before `--args`) to be one `--file=` or a member of a short allowlist of
  value-free flags (`--no-echo`, `--no-restore`, `--vanilla`, `--no-environ`, `--no-site-file`,
  `--no-init-file`, `--no-save`, `-q`, `--quiet`, `--silent`, `-s`, `--no-readline`,
  `--verbose`, `--no-restore-data`, `--no-restore-history`), refusing everything else.
  - **Rule:** code-check.md "A proxy is not the property" (also "A guard's scope, escape
    hatches, and remedies": the covered set is again one axis short)

- **[severity: fragile]** `planning/active/enumeration-startup.md:29` ("R's input options") — The
  enumeration states that R takes its input from exactly one of `-f`, `--file=`, `-e` or stdin
  and that "Rscript gives R one `--file=`", and enumerates only input options. It does not
  enumerate the options that consume the next word (`--encoding ENC` is in `R --help` itself;
  `--max-ppsize`, `--min-nsize`, `--min-vsize`, `--max-connections` behave the same) or
  `--interactive`, which ends argument processing. These are neither held, refused nor an
  accepted tradeoff, and they are the routes in the finding above. The startup half (`?Startup`)
  is complete for what lives in the repo: `.Renviron.<arch>`, `.Renviron`, `.Rprofile` and
  `.RData` are refused, `.Rhistory` is not code, and the rest is the R installation or the
  user's environment (accepted).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Checked and not a defect: `--file FILE` with a space (R warns about the unknown option `--file`,
ignores `FILE`, reads stdin; the guard sees no `--file=` and refuses); `-fFILE` (unknown option,
ignored; R runs the `--file=` the guard checked); abbreviations such as `--fil=` (unknown, ignored;
refused for want of a `--file=`); `-g`/`--gui` (the shell front end consumes the next word but
accepts only `Tk` or `X11`); `-d`/`--debugger` (runs an arbitrary program: the user's environment).
The `ignore.case = TRUE` change to the `.Renviron.<arch>` match is correct.
