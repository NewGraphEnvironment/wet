# Review round 3b: every claim in the scripts, and every guard

## Checklist read

- Read after the claims and guards were walked, not before the first finding as asked; the findings were then read again against them, and none changed.
- code-check-python.md: in full (the diff holds no Python).
- code-check.md, by heading: the 14 H3 sections under "Mechanisms" (prose, long ones cut at 2,600 characters, table rows skipped), "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 16 of 39 read; the rest not.
- code-check-r.md, by heading (cut at 2,200 characters): "Read-back shape...", "`sort()` and `order()`...", "`stats::aggregate()`...", "A design matrix...", "`tryCatch(warning = )`...", "`match()` treats NA...", "`tolerance` in testthat...", "`[[` on a named ATOMIC vector...", "`data.frame()` recycles...", "Rscript reads a script...", "`ifelse()` with an all-NA test...", "A test from n random resamples...". 12 of 139 read; the rest not.
- code-check-spatial.md, by heading: "FWA lookup area..." and "A relation between FWA watershed codes...". 2 of 103 read; the rest not.
- code-check-shell.md, by heading: "`git checkout <path>` restores from the index...". 1 of 78 read; the rest not (no shell in the diff).
- Read in full: the eight new scripts, the baseline's lib, #325's forms, the two new lib tests, round 2's fix diff and its findings, the recovery, traits, sensitivity reports and the seasonal report. The scripts were read from the working tree at 2f0e4bac, clean, not from the prepared diff and changed files.
- index, diff and changed files read from file: not so in this round. Round 2's fix diff was; the index and the two others were not opened.

## The sets

- **Claims:** 378 rows of the claims table, every row whose source is under `scripts/`. True 253, false 3, short 18, not a claim 104 (paths, commit ids, slices of code, section rules, cut-off lead-ins).
- **Guards:** 106 rows, from a parse of the eight scripts for `stop()`, `stopifnot()` and the functions whose job is to refuse, and three added by hand: the two rules' "no verdict" and one read with no guard. In that table an input marked (test) or (probe) was run; the others were read from the code.
- No published number and no verdict changes.

## Findings

1. **[severity: bug]** scripts/temp_holdout_sensitivity.R:13 and :155, and the report's fifth line - "both published arms predicted and scored again here" is not true of part 2. This is inside round 2's fix.
   - The low-flow share's gain is the eight-trait arm less the nine-trait arm. Line 144 makes the nine-trait arm again. The eight-trait arm is read from the cache at line 142 and goes into both gains at line 147.
   - I made that arm again at 24 of its 207 stations, both pools (182 rows): it equals the cache exactly there. The other 183 stations were not remade.
   - Fix: one more line, `same_scores(ttc_arm(ctx, k), regression(traits), ...)`, or word the header and the report line as what is checked. This script is in neither code list, so nothing else goes stale.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

2. **[severity: fragile]** scripts/temp_holdout_sensitivity.R:133 - the river's three shares are read from the live parts with no check that they are the manifest's. Round 1's fix (f7e8f7dd) put that check in scripts/temp_trait_candidates.R:77-81 and not here.
   - The manifest is read at line 40 and the parts at line 133, after all of part 1's scoring. A part uploaded in between would be read as the build the key names.
   - Round 2 read the three shares again and they agree, so no number changes.
   - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

3. **[severity: fragile]** scripts/temp_holdout_sensitivity.R:72-78 - `same_scores()` compares the predicted GSDD and not the observed one, from which the error is taken. With 100 °C-days added to every observed value it still passes (probe). The input caches are held by md5, so this is not a wrong number today. Inside round 2's fix.
   - **Rule:** code-check.md "A proxy is not the property"

4. **[severity: fragile]** scripts/temp_trait_candidates_rule.R:42-43 - "The low month is in winter in the interior" is false. The side table has it between August and October at nine interior gauges: 08EC004, 08EE003, 08EE013, 08LE108, 08LG010, 08NE039, 08NM165, 08NM174 and 08NM248. The write-up gives counts by month and does not repeat the sentence. No score reads it.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** scripts/temp_seasonal.R:183 and data/checks/temp_seasonal.txt - "the rule reads the first row's gains alone". `ts_verdict()` reads both sets, and the second row's gains give the outcome printed above the table, "beats it, and this set cannot adopt it". The verdict stands.
   - **Rule:** code-check.md "One fact derived twice"

