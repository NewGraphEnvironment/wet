# Task: Read logger stamps in Pacific local time from 2026 on (#429)

**If we do it:** temperature loggers stamped in Pacific local time can be read from 2026 on. **If we never do:** each such file stops with an error once it reaches 2026, and its days are left out.

`wet_logger_pacific()` holds the daylight time rule in force from 2007 to 2025 and refuses any other year. British Columbia's clocks went forward in March 2026 and stayed there, so a file with local stamps that runs into 2026 cannot be read, though the rule it follows is known.

## Decided at the gate

Nobody approved a plan in this pane: the phases were drafted on 2027-01-02, reviewed twice the same day (`review-plan.md`) and parked for the coordinator's plan gate. What follows is mechanism, decided in the plan, each with its reason. The measurements behind it are in `findings.md`.

- **The new rule is the default, and the old one is asked for by autumn.** `wet_logger_pacific(time, fell_back = integer())`: on 2026-03-08, 02:00 to 02:59 is `"skipped"` as in earlier years, and from 03:00 on every stamp is `"dst"` (UTC-7), winters included, with no later March or November changing anything. `fell_back` names the autumns, 2026 or later, at which this record's clock still went back: that first Sunday of November 01:00 to 01:59 is `"repeated"`, from 02:00 its stamps are `"std"` until the second Sunday of the next March, whose 02:00 to 02:59 is `"skipped"`. Years before 2007 are refused, as is a `fell_back` before 2026 or missing. The four words it returns do not change, so no caller has to.
- **Whether a clock fell back is read from the stamps, one winter at a time.** `ubr_winters(time)`, in `data-raw/temp_loggers_ubr.R` beside the functions that use it, takes one record's stamps as exported, repeats included. It returns a row for each winter from 2026 on that holds any stamp from 01:00 on the first Sunday of November to the second Sunday of March at 03:00: `autumn`, `clock` (`"-7"` or `"-8"`), `assumed`, `evidence`. The first that applies:
  1. A stamp of 01:00 to 01:59 that Sunday is held twice, and none at 00, 02 or 03 is: it went back, UTC-8. A record that holds every row twice is not one.
  2. Stamps run unbroken through the hour, each held once: UTC-7, seen. Unbroken means no two neighbours further apart than the record's step, from the last stamp before 01:00 to the first at or after 02:00. So stamps at half past, and a record that starts at 00:15, both count.
  3. On the next second Sunday of March, stamps run unbroken up to 02:00 and on from 03:00 with none between: it sprang forward, so it had gone back, UTC-8. Unbroken through 02:00 to 02:59: UTC-7, seen.
  4. Anything else: UTC-7, assumed.
  It sits there and not in `R/` because only a pin calls it, and every edit under `R/wet_logger_daily.R` means another rerun of the logger baseline. Stamps are compared to the minute, as the pin does elsewhere. The step is the median gap between distinct stamps within a day either side of the change, so a logger set to another step in October is judged by its new one. A step over an hour, or one that does not divide the hour, goes to 4: such a record can show the change by its stamps running backwards or its pace shifting, and the comment says this is not used. Rule 1 stands even where the record then holds 02:00 in March. Each winter is told on its own: a clock that went back in 2026 may have been updated by 2027.
