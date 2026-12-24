## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped; some long lines of the last seven cut at 700 characters), and "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it" (the last two in their opening parts). Not read: its other headings.
- `code-check-r.md`: "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default", "`normalizePath()` renames through a symlink and returns a missing path as it was". Not read: its other headings.
- `code-check-shell.md`: "`pwd` keeps typed case; key on `env pwd -P`". Not read: its other headings (the fixes hold no shell).
- `code-check-spatial.md`: none read; the fixes call no spatial library.

index, diff and changed files read from file

## Findings

Neither finding makes today's list wrong. No code the trace reaches uses any of these forms (enumeration B). Both are closed by wording in one comment.

- **[severity: fragile]** tests/testthat/helper-code_walk.R:153-156 — **the "Not seen" comment says code held in a string is seen when "a known loader runs it". That is false inside a function of the package.** This finding hits the last round's fix: `walk_package()`'s objects are read with `loaders = character()`, so `eval()`, `parse()` and `source()` neither stop the walk nor are followed there.
  - **Reproduced through the real test**, in a copy, with one line put inside `wet_source_pick()`. The control `wet_catalog()` fails "no listed file is one the tables are built from", as it should. `eval(parse(text = "wet_catalog()"))` and `eval(str2lang("wet_catalog()"))` pass it. The same two lines in a script stop the trace.
  - A reader who trusts the clause concludes that a package function evaluating text would be caught. It is passed in silence.
  - `planning/active/progress.md:40` ("Scripts and package functions are now read by one rule") holds for names, strings and paths, not for loaders. The helper's :74-75 does say nothing is stopped on there, which contradicts :155.
  - **Fix:** "unless a script runs it with a known loader". Stopping on loaders in `R/` is not the fix: `R/wet_zone_soft.R` calls `parse()` on its own file, and columns named `source` are common there.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/helper-code_walk.R:153-156 — **three more forms pass and are not in "Not seen".** Each was run through `walk_reach()`.
  - **A path in another case**, on a disk that ignores case: `source("Scripts/channel_temp_rule.R")`, `readLines("Scripts/…")`. It passes from a script and from a package function, and it passes the real test too. Round 4's finding 2 named this form. The fix resolved `..` but neither handled nor named this one, so progress.md:40, "what is still not seen … is written in its comment", is not right.
  - **What a script goes on to use when no known loader in a script loads it**: `testthat::source_file("scripts/a.R")` or `dget("scripts/a.R")` in a script, or `source("scripts/a.R")` in a package function, where the unlisted `a.R` sources a listed file. `a.R` is reported and the listed file is not. The comment on `walk_uses()` says so (:72-75); the list that states what `walk_reach()` misses does not, and its opening sentence promises "the scripts they load, each in turn".
  - **A package object not defined as `name <- value`, and code run when the package loads**: `"f" <- function()`, `g <- f <- function()`, `f <<- function()`, `assign("f", …)`, `if (…) f <- function()`, and `.onLoad()` or a bare call at the top of a file in `R/`. `walk_package()` skips them (:139), though :133 says "Each top-level object of the package". This axis was not in round 4's set. No such definition exists today: the only other top-level expressions in `R/` are a `NULL` and `"_PACKAGE"`, and there is no `.onLoad`.
  - **Fix:** add the three to "Not seen". No code change is needed.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## A. Round 4's set, rerun on 0c4ae19c

### A1. A path crossed with a use (21 x 9 = 189 cells)

Uses: `source`, `sys.source`; handed on, renamed, `do.call("source")`; and four other uses (`lapply(p, "source")`, `base$source`, `dget`, `readLines`), which agree with each other on every path.