6. **[severity: fragile]** scripts/temp_trait_candidates_lib.R:1-4 - the header says the lib holds the side table. It is built at scripts/temp_trait_candidates.R:82. The header also names one script, and the sensitivity script loads the lib too.
   - **Rule:** code-check.md "Documentation Staleness"

The other rows below are wording, with no effect on a result.

**Before fixing them:** seven of the eight scripts are in a code list, so a changed comment there means another run (CLAUDE.md gives about 90 minutes for the seasonal form and 50 for the traits). The two rule files are also held to their commits, so a change is a dated amendment. `scripts/temp_holdout_sensitivity.R` and `scripts/discharge_publish_own.R` can be edited freely. For the rest, one correcting line in the write-up may serve better than a rerun.

## Every false and short row

- **633, short**, scripts/discharge_publish_own.R:81: "the temperature baseline's seasonal form and groundwater traits (#331, #333): they read the temperature caches, HYDAT and the published flow, and write caches of their own and reports"
  - Read: temp_trait_candidates.R:57-70 also reads the Freshwater Atlas database.
  - Right wording: add "the Freshwater Atlas" to what they read.
- **642, short**, scripts/temp_seasonal.R:1: "WET_DATA_ROOT=<main checkout>/data Rscript scripts/temp_seasonal.R The rule, its group, its margin and what is printed beside it are scripts/temp_seasonal_rule.R, registered at the commit scripts/temp_seasonal_lib.R names; this script refuses another version."
  - Read: rule:43-46 against temp_seasonal.R:133-142,191-198: more is printed than the rule lists.
  - Right wording: "The rule, its group and its margin are ...; what it asks to be printed is there too, and the report adds the fitted swings, the held-out parameters and the recovery's power."
- **667, false**, scripts/temp_seasonal.R:183: "the rule reads the first row's gains alone"
  - Read: ts_verdict() reads both sets; the second row gives "beats it, and this set cannot adopt it".
  - Right wording: "the rule reads the first two rows' gains, and only the first can adopt the form". The report carries the same words.
- **673, short**, scripts/temp_seasonal_lib.R:1: "Shared by the seasonal form's two scripts (#331, #342): scripts/temp_seasonal_recover.R (the form and the rule on simulated stations) and scripts/temp_seasonal.R (the real scores)."
  - Read: temp_trait_candidates_lib.R:13 loads it too, and through it temp_holdout_sensitivity.R.
  - Right wording: "Shared by the seasonal form's two scripts, the groundwater traits' lib and, through it, scripts/temp_holdout_sensitivity.R".
- **687, short**, scripts/temp_seasonal_lib.R:27: "The run is linear in the two (cos(u - v) = cos u cos v + sin u sin v), so a mean of them is a mean of runs' forcings, which a mean of a phase is not, and a swing of zero needs no phase."
  - Read: temp_flow_forms.R:33-37 clamps each day at 0; and the parts are over a3, so a forcing only at one a3.
  - Right wording: "While the water stays above 0 °C the run is linear in the two".
- **690, short**, scripts/temp_seasonal_lib.R:43: "The amplitude comes back positive and the phase in (-0.5, 0.5], so a fit with a negative a6 returns as the same run under another pair."
  - Read: probe: a6 -0.3 with a7 exactly 0 gives a7 = -0.5; same run.
  - Right wording: "the phase in [-0.5, 0.5]". The run is the same either way.
- **711, short**, scripts/temp_seasonal_lib.R:168: "WET_WORKERS must be a whole number, 1 or more"
  - Read: probe: WET_WORKERS=2.9 runs as 2.
  - Right wording: the message is right and the check is loose: 2.9 runs as 2. No result depends on it.
- **746, short**, scripts/temp_seasonal_recover.R:1: "Writes data/checks/temp_seasonal_recover.txt (removed when this starts;"
  - Read: recover:27-35: the report goes only after the load and three refusals.
  - Right wording: "removed once the code and the rule are checked".