- **The March evidence goes past the issue's words, not its rule.** The issue names the repeated hour, and keeps "assumed" for a record that cannot tell. One that skips 02:00 in March 2027 can, and the pin already takes a skip as proof of local time.
- **It must see the raw stamps.** A file whose holder kept one of the two 01:00 readings looks like rule 2. So the verdict is made where a series is pinned, from the raw exports, never from the merged file wet reads. The comment says so.
- **No new word in the clock table.** A winter at UTC-8 becomes a run of its own with clock `-8`, which the table already holds; the rest stays `local`. `wet_logger_clock()`, the table's columns and the shipped table do not change. An assumed winter is said in the run's `evidence`, which is where each clock's basis already is: `; winter from 2026-11-01 assumed UTC-7: <why>`.
- **The mark goes wherever a clock rests on Pacific time, not only where it reads `local`.** From March 2026 local time and UTC-7 are one, so a file can settle as `-7` with its winter as little known as a `local` one's. A `GMT-07:00` header is the offset when the file was exported, not its clock (of the 46 exports with a `GMT-07:00` or `GMT-08:00` header that span a change, 38 are local).
- **The Upper Bulkley pin takes the rule from the package.** `data-raw/temp_loggers_ubr.R` has its own copy, which has no year limit and would read 2026 by the old rule without a word. A stamp before 2007 will now stop it, which is meant. No record pinned or read today reaches 2026, so this part rests on made-up records. From 1 November 2026 the verdict on each winter is the one judge of a change, and `ubr_changes()` is given the stamps before that day alone, so its result and its evidence text stay as they are. How a file settles:

  1. **By its own stamps and header**, the first that applies:

  | What the file shows | Clock |
  |---|---|
  | an hour skipped or repeated before November 2026, or a winter told as UTC-8 | `local`, that winter in `fell_back` |
  | a change before November 2026 with neither | as now: the fixed offset it states, or open. No winter is in question |
  | a winter told as UTC-7 | the offset it states stands; `(PST/PDT)` is `local`; none stated is open. `GMT-08:00` is then a fixed UTC-8: a clock that fell back would have shown it. That is an argument; no file held shows one |
  | no change told, states `(PST/PDT)`, `(PST)` or is a Water Survey export | as now: `local`, `-8`, `-8` |
  | no change told, states `GMT-0x:00` | that offset, where it equals Pacific time over the whole file by the new rule, or by the old one throughout: December to February at `GMT-08:00` is `-8` on either reading. Else open |

  2. **An untold winter in a `local` file that states `GMT-08:00` is UTC-8.** The header is the offset in force at export, and after March 2026 an updated computer cannot write that one.
  3. **Its neighbours next, if it is open or any winter it rests on is still assumed.** The candidates are `-7`, `-8`, and `local` once for each different `fell_back` among the neighbours and once with none, each tallied apart by the match rule there is now. A file its own stamps made `local` tries the `local` ones alone. An open file that spanned a change before November 2026 tries the fixed ones alone, as now. Where a neighbour settles it, its untold winter is told as that neighbour's is, assumption included.
  4. **UTC-7, assumed, only after that.** A file that was open stays open.

  So a December to February file that states `GMT-07:00` beside one that fell back comes out at UTC-8, as it does today. Every clock that rests on an untold winter says so in `evidence`.
- **The mark's wording lives in one place,** a constant in `R/wet_logger_daily.R` that the pin writes and `scripts/temp_loggers.R` looks for.
- **What an hour costs, measured while planning:** the assumption touches winter days only. Every Upper Bulkley stamp moved an hour moves a kept day's mean, 1 November to 13 March, by 0.001 °C at the median, 0.02 °C or less on 95 % of 11,180 days, and 0.13 °C at most. Over the rest of the year it is 0.016, 0.07 and 0.27 °C. The series' report computes both, so the sentence has a source. It matters for anything that reads the hour of the day.
- **The logger baseline's report is rerun.** `R/wet_logger_daily.R` is in `tbl_code_files`, and `data/checks/temp_baseline_loggers.txt` names the md5 of that code as it stands today. The issue does not list this. Three lines may move: the logger code, the logger key and the inputs' name and md5. The old and new inputs' water, air and segments must be identical and every score too, as when #341 did the same. If the air cube was rebuilt since, the run refuses: nothing is forced, the committed report stays as the record of the earlier code, and the pull request says so. `data/checks/temp_baseline_own_line.txt` is the record of its own run and is not rerun.
- **Nothing exported changes,** so `Bump: patch`. Both series wet reads end in 2025.

## Open decisions

