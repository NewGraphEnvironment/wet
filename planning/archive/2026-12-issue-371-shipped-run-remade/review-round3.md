## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), and 9 more headings: "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", ""Public bucket" ≠ listable: GetObject vs ListBucket". Not read: the other 16 of its 39.
- `code-check-r.md`: 28 headings (evidence blocks skipped): "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree…", "Tests that silently do not run", "testthat counts an uncaught error…", "A `skip_if_not()` skips only…", "`$` on a list partial-matches…", "arrow in R: grouped slice…", "`identical()` on two reader results…", "Under `R CMD check`, tests run…", "`sort()` and `order()` collate…", "`identical(-0, 0)` is TRUE…", "`deparse(body(f))` excludes formal defaults…", "`expect_gt()` and friends take no `info` argument", "`paste()` with a zero-length argument…", "Never name a durable artifact by a hash…", "`match()` treats NA…", "`expect_false(identical(x, y))`…", "`unlist()` prefixes…", "`tolerance` in testthat is RELATIVE…", "`[[` on a named ATOMIC vector…", "`data.frame()` recycles a scalar…", "`tempfile()` lives in the session tempdir…", "Rscript reads a script as it runs…", "`bind_rows()` of all-`NULL`…", "`system2(stdout = TRUE)` warns…", "`clusterApply()` returns `NULL`…", "`c(name = x)` keeps…", "`read.delim()` quotes by default…". Not read: the other 109 of 137.
- `code-check-shell.md`: 6 headings, two of them in their opening paragraphs only: "Git plumbing calls…", "An S3 multipart ETag…", "Over Tailscale SSH to a Mac…", "`git worktree prune` deregisters every missing worktree…", "`git diff a..b` compares TIPS…", "git pathspec excludes: use the long form". Not read: the other 71 of 77 (the diff holds no shell script).
- `code-check-spatial.md`: no section read; the diff calls no spatial library. Not read: all 103.

index, diff and changed files read from file