- **817, short**, scripts/temp_trait_candidates.R:1: "WET_DATA_ROOT=<main checkout>/data WET_PGHOST=127.0.0.1 Rscript scripts/temp_trait_candidates.R The rule, the two candidates and what is printed beside them are scripts/temp_trait_candidates_rule.R, registered at the commit scripts/temp_trait_candidates_lib.R names; this script refuses another version."
  - Read: rule:69-71 against script:179,195-197,235: more is printed than the rule lists.
  - Right wording: as 642: the report adds the glacier row, the correlation with the parameters, the variance the eight traits explain and the two candidates' correlation.
- **818, short**, scripts/temp_trait_candidates.R:1: "In order, each stopping the run when it fails: the side table, one column per candidate and a row per station of the frame, NA where it has none parity: the eight-trait arm on every station, through the function every candidate goes through, is the stored baseline's GSDD at every station-year in both pools, within 1e-10 the p..."
  - Read: script:130-138: candidates are scored and cached before parity and the plants are looked at (141-164).
  - Right wording: "judged in this order", since a first run scores and caches the candidates before it looks at parity and the plants.
- **870, false**, scripts/temp_trait_candidates_lib.R:1: "Shared code of scripts/temp_trait_candidates.R (#333, #342): the two groundwater measures, the side table they go in, and the paired scoring every column goes through."
  - Read: the side table is built at temp_trait_candidates.R:82; the lib holds none; and temp_holdout_sensitivity.R loads the lib too.
  - Right wording: "the two groundwater measures and the paired scoring every column goes through; the side table is built in the script". It is also loaded by scripts/temp_holdout_sensitivity.R.
- **874, short**, scripts/temp_trait_candidates_lib.R:1: "A later candidate (the floodplain share, #332) is one more column of the side table."
  - Read: ttc_candidates sits in the registered rule, which held_md5() pins.
  - Right wording: "one more column of the side table and one more name in the registered rule, by a dated amendment". CLAUDE.md carries the same sentence.
- **900, short**, scripts/temp_trait_candidates_lib.R:136: "WET_WORKERS must be a whole number, 1 or more"
  - Read: probe: WET_WORKERS=2.9 runs as 2.
  - Right wording: as 711.
- **932, short**, scripts/temp_trait_candidates_rule.R:1: "It exists at gauges only, so it shows the most a flow-based groundwater trait could add."
  - Read: a gauge's index is one flow measure, not a bound on them; the write-up now says "not expected to do better".
  - Right wording: "It exists at gauges only; an index modelled for reaches is not expected to do better", as the write-up now says.
- **935, short**, scripts/temp_trait_candidates_rule.R:1: "The filter runs over each unbroken run of days, never across a gap, by the published standard: parameter 0.925, three passes (forward, backward, forward), 30 days reflected at each end, each pass starting at the measured flow."
  - Read: lib:31: only the first pass starts at the measured flow; the next two at what the pass before left.
  - Right wording: "the first pass starting at the measured flow and each later one at what the pass before left". The code is right and matches the CRAN function.
- **940, false**, scripts/temp_trait_candidates_rule.R:1: "The low month is in winter in the interior and can be in late summer on the coast; the report counts them."
  - Read: side table: lowest between August and October at interior gauges, 08EE003, 08EE013, 08EC004, 08LE108, 08LG010, 08NE039, 08NM165, 08NM174, 08NM248.
  - Right wording: "mostly in winter in the interior, and in late summer on much of the coast and at some southern and Bulkley gauges".
- **953, short**, scripts/temp_trait_candidates_rule.R:1: "No verdict, scores printed: fewer than ttc_min_stations (100) stations have the candidate, or more than 10 % of their truth station-years are left out."
  - Read: script:103 stops with no scores when no candidate reaches 100.
  - Right wording: add "when at least one candidate reaches it; otherwise the run stops". It has not happened.
- **956, short**, scripts/temp_trait_candidates_rule.R:1: "Shown able to fail and to pass, at the start of every run, through the same functions: a column of noise (seed 342), which must not pass, and each station's own eq0 plus noise of eq0's own spread, which must; both on all stations and on those of the smallest candidate that reaches the minimum."
  - Read: script:126-164: made first, but looked at only after the candidates are scored and cached.
  - Right wording: "made at the start of every run and checked before any candidate is judged".