| how the path is given | `source`, `sys.source` | handed on, renamed, `do.call` | four other uses | passed cells named? |
|---|---|---|---|---|
| whole; `./`; doubled slash; `scripts/../scripts/` (4) | seen | stopped | seen | - |
| `file.path()` of literals; `base::file.path()`; whole inside `here::here()` or `file.path(root, …)` (4) | stopped | stopped | seen | - |
| `../<checkout>/scripts/…` (1) | error, no such file | stopped | passed | yes, "taken from another directory" |
| `file.path(root, "scripts", …)`; `file.path("scripts", c(…))`; `fs::path()`; `here::here()` and `system.file()` in pieces; `paste0`; `paste`; `sprintf`; a variable; `Sys.getenv()`; `list.files()`; `Sys.glob()` (12) | stopped | stopped | passed | yes, "put together at run time" |

By cell: 40 seen, 95 stopped, 2 errors, 52 passed. All 52 are covered. Against round 4, the six `..` cells went from passed to seen; nothing else moved.

### A2, A3. Script forms (36 and 12) and the forms beside the grid

| result | forms |
|---|---|
| reported | every form round 4 saw, and now also: the replacement function (from the package and from a script), `source("scripts/../scripts/…")`, and a script calling a package function that uses a quoted name, a formula, a table of functions, `$`, a csv path or `source()` |
| stopped | `source(file("…"))` |
| passed and named | a name from `paste0()`, `sprintf()` or a loop over `ls()` (package function), from `paste0()` (script function); a function read back from an `.rds` (run time); S3 dispatch and an S3 method in a script (class); `eval.parent(str2lang("…"))`, `rlang::parse_expr("…")` (code in a string); a bare name after `setwd()` (another directory); `system("Rscript …")` (own process) |
| passed, not named | `source("Scripts/…")`: finding 2 |
| no use of one listed file | `load_all()`; a path inside a message |

### A4. Inside a function of the package (22 forms)

Reported, 21: direct; default as a name and as a call; passed as a value; quoted; `do.call`; `match.fun`; `get`; `asNamespace()$`; `asNamespace()[[ ]]`; `:::`; `::`; formula; `quote()`; `bquote()`; a constant list holding the function; a function built at load by another; `source()` of a script; the csv; an `R/` file hashed; a call shadowed by a local variable. Passed, 1: S3 dispatch, named.

### Added this round

All 48 script forms and those beside the grid were also planted inside a package function. They give the same result as in a script, but for `source(file("…"))`, which is reported rather than stopped, and the S3 method and `paste0()` name whose function is defined in the same body, which are reported.

| more forms | in a script | in a package function | named? |
|---|---|---|---|
| `eval(parse(text = ))`, `eval(str2lang())`, `parse(text = )` then `eval()`, `source(textConnection())` | stopped | **passed** | no: finding 1 |
| `readLines("Scripts/…")` | **passed** | **passed** | no: finding 2 |
| an unlisted script that sources a listed one, loaded by `source`/`sys.source` | reported | **passed** | not in the list: finding 2 |
| the same, loaded by `dget` or `testthat::source_file` | **passed** | not run | not in the list: finding 2 |
| `wet::f(x) <- v`, `names(f(x)) <- v`, `f(x)[1] = v`, `` `f<-`(x, value = v) `` | reported | reported | - |
| a whole path in a variable, then `source(f)`; `do.call("source", …)` | stopped | reported | - |
| an absolute path or one under the home directory | **passed** | not run | yes, another directory |

How a package object is defined: `f <- `, `f = `, a backticked name and `local({…})` are reported. A quoted name, a chained assignment, `<<-`, `assign()`, one under `if`, one put in an environment, `.onLoad()` and a bare top-level call pass: finding 2.

### `walk_uses()` cannot loop or fail here

Run with `loaders = character()` over 293 files (74 in `R/`, 111 in `scripts/`, 108 in `tests/testthat/`): 0 errors, 0 warnings, slowest file 2.7 s. `bare()`'s loop removes at least one path step from a matching string each time, so it ends. Eighteen hostile strings all ended (`..`, `../..`, `a/../../b`, `//..//..//`, `.../`, `NA`, empty, non-ASCII, 5,000 repeats of `a/../`), the longest in 7 s. `walk_package()` finds the same 333 objects in the same files as `walk_wet_files()`.

