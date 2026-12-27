## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), and "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it" (opening half). Not read: the other 22 of its 39.
- `code-check-r.md`: "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`normalizePath()` renames through a symlink and returns a missing path as it was", "Base `file.info()` has no inode column…"; in their opening parts only, "A `data-raw/` script must load the source tree, not the installed package", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument", "A library call that dispatches on a global option is not a pure function". Not read: the other 129 of 137.
- `code-check-shell.md`: "`git worktree prune` deregisters every missing worktree in the repo, not only yours". Not read: the other 76 of 77 (the diff holds no shell script).
- `code-check-spatial.md`: none read; the fixes call no spatial library. Not read: all 103.

index, diff and changed files read from file

## Findings

Neither finding makes today's list wrong: enumeration B finds no listed file behind any form the trace passes over.

- **[severity: fragile]** tests/testthat/helper-code_walk.R:48-62, :122-129, :164 — **the forms the last three rounds taught the trace are read in scripts only. Inside a function of the package they pass in silence, and no comment says so.** `walk_reach()` follows scripts with `walk_uses()` but hands the package's objects to `walk_wet()`, which uses `codetools::findGlobals()`. That skips strings, `::` and `:::`, the name after `$`, formulas and quoted code. No path or loader in an `R/` function is looked at either.
  - **Reproduced through the real test.** In a copy of the tree, one line was put inside `wet_source_pick()` (which `scripts/segment_output.R` calls), the copy was loaded, and "no listed file is one the tables are built from" was run. The control `wet_catalog()` fails the test, as it should. All of these pass it:
    - `do.call("wet_catalog", list())`, `match.fun("wet_catalog")()`, `wet:::wet_catalog()`, `asNamespace("wet")$wet_catalog()`, `purrr::map(1, ~ wet_catalog(.x))`
    - `read.csv("scripts/channel_scale_sites.csv")`, `source("scripts/channel_temp_rule.R", local = TRUE)`
    - `format()` on a class whose method sits in a listed file
  - In a script, all but the last are seen.
  - **The comments claim otherwise.** The "Not seen" list (:128-129) names only paths and names put together at run time and a separate process. Line :124 promises "the R/ files defining an object of the package that code reaches", and :47 "Every object of the package the objects in `entry` reach". `planning/active/progress.md:39` says the comment "names what it cannot see".
  - **Why it matters:** once a reached package function uses a listed file this way, the test stays green and a BUILD accepts a stale table.
  - **This is the earlier rounds' mechanism again.** Rounds 1 to 3 fixed one of the two walks and left its sibling. `walk_wet()` itself predates this branch; `walk_reach()` resting on it, and the "Not seen" list, are this branch's, and the list was reworded since round 3.
  - **Fix, tried in the copy:** collect every name and string from a function's formals and body, as `walk_uses()` does but without its refusal (columns named `source` are common in `R/`). The quoted, `do.call`, `match.fun`, `get`, `$`, `[[ ]]`, `::`, `:::`, formula and `quote()` forms are then all seen, and on today's code neither starting set gains a file. Paths and loaders need the `named` rule applied to reached `R/` functions as well; none holds one today. `walk_wet()` also derives the two temperature code lists, so either make the change for `walk_reach()` alone or rerun those tests. The smallest honest alternative is to say in "Not seen" that a package function is followed only by the names `findGlobals()` returns.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** tests/testthat/helper-code_walk.R:66-74, :82, :122-129 — **five forms in a script also pass and are not in "Not seen".** This is in the code and comments rebuilt since round 3. Each was run through `walk_reach()`:
  - a path with `..`: `source("scripts/../scripts/channel_temp_rule.R")`. The script is followed but recorded under that spelling, so it never matches the list; `readLines()` and `dget()` on it pass too. This contradicts "every path under scripts/ or R/ written whole as a string" (:66-67), as the doubled slash did in round 3. On a disk that ignores case, `source("Scripts/…")` does the same.
  - a method reached by dispatch, whether it sits in a listed `R/` file or in the script itself (`print.zzc <- function(x) wet_catalog()`, then `print(x)`)
  - a replacement function: `g(x) <- 2` gives the name `g`, never `g<-`
  - code held in a string and run by a function that is not a listed loader: `eval.parent(str2lang("wet_catalog()"))`
  - a bare file name after `setwd("scripts")`: `read.csv("channel_scale_sites.csv")`

  None is in the traced code (enumeration B). Fix: resolve `..` in `bare()`, and add the other four to "Not seen". Further lists of functions are not needed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## A. Every way R code can use a file under scripts/ or R/

Each cell is one line appended to a script in a copy of the tree, then `walk_reach()`. "Seen" means the listed file is reported.

### A1. A path crossed with a use (21 × 9 = 189 cells, all run)

The first two uses are `source(p)` and `sys.source(p, new.env())`. The next three are `lapply(p, source)`, `src <- source; src(p)` and `do.call("source", list(p))`. The last four, "another use", are `lapply(p, "source")`, `base$source(p)`, `dget(p)` and `readLines(p)`; they gave the same result as each other on every path.