1. **Build all the handling of winters from 2026 on now, or leave part of it until a real file needs it?** The rule itself (UTC-7 all year from March 2026) is built either way. What is in question is telling whether a logger's computer still went back an hour, and marking it when that cannot be told. No file we hold runs into that winter, so this part can only be tried on made-up ones, and both reviews found their faults in it: three that would have read or dropped readings wrongly, all since corrected.
   - (a) Recommended: build it all now, as the issue asks. The first file from that winter is read with no new work. If real files behave in a way nobody thought of, it is corrected then.
   - (b) Build the rule now and have the Upper Bulkley setup stop, with a clear message, at any reading from November 2026 on. Less to build and check. The next Upper Bulkley download will need this work before its winter can be read, and the issue stays open for it.
   If not answered: it is all built, as (a).

## Phase 1: The rule

- [ ] Before the edit, keep `wet_logger_pacific()` as it is at the branch point, for the comparison below
- [ ] Tests first, in `tests/testthat/test-wet_logger_daily.R`:
  - 2026-03-08 at 01:59 `std`, 02:00 and 02:59 `skipped`, 03:00 `dst`; 2026-11-01 at 01:30 `dst`; December 2026, January 2027, and 02:30 on 2027-03-14, `dst`
  - with `fell_back = 2026`: 00:59 `dst`, 01:00 `repeated`, 02:00 `std` on 2026-11-01; January 2027 `std`; 02:30 on 2027-03-14 `skipped`, 03:00 `dst`; November 2027 `dst`, since each autumn is its own
  - 2006 refused with the new message; `fell_back` of 2025 and of `NA` refused. The old test that refuses 2026 goes
  - 2007 to 2025 in the suite itself: the four words at the minutes on each side of both changes of every year, from dates written out in the test; and the time zone database test from 2007. Its part from 2026 on is skipped where that database does not hold the change (December 2026 not at UTC-7)
- [ ] `R/wet_logger_daily.R`: the rule and the mark's wording. Comments: the rule and why it is written out, the assumption and what it costs, that a fallback is told from raw stamps where a series is pinned, and beside the clock table how a winter at UTC-8 and an assumed one are written
- [ ] A test through `wet_logger_clock()` with a table whose `local` run ends at 00:59 on 2026-11-01, whose `-8` run goes from 02:00 to 01:59 on 2027-03-14, and whose next `local` run starts at 03:00: each reading at the right instant, the repeated hour in no run and dropped
- [ ] Old and new function `identical()` on every minute of 2007 to 2025; the result goes in `progress.md`

## Phase 2: The winters, and the pin's copy of the rule

What this phase builds is open decision 1.

- [ ] Tests first, in `tests/testthat/test-temp_loggers_ubr.R`:
  - the pin's offsets at written-out stamps of 2025 to 2027, with and without `fell_back`, not only against the package it now calls
  - `raw_file()`, the test helper, makes a local export that always falls back in November and takes its offsets from the function under test: give it local exports of 2026 on that do and do not, from written-out changes
  - `ubr_winters()`, a record for each rule and each way past it: hourly and 15-minute with the repeated hour, and without; hourly at half past; a start at 00:15; stamps some seconds off the minute; a gap over the hour; only 01:00 missing; 03:30 to 03:59 missing at 15 minutes (UTC-7, seen); a start in December 2026 that skips 02:00 in March, one that holds it, one that ends before; a March gap wider than the hour (assumed); 15 minutes until October and hourly after; an end at 00:30 on the changeover day (no row) and at 01:30 (assumed); every row held twice; 2-hour and 40-minute steps (assumed); stamps out of order; two winters told apart
  - one file for each row of the table, among them `GMT-08:00` over September 2026 to February 2027 with 01:00 held once (`-8`), over December to February alone (`-8`), from December to June skipping 02:00 in March (`local`, winter at UTC-8) and holding it (`-8`); `GMT-07:00` with a gap over the change, and from December (`-7`, marked assumed); `(PST/PDT)` over autumn 2026 alone (`local`, nothing assumed); a `local` file with a gap over the change that states `GMT-08:00` (winter at UTC-8)
  - through to the rows: a local export with the repeated hour gives one `-8` run between two `local` ones, and every instant is right when the package reads those rows back
  - neighbours: a December to February file with the readings of one that fell back is not read at UTC-7, whether it states nothing or `GMT-07:00`; nor is the winter of a `local` file with a gap over the change; a file beside one whose winter is assumed is marked assumed; two neighbours, one of each kind, are tallied apart
  - a run two files hold says each one's winter; a run that touches no winter from 2026 reads as it does now