## B. The code as it stands

| starting set | paths | scripts | `R/` | listed files reached |
|---|---|---|---|---|
| the three table scripts | 33 | 11 | 22 | `scripts/discharge_publish_own.R`, `R/wet_segment_monthly.R`, `R/wet_db_load.R`: exactly `own_reached` |
| the seven run and fit scripts | 54 | 11 | 43 | `R/wet_station_daily.R`, `R/wet_station_list.R`, `R/wet_bcenv_daily.R`: exactly `fit_reached` |

- **Files against the older walk:** the same for both sets, none added and none lost.
- **Objects against the older walk:** tables 46 against 42, none lost. The four added are `wet_wb_fit`, `wet_share_fit`, `wet_wb_pooled` and `wet_wb_design`. The first two come from class names in quotes in `wet_wb_adjust()` and `wet_share_predict()`; the others follow from `wet_wb_fit`. Their files, `R/wet_wb_fit.R` and `R/wet_share_fit.R`, were already counted, so this over-reports and changes nothing. The run and fit set has 192 objects under both walks.
- **Passed forms in reached code:** all 62 reached files were scanned whole (the 63rd path is the pattern `R/wet_shape_*.R`). The result is line for line round 4's. The forms found are `list.files()` on data folders, `Sys.glob("R/wet_shape_*.R")` (it matches no listed file), git and an archive tool as processes, and one `setwd()` to the checkout's root. There is no built path to a file under `scripts/` or `R/` but one file naming itself, no `eval()`, `str2lang()` or `source()` in `R/`, no path in another case, no S3 or S4 method in `NAMESPACE`, and no package object defined another way. No listed file sits behind any of them.

## C. Every sentence in fixdiff

| sentence | verdict |
|---|---|
| progress.md:39, round 3's "its comment names some of what it cannot see" | right |
| progress.md:40, "189 cells", "70 forms", "62 files … scanned whole", "two findings, neither making the list wrong" | right: 21 x 9; 36 + 12 + 22; round 4's report |
| progress.md:40, the narrower walk "missed a quoted name, `wet:::`, `$`, a formula and any path" | right |
| progress.md:40, "read by one rule" | right for names, strings and paths; loaders differ: finding 1 |
| progress.md:40, "a path with `..` is resolved" | right for one that stays in the checkout; one that climbs out is "another directory" |
| progress.md:40, "what is still not seen … is written in its comment" | not right: findings 1 and 2 |
| progress.md:40, "No traced file uses one of those forms on a listed file" | right: B |
| progress.md:43, 5,772 expectations at f5f76627 | the full run was not repeated. The step from 5,765 agrees: between the two commits only this helper and its test changed, and `test-publish_own.R` goes from 52 to 59 |
| helper :73-75, no loaders for the package's functions; a script they load is seen through `named` | right |
| helper :83, four spellings are `scripts/a` | right |
| helper :121, `f(x) <- v` calls `f<-` | right, nested and `pkg::` forms included |
| helper :133-134, "Each top-level object of the package" | right for all 333 today; not for other ways to define one: finding 2 |
| helper :146-151, what is returned | right for scripts; "the scripts they load, each in turn" does not hold for one a package function loads: finding 2 |
| helper :153-156, "Not seen" | each form it lists does pass; the exemption is wrong for a package function (finding 1) and three forms are missing (finding 2) |
| test, `plant()`: "the first line of the first function in a file of R/" | right: in `R/wet_source_pick.R` that is `wet_source_pick()` |
| test, "inside a function of the package the tables call, in each spelling" | right for the seven spellings and two paths planted; the control line gives nothing |
| test, the rewrapped `own_unplaced()` call | same files, same result |

## Checked, no finding

- `test-publish_own.R` on this commit, in the checkout: 71 expectations passed, 0 failed, 0 skipped, 0 warnings.
- Private text: the lines the fixes add were searched for home paths, local addresses, ports, remote access and email addresses. Nothing matched.