## What each token stands for

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| run key (directory name against the manifest's fit and balance `province_run`) | when the run was made: the input files' names, 15 code files and one csv | Not recomputed by `scripts/wb_run_published.R`. `upstream/` and the rasters are compared by nothing there; its header and report say so. The inputs' bytes and the software are the accepted gaps. |
| scoring md5 (the fit's, this tree's, the manifest's) | 5 scripts, the stations file, 9 `R/` files, the fit's decision files | `scripts/wb_shape_daily.R` and the shape code, `scripts/wb_fit_lib.R`, HYDAT. `fits.rds` is also compared by content. `aet_winner.txt`, `cv_aet-cfu.rds`, `shape_daily.rds` and `cv_shape_daily.rds` are held to something only through `WET_RUN_HELD`, and the report says which. |
| manifest (bytes and md5 per file, `built`, parts digest) | the live manifest's rows | The digest leaves out the fit's files, but every file read is checked at both ends and `built` is compared. Rows with no flow are unpublished and held by count, from this run's own balance report. |
| `walk_reach(table_scripts)` | names, strings and literal `source()` paths in the scripts' parsed code; package objects followed by `findGlobals()` | A name after `$` or `@` (finding 1); loads and reads in other forms (finding 2). It covers `R/` and `scripts/` only, as the guard does. |
| `walk_reach(fit_scripts)` | the same, from the seven scripts behind the run and the fit | The same. |

## Findings

None makes today's list wrong. Both starting sets reach exactly the named exceptions among the 75 listed files, and a BUILD would stop on 0 files from either table's commit. Findings 1 and 2 were run in a copy of the tree, by appending the line to a traced script and reading which listed files `walk_reach()` then reports.

- **[severity: fragile]** tests/testthat/helper-code_walk.R:95 — **a function called through `$` is no longer seen.** This came in with round 2's fix: `if (f %in% c("$", "@")) return(walk(e[[2]]))` drops the name on the right, which round 1's version collected.
  - Two planted cases pass in silence although a listed file is used: `ns <- asNamespace("wet"); ns$wet_station_list()`, and `lib <- new.env(); sys.source("scripts/pcic_routed_lib.R", lib); lib$unused()`, where `unused()` calls `wet_station_list()`. The trace follows the `sys.source()`, then never learns that the library's function is called. `lib[["unused"]]()` is seen.
  - Loading a script into an environment and calling it as `env$fun()` is a form in use here: `scripts/segment_group.R:126`, `scripts/wb_zone_candidates.R:446`, `scripts/runoff_products_compare.R`, `scripts/geoglows_crosswalk.R`.
  - Why it matters: once a traced script does this, the test stays green and the BUILD accepts a stale table. The comment at :64 ("every name in it") is false for these names.
  - Nothing is hidden today: none of the 1,071 names after `$` in the traced code is a package object, and no call there has a `$` head.
  - Fix, tried in the copy: add `as.character(e[[3]])` to `nms` before `return(walk(e[[2]]))`, without testing it against `walk_loaders`. Both planted cases are then reported, and `test-publish_own.R` still passes (52 expectations; its last test skips there because the copy is not a git clone).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/helper-code_walk.R:73, :81, :102 and the comments at :68-72 and :121-122 — **some loads and reads still pass unseen, and the comments say otherwise.** This is again in the code rebuilt after rounds 1 and 2. The guard rests on two fixed lists, of loaders and of functions that call by name. Each of these uses a listed file and is neither reported nor stopped:
  - a loader's name in quotes, handed to another function: `lapply(f, "source")`, `sapply(f, FUN = "source")`, `Map("source", f)`, `lapply(f, "sys.source", new.env())`, `lapply(f, "parse")`. The comment excepts the string "source" but not the other names;
  - `dget(f)`, `getFromNamespace("source", "base")(f)`, `base$source(f)`, `eval.parent(str2expression(readLines(f)))`, `testthat::source_file(f)`;
  - `source("scripts//channel_temp_rule.R")`: followed, but recorded with the double slash, so it never matches the list;
  - a listed `.R` file read as text or hashed (`readLines()`, `tools::md5sum()`), because `data_file()` leaves out `.R`;
  - the listed csv, with its path made by `paste0()`, `sprintf()` or `file.path(".", "scripts", …)`.

  The "Not seen" list at :121 names only a function name put together at run time and a script run as its own process. `planning/active/progress.md:37` ("a load the trace cannot follow stops it"), `:38` ("any other mention of a loader stops the trace") and `NEWS.md:3` ("so a file wrongly listed as unread fails it") claim more than the trace does. None of these forms is in the traced code today (enumeration A).

  Fix that depends on no list of loaders: count any string in a traced script that is exactly a listed path, after dropping `./` and doubled slashes, as reached. That catches every form above whose path is written whole, and it holds today: the only such string is `scripts/discharge_publish_own.R` in `scripts/segment_daily_output.R`, already an exception. Add the joined paths to the "Not seen" list and bring the three sentences down to it. Adding more function names to the two lists would leave the same gap for the next form.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:145 — **the command that lists a worktree's province runs misses the set-aside ones.** `find <worktree>/data/wb -maxdepth 2 -name upstream` finds `data/wb/<key>/upstream`. A run set aside as `data/wb/_pre266/<key>/upstream`, the layout line 124 describes, is one level deeper. Run on a tree with one of each, it printed only the first. The sentence is there to stop a run being deleted with its worktree, and an empty answer reads as "no runs here". Fix: `-maxdepth 3`.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** planning/active/progress.md:21 — **`scripts/temp_baseline_traits.R` does not stop on another run.** The line says the baseline's three scripts "stop on another run". `scripts/temp_baseline_loggers.R:88` and `scripts/temp_baseline_own_line.R:96` do. `temp_baseline_traits.R` takes whatever `wb_key_dir()` finds (:46), compares it with nothing, and writes a new frame and the tracked `data/checks/temp_baseline_frame.txt` from it. `planning/backlog.md` (batch 61) says so: it "would build a frame on the shipped run without a word". With `042b51cc4a` now in place that is what a rerun from the main checkout does, so this is the one script where the reader most needs the warning. `CLAUDE.md:125` lists the scripts without saying which stop. Fix: correct the line, and add to `CLAUDE.md:125` that `temp_baseline_traits.R` does not stop.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** research/water_balance_method.md:382 — **the wrong date for the publish.** "identical to those published from the original on 2026-12-05": that is when the build was made (the manifest's `built`), and nothing was uploaded then. `research/discharge_publish.md:3` reads "2026-12-05 (the blended BUILD, nothing uploaded…)", its lines 178 and 193 and `NEWS.md:35` say "live since 2026-12-15", and the live manifest's Last-Modified is 2026-12-15. A reader asking which values were live between those dates gets the wrong build. Fix: "built on 2026-12-05 and live since 2026-12-15".
  - **Rule:** code-check.md "Documentation Staleness"

## A. Every mention of a function that can load or run code

Counted in the parsed code of what the trace reaches from both starting sets: 16 distinct scripts and the `R/` files they reach. "Followed" means its file is added to the trace.

| mention | in the 16 scripts | in the reached `R/` files | trace | can it hide a listed file today? |
|---|---|---|---|---|
| `source("scripts/….R")` | 17, all literal: `segment_daily_output` 4, `segment_output` 3, `wb_cv_lib` 3, `wb_output` 2, `wb_aet_compare`, `wb_pooled_test`, `wb_shape_daily`, `wb_stations`, `wb_validate` 1 each | 0 | followed | no |
| `source` as a column (`x$source`) or the string "source" | 27 and 3 | 42 and 6 (columns and variables in the segment, station and load readers) | passed | no: each is a column or variable |
| `sys.source`, `tb_take`, `str2lang`, `str2expression`, `eval`, `evalq`, `eval.parent` | 0 | 0 | first two and `eval`, `evalq` followed or stopped; the others passed | no, none present |
| `parse` | 0 | 1 (`R/wet_zone_soft.R:73`, parse data of its own file, to hash it) | passed: `R/` is walked for names only | no: runs nothing |
| `load_all` | 8 | 0 | passed | no: it loads `R/`, which the walk follows by object, and nothing but constants runs on loading |
| `requireNamespace` | 0 | 11 (duckdb, climr, tidyhydat, cd) | passed | no: other packages |
| `library`, `loadNamespace`, `attach`, `dget`, `load` | 0 | 0 | passed | no, none present |
| `readRDS` | 17 | 0 | passed | no: samples, upstream means, stations, fits, cross-validation and shape objects; data, no functions |
| `do.call` | 17 | 10 | passed | no: unquoted `rbind`, `paste` and `order` |
| `get`, `match.fun`, `getFunction`, `callr` | 0 | 0 | stopped where given a loader's name | no, none present |
| `system2` | 2 (git) | 1 (bsdtar) | passed | no |
| `clusterCall`, `clusterApplyLB`, `makePSOCKcluster` | 1 each (`scripts/wb_province.R`) | 0 | passed; the functions handed over are walked | no: the workers run `setwd()` and `load_all()` |
| `local()` | 1 (`scripts/pcic_routed_lib.R`) | 1 (`wet_dem_glo90`); 10 more are a variable of that name | walked, unquoted code | no |
| `with`, `within` on quoted code | 0 | 0 | — | no, none present |

Result: 0 mentions hide a listed file in the code as it stands. The gaps in findings 1 and 2 are for code not yet written.

## B. Every file on `publish_own`, by a means other than `walk_reach()`

Size: 75 files (17 under `R/`, 57 scripts, 1 csv). Method: every object each listed file defines, searched for as a token in the parse data of every non-listed file the two sets reach; for the scripts and the csv, also every `source()` call and every string naming them.

- **`R/`, 11 files with no token anywhere:** `wet_air_daily`, `wet_catalog`, `wet_departure_carry`, `wet_logger_daily`, `wet_pcic_fetch`, `wet_pcic_monthly`, `wet_runoff_monthly`, `wet_segment_daily`, `wet_segment_traits`, `wet_temp_daily`, `wet_values_compare`. Not reached.
- **`R/`, the 5 named exceptions and one near miss:**

| file | tokens | reached? |
|---|---|---|
| `wet_segment_monthly` | `scripts/pcic_routed_lib.R:16`, `:80` | yes, named (tables) |
| `wet_db_load` | none direct; through `wet_segment_monthly`'s `wet_timebase()` | yes, named (tables) |
| `wet_station_daily`, `wet_station_list`, `wet_bcenv_daily` | `scripts/wb_shape_daily.R:329` and the two readers it reaches | yes, named (fit). The value goes to `chinook` in `cv_shape_daily.rds` (:370) and the report, not to `shape_daily.rds` (:360-364) |
| `wet_pcic_years` | `scripts/pcic_routed_lib.R:234`, inside `routed_years_dir()` | no: only `departure_pcic`, `departure_site` and `gauge_monthly_compare` call that function |

- **57 scripts:** the 17 `source()` calls name one of them, `scripts/discharge_publish_own.R` (named). The other token hits are common local names (`stamp`, `git`, `fmt`, `pct`, `num`, `md5`, `score` and the like) defined in the using file or in `scripts/wb_cv_lib.R`. Not reached.
- **The csv:** named by no traced file. Not reached.

Result: 0 listed files reached beyond the named exceptions, for both starting sets.

## C. Every sentence the diff wrote or changed

Grouped by passage; every sentence of a passage was read. "Right" means checked against the code, the report, git or the live manifest. Not checkable here: what another machine's `data/wb` holds, md5s of files there, run times and full-suite totals; these were checked against each other only.

**CLAUDE.md** (4 passages)

| line | verdict |
|---|---|
| 41, `scripts/wb_run_published.R` | right |
| 124, what each place holds | not checkable here for the machine with the full runs; agrees with `progress.md:27`. The bundle kept elsewhere is of `768876badf`: right |
| 125, a script tied to a set-aside run | right as a recipe (`wb_key_dir()` and `trait_run_dir()` read direct children only, and list links); it does not say that `temp_baseline_traits.R` runs on without stopping: finding 4 |
| 145, removing a worktree | not right: finding 3; the rest is right, but the date of the loss is not checkable here |

**NEWS.md** (1 bullet, 3 claims): the run identical, right; 41 files, right; "so a file wrongly listed as unread fails it", wider than the trace: finding 2.

**research/water_balance_method.md** (2 passages): the Verified line, right; the #76 bullet, right (246 samples, versions, one report differing by its code commit) but for the publish date: finding 5.

**data/checks/wb_run_published_20260717.txt:** right: 271 = 246 + 1 + 24; build, wet commit, parts digest, run and scoring md5 equal the tracked publish report's; 112921ef was the last commit to touch `R/` or `scripts/`, and still is.

**scripts/wb_run_published.R, scripts/wb_run_published_lib.R** (headers and comments): right, each refusal and comparison found in the code.

**scripts/discharge_publish_own.R** (the note and 8 group comments): right.

**tests/testthat/helper-code_walk.R**

| lines | verdict |
|---|---|
| 47, 126-129, 143 | right |
| 64-66, "every name in it" and "every string" | not right for names after `$` and `@`: finding 1 |
| 68-72, any other mention of a loader stops the walk | not right for a quoted loader other than "source": finding 2 |
| 118-123, what is reached and "Not seen" | the list of what is not seen is short: finding 2 |

**tests/testthat/test-publish_own.R**

| lines | verdict |
|---|---|
| 49, 56-64, 71-72, 74-75, 84, 89, 106-124, 145, 150, 163, 179 | right |
| 66-68, "the publish code's guard is what notices a change" | right for the run's code and the daily shape; the scoring files are also held by the scoring md5, which the BUILD checks. No reader is misled |
| 131, "loaded any other way, it stops the trace" | right for the 14 planted lines, not for every way: finding 2 |

**tests/testthat/test-wb_run_published_lib.R:** right.

**planning/active/progress.md**

| lines | verdict |
|---|---|
| 5-10, 14-20, 22 | not checkable here for md5s, disk and versions; consistent with `CLAUDE.md`, the report and the commit times (0031f8b8 at 05:11 UTC, after the run's start at 05:08) |
| 21 | not right for `temp_baseline_traits.R`: finding 4; right for the rest |
| 24-26 | right against the report; 17 reports counted (10 variants, validation, comparison, pooled test, refit acceptance, shape, donor, output) |
| 27-29 | the move and the trial are not checkable here; consistent |
| 33-36 | right: 41 = 37 + 2 + 2, the same for both commits; 23 `R/` files by whole file, 19 with 7 scripts by function |
| 37, 38 | the counts right; "a load the trace cannot follow stops it" and "any other mention of a loader stops the trace" not right: finding 2 |
| 39 | right: 41 added in 8 groups, 0 files left from either commit |
| 41 | not checkable here (the suite was not rerun). The two test files of this diff pass in a copy: 52 expectations and 25, 0 failed |
| 43-45 | right as of its stamp (accepted) |

**planning/active/findings.md:** right: sixteen key files, none changed since 01ae2839; 37 files at 01ae2839 and at dcd81429 for both commits; `all.names()` leaves out the formals (run). Line 54, "stops on any other", is finding 2's claim again.

**planning/active/task_plan.md:** right, but for plan wording the build did otherwise, which `progress.md` or the code's own comments carry: :17 names `walk_scripts()`, and the trace is now `walk_reach()`; :33 names one `wet_values_compare()` call per column, and the script compares with its own `wrp_output()`; :36 says it refuses a run other than `042b51cc4a`, and it refuses one the manifest does not name; :53 says `source()` and `parse()` calls only. No finding.

**Copies elsewhere of a fact the diff changed**

| copy | verdict |
|---|---|
| `planning/backlog.md` rows 48, 61, 62, and batch 61's "it is on no machine" and batch 62's 37 files | right on their date (2026-12-22), with their boxes still open; out of date once this merges |
| `research/water_balance_method.md:351-369`, where `e675918817` and `fit_20251014` are kept | agrees with `CLAUDE.md:124` |
| `scripts/wb_gate_score.R:15-18`, two copies of `fit_20251014` | agrees; `CLAUDE.md:124` names the first |
| `scripts/wb_share_snow.R:22-29`, `scripts/wb_refit_accept.R:9-12` | right: a set-aside path serves both |
| `scripts/discharge_publish.R:216-223`, `scripts/segment_daily_output.R:78-81` | right |
| `CLAUDE.md:37`, the shipped run | right |

## Checked, no finding

- `scripts/wb_run_published.R` and its library: every item that is missing, extra or different ends in `different` and exit 1.
- The planted cases of `test-publish_own.R` that should be caught are caught, and those that should stop do stop.
- No `S3method` is registered, no `R/` file calls a package function by a quoted name, and no top-level object in `R/` is built from another file's object.
- Private text: the added lines were searched for home paths, host names, tunnels and ports, and remote access. Outside the review files' own accounts of such searches, nothing matched.