| how the path is given | `source`, `sys.source` | handed on, renamed, `do.call("source")` | another use | passed cells named as not seen? |
|---|---|---|---|---|
| whole; `./` in front; doubled slash (3) | seen | stopped | seen | – |
| `file.path()` of literals; `base::file.path()` (2) | stopped | stopped | seen | – |
| whole, inside `here::here()` or `file.path(root, …)` (2) | stopped | stopped | seen | – |
| `scripts/../scripts/…` (1) | **passed** | stopped | **passed** | no: finding 2 |
| `../<checkout>/scripts/…` (1) | error, file not found | stopped | **passed** | no: finding 2 |
| `file.path(root, "scripts", …)`; `file.path("scripts", c(…))` (2) | stopped | stopped | passed | yes, a path put together at run time |
| `fs::path()`, `here::here()`, `system.file()` with pieces (3) | stopped | stopped | passed | yes, the same |
| `paste0`, `paste`, `sprintf` (3) | stopped | stopped | passed | yes, the same |
| a variable not assigned a whole path; `Sys.getenv()` (2) | stopped | stopped | passed | yes, the same; a variable assigned a whole path is seen where it is assigned |
| `list.files()`, `Sys.glob()` (2) | stopped | stopped | passed | yes, "a list.files()" |

By cell: 34 seen, 95 stopped, 2 errors, 58 passed. Of the 58 passed, 10 are the two `..` rows (finding 2) and 48 are covered by the comment.

Beside the grid:

| form | result | named as not seen? |
|---|---|---|
| `source(file("scripts/…"))` | stopped | – |
| `source("scripts/…", chdir = TRUE)`, `rmarkdown::render("scripts/…")`, `system2("Rscript", "scripts/…")` | seen | – |
| `system("Rscript scripts/…")` | passed | yes, a process of its own |
| `setwd("scripts")`, then a bare name; `source("Scripts/…")` | passed | no: finding 2 |
| a path inside a longer message string | not counted | right: it is no use of the file |

### A2. A package function used from a script (36 forms run)

| result | forms |
|---|---|
| seen (21) | direct; `::`; `:::`; `:::` with a quoted name; `$` with a name, a quoted name and a backticked name; `@`; `[[ ]]`; quoted; default argument; `do.call` quoted and unquoted; formula; `\(x)`; pipe; `->`; infix operator; `getFromNamespace()`; `with(ns, …)`; `eval.parent(quote(…))` |
| passed, named as not seen (3) | the name from `paste0()`, from `sprintf()`, from a loop over `ls()` |
| passed, not named: finding 2 (4) | replacement function; S3 dispatch; `eval.parent(str2lang("…"))`; `rlang::parse_expr("…")` |
| passed, not named: finding 1 (6) | a script calling a package function that itself uses a quoted name, a formula, a table of functions, `$`, a csv path or `source()` |
| not a use of one file (2) | `load_all()`: `R/` is followed by object; a function read back from an `.rds` |

S4 dispatch was not planted: the package defines no S4 generic, method or class, and it would pass as S3 does.

### A3. A function defined in a traced script (12 forms run)

Seen, 9: backticked name, `assign()`, an element of a list, defined under `if`, called through another function, `on.exit()`, `makeActiveBinding()`, `=` with `do.call(what = "gg")`, nested. Passed, 3: a name from `paste0()` (named as not seen); an S3 method and a replacement function (finding 2).

### A4. The same uses inside a function of the package (22 forms run through `walk_wet()`)

| result | forms |
|---|---|
| seen (4) | direct; default argument as a name and as a call; passed as a value |
| passed, not named: finding 1 (18) | quoted; `do.call`; `match.fun`; `get`; `asNamespace()$`; `asNamespace()[[ ]]`; `:::`; `::`; formula; `quote()`; `bquote()`; a constant list holding the function; a function built at load by another; S3 dispatch; `source()` of a script; the csv; an `R/` file hashed; a call shadowed by a local variable of that name |

An infix operator defined in a listed file is seen from a script. From a package function `findGlobals()` returns the operator's name, so by reading it is seen there too.

## B. The same cells against the code as it stands

Population: what the two starting sets reach. 63 paths (33 from the table scripts, 54 from the run and fit scripts): 16 scripts and 47 under `R/`, one of them the pattern `R/wet_shape_*.R` rather than a file. All 62 files were parsed whole and scanned, so functions nothing reaches are included.