- **980, short**, scripts/temp_holdout_sensitivity.R:1: "Each part first predicts and scores the published arms again through the functions it uses for its own, and stops unless every season's GSDD is the cached one within 1e-6 degC-days."
  - Read: script:144 makes the nine-trait arm again; the eight-trait arm the gain is taken from comes from the cache (142,147).
  - Right wording: "Part 1 makes both forms' published scores again and part 2 the nine-trait arm's; the eight-trait arm is the cached one". Better: make it again too (finding 1).
- **981, short**, scripts/temp_holdout_sensitivity.R:1: "Needs both scripts' caches under the code as it stands, and the live discharge manifest."
  - Read: script:47-52,133: also the temperature caches, the frame and the live monthly parts.
  - Right wording: add the temperature caches, the frame and the live monthly parts of three watershed groups.
- **999, short**, scripts/temp_holdout_sensitivity.R:155: "both published arms predicted and scored again here: the cached GSDD at every station-year, within 1e-6"
  - Read: as 980: the low-flow share's gain has two arms, one made again.
  - Right wording: as 980.

## Guards: what gets through

Most refuse what they should. The ones that let something by:

| guard | what gets through | reached here? |
|---|---|---|
| temp_seasonal_lib.R:77, "a predicted parameter set was refused" | an `NA` intercept in the seasonal form: the run returns zeros, not a refusal (probe) | no: `tb_predict()` refuses it, and the sensitivity script's training sets without the two stations all have full rank |
| temp_seasonal_lib.R:131 | a truth station-year listed twice: counted twice in the total, 666 for 665 (probe) | no: the frame lists each once |
| temp_seasonal_lib.R:168 and temp_trait_candidates_lib.R:136 | `WET_WORKERS=2.9`, run as 2 (probe) | no effect on a result |
| temp_trait_candidates_lib.R:72 | a segment the parts do not hold: read as "no flow" (probe) | at 10AC005 and 10CD004 only, where routed PCIC has none |
| temp_trait_candidates.R:162 | noise with "no verdict" counts as noise that did not pass | no: no station-year is left out |
| temp_holdout_sensitivity.R:37-38 | reports that are not committed | not checked by the script; both are committed |
| temp_holdout_sensitivity.R:72 | an observed GSDD that differs | finding 3 |

One refuses more than its rule: temp_trait_candidates.R:103 stops when no candidate reaches 100 stations, where clause 2 says the scores are printed.

## Copies of one fact

- **Agree:** 209 stations and 889 station-years (scripts, reports, frame); 52 and 157; the two registering commits and the rules' md5s; the margin of 10, the 1 % and the 100 stations; 188 and 207; the eight plant gains; 0.33 to 0.57 (0.332 to 0.566 recomputed); #325's 144.9, 135.7, 116.3, 115.4 and 15.2; the days below 0 at 08JB003 and 08LE020; 0.2 % at the five gauges; the 1e-10 parity.
- **Do not agree:** the baseflow index's place (the rule: "shows the most"; the write-up: "not expected to do better"), and the lib header on where the side table is. "One more column" reads the same in the lib header and CLAUDE.md, and is short in both.

## How it was checked

- The four new test files pass: 35, 27, 40 and 44 expectations, none skipped.
- Recomputed: the seasonal verdict from the cached scores (5.2, 4.6, 15.9, 15.6); the baseflow index at all 188 gauges (no difference); both code md5s; the planted column's explained variance.
- The filter was compared by reading with `baseflowB()` of hydroEvents 0.13.0 on CRAN's mirror: same settings, reflection and start of each pass. A side-by-side run was refused by the session's permission check and not made another way.

## Not checked

- The long scripts and the sensitivity script were not run, so "byte-identical on a rerun" was read from the code.
- That Ladson et al. (2013) has no open copy; that no value of a candidate had been set against a station's temperature before the rule was registered; and the trial on 45 shuffled stations. These rest on the rule's own word.