- [ ] `data-raw/temp_loggers_ubr.R`:
  - `ubr_winters()`; `ubr_local_offset()` calls `wet:::wet_logger_pacific()`; `ubr_changes()` is called on stamps before November 2026 and returns what it does now
  - `ubr_file_clock()`, `ubr_site_clocks()` and `ubr_neighbour_clock()` follow the four steps, each file carrying `fell_back` and its winters
  - `ubr_to_utc()` takes `fell_back`, and every call that reads a file's clock passes it: in `ubr_neighbour_clock()` the neighbour's own, then the candidate's, then both candidates' where two are compared; in `ubr_assign()` the file's. The one in `ubr_pin()` reads a clock already cut to the run and needs none
  - `ubr_assign()` gives a reading in a UTC-8 winter the clock `-8`; `ubr_clock_rows()` adds to a run that reaches into a winter from 2026 how that winter was told, for example `; winter from 2026-11-01 at UTC-8: 01:00 held twice`
  - the header's step 2 says all of it
- [ ] The shipped series settles as before: `ubr_pin(out_dir = <scratch>)` from the cache, never the script with no argument, which writes over the tracked files. The clock table and manifest byte-identical to the tracked ones; the registry too, its nearest-archive-station columns aside if the live archive's list grew. The registry is made from the package's own clock table, so the clock table's bytes are the real check. The pin asks the catalogue for nothing

## Phase 3: What it says

- [ ] `scripts/temp_loggers.R`, "The clock": what moving every stamp an hour moves a kept day's mean by, winter days and the rest (median, 95 %, largest); and, only where a run's evidence marks one, the runs on an assumed winter by site. A test holds the pin's marked evidence and the report's search to the one constant. Rerun for both series: the Upper Bulkley report moves by the first alone, the Nechako's not at all
- [ ] `research/station_water_temperature.md`, the clock table's section: the rule from 2026 on, how a clock that still fell back is told, what is assumed when it cannot be told, and the cost with its report
- [ ] `CLAUDE.md`, above the conventions marker: the logger paragraph's sentence on `wet_logger_pacific()`
- [ ] `NEWS.md`, one bullet under a development heading
- [ ] Lintr per file against `origin/main`; the two logger test files and the code list tests; then the whole suite, its files split over a few processes; `devtools::check()`
- [ ] `/code-check branch`, its fixes committed

## Phase 4: The logger baseline's report, then the pull request

Last, because any later edit to `R/wet_logger_daily.R` stales it again.

- [ ] `git fetch` and merge `origin/main` if it moved; if that brought anything in, the logger and code list tests again before the run
- [ ] Run `scripts/temp_baseline_loggers.R` where the gauge frame, its stored scores and the province run `768876badf` are, from a checkout laid out as `CLAUDE.md` says for a set-aside run, with the upstream means cut to the logger sites' watersheds (another cut stops it). The earlier inputs and scores stay beside the new ones: other work reads them
- [ ] Old and new inputs' water, air and segments `identical()`, every score `identical()`, and the report's diff the three lines; commit the report
- [ ] `/planning-archive`, `/gh-pr-push` with `Bump: patch`

## Owed at the end (reported, done after merge)

- [ ] Say on #428 and #418 that the logger baseline's key and code md5 moved with no score changed, so each takes the new names when it merges `main`
- [ ] The scripts that prepare the Pacific Salmon Foundation's records for #428 take their files as UTC and hold local stamps of 2026 out on a route no file uses yet: say there that wet reads them now

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: 2007 to 2025 by `identical()` against the old function on every minute; 2026 on by stamps on each side of each change and by a time zone database that holds the change; the winters by made-up records with known answers, each rule shown to fail when its line is taken out; the pin by giving the shipped clock table back byte for byte; the baseline by every score unchanged.