| form the trace passes over | uses found | a listed file behind it? |
|---|---|---|
| a path under `scripts/` or `R/` built by `paste0`, `paste` or `sprintf` | 0; every such string is a message or a temporary table's name | no |
| `file.path()` giving such a path | 1, `R/wet_zone_soft.R`, its own file | no; that file is reached |
| `list.files`, `list.dirs`, `Sys.glob` | 18; 17 list `data/` or a cache, 1 is `Sys.glob("R/wet_shape_*.R")` in `scripts/wb_shape_daily.R` | no; no listed file matches the pattern |
| a path with `..`, or in another case | 0 | no |
| `setwd()` | 1, `scripts/wb_province.R`, a worker moving to the checkout's root | no |
| `system2()` | 3: git twice, an archive tool | no |
| a package object's name in quotes, inside `R/` | 14 | no; each is a condition's or an object's class |
| `wet::` or `wet:::` inside `R/` | 0 | no |
| `wet:::` in scripts | 43 uses, all seen by the trace | `wet_pcic_years` only, inside `routed_years_dir()`, which no traced script calls |
| `get`, `match.fun`, `asNamespace`, `eval`, `str2lang`, `do.call` with a string | 0 | no |
| `parse()` inside `R/` | 1, `R/wet_zone_soft.R`, parse data of its own file | no |
| formulas and quoted code inside `R/` | 5: four model formulas naming columns, one `local()` | no |
| replacement calls | 8: `diag`, `attributes`, `terra::crs`, `storage.mode`, `terra::values` | no; the package and the scripts define no replacement function |
| infix operators | `%in%`, `%||%`, `%*%`, `%%`, `%/%` | no; none is defined here |
| S3 or S4 methods | 0 registered in `NAMESPACE`, 0 defined in `R/`, 0 in the 16 scripts | no |
| a constant in `R/` built from another package object; other code run on loading | 0 of either | no |

Cross-check that does not use `findGlobals()`: `walk_reach()` was run with the package walk replaced by one that takes every name and string in each function's formals and body. It added no file to either starting set. The listed files reached stay the three named table exceptions and the three named fit exceptions.

Result: 0 listed files hidden behind a form the trace passes over.

## C. Every sentence in fixdiff, with its copies

| sentence | verdict |
|---|---|
| CLAUDE.md:125, `scripts/temp_baseline_traits.R` does not stop on the shipped run, builds another frame and rewrites its tracked report | right: it takes `wb_key_dir()` (:46) and compares it with nothing; the frame's key covers the run it names; it writes the tracked report (:324) |
| CLAUDE.md:145, `find … -maxdepth 3 -name upstream` | right: on a tree with one run in place and one set aside, it prints both |
| NEWS.md:3, "fails if it reaches a listed file" | right but for the six exceptions the test names, each with its reason. No reader is misled; not a finding |
| findings.md:54, "stops on another use of a known loader, and counts any string that is a whole path" | right for a loader's bare name; a loader named in quotes or after `$` does not stop it, as the helper's comment says. "Any string that is a whole path": not with `..` (finding 2), and not inside `R/` (finding 1) |
| progress.md:21, the last two of the three stop, the first does not | right: `scripts/temp_baseline_loggers.R:88`, `scripts/temp_baseline_own_line.R:96` |
| progress.md:37, "a known loader the trace cannot follow stops it" | right |
| progress.md:38, "any other use of a known loader's name stops the trace" | right with the same carve-out as findings.md:54; the carve-out is in the helper's comment. Not a finding |
| progress.md:39, review round 3 | right on what the round enumerated and found; "its comment names what it cannot see" is not right: findings 1 and 2 |
| progress.md, "Where the build stands" | accepted |
| research/water_balance_method.md:382, "built 2026-12-05, live since 2026-12-15" | right: the comparison report's build stamp, `research/discharge_publish.md:7` and `:178`, `NEWS.md:35` |
| helper :64-67, `names`, `loads`, `named` | right for a script, but for a path with `..`: finding 2 |
| helper :69-74, what stops the walk and what does not | right; `do.call("source")`, `match.fun`, `get` and the like also stop, which the comment leaves out, on the loud side |
| helper :82, the three spellings | right for those three |
| helper :122-126, what is returned, and `lists` | right for scripts; "that code reaches" is wider than the package walk: finding 1 |
| helper :128-129, "Not seen" | not complete: findings 1 and 2 |
| test :124, "a listed file named whole counts, whatever is done with it" | right for the planted lines, which are all in a script |
| test :132, "a function called through an environment" | right in a script; not in a package function: finding 1 |
| test :137, "followed, in each spelling" | right |
| test :143, "one of the known loaders used any other way stops the trace" | right for the 13 planted lines |

Copies elsewhere of a fact the fixes changed: `planning/backlog.md:1532` agrees on the baseline script. No other copy gives 2026-12-05 as the date of the upload. No other copy of the `find` command exists.

## Checked, no finding

- Both test files of this branch pass in a copy: 60 expectations and 25, 0 failed. The commit check at the end of `test-publish_own.R` skips there, because the copy is not a git clone.
- The names after `$` and `@`, the `named` rule and the loader rule do in a script what round 3 asked for.
- Private text: the lines added since round 3 were searched for home paths, ports, local addresses and remote access. Outside the earlier review file, nothing matched.
