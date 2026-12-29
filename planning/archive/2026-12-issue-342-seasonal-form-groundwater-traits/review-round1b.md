# Review round 1b: the groundwater traits (#333)

## Checklist read

- code-check-python.md: in full (the diff holds no Python).
- code-check.md: the prose of all 14 H3 sections under "Mechanisms" (table rows skipped), and "Documentation Staleness". The other sections not read past their index lines: 24.
- code-check-r.md: "Postgres row order is never fixed...", "Rscript reads a script as it runs...", "Tests that silently do not run", "`expect_false(identical(x, y))`...", "`match()` treats NA...", "`sprintf("%g", x)`...", "`ifelse()` with an all-NA test...", "A test from n random resamples...", "Numeric routines that err at their edge...", "`tolerance` in testthat is RELATIVE...", "`c(name = x)` keeps `x`'s own name...": 11 read. The rest by index line only.
- code-check-spatial.md: "FWA lookup area follows watershed codes...", "A relation between FWA watershed codes is not a place": 2 read. The rest by index line only.
- code-check-shell.md: index lines only (this half of the diff holds no shell).
- index, diff and changed files read from file. The changed files of this half were read from the working tree at 0ddd38c6, which was clean.

## What each token covers

| token | computed from | what the guarded code reads that it does not cover |
|---|---|---|
| `code` (`ttc_code_of()`) | md5 of `ttc_code_files`, and gsdd's version and commit | the other installed packages (duckdb, Rcpp, stats). No effect found |
| `fr$key` | every field of the frame, recomputed on read | nothing |
| `ttc_release` | a constant; `wet_hydat()` holds the file to its release | nothing |
| `digest` | the parts the live **manifest** lists | the parts' own bytes, which are what is read: finding 2 |
| cache key of `traits_*.rds` and `scores_*.rds` | frame, code, release, digest | the Freshwater Atlas lookup of watershed groups. The scores file does not name the side table it was scored on. Both are rebuilt identically from the key's inputs, so no effect found |
| `arms$inputs` | names and md5s of the water and air caches | nothing |
| parity | the eight-trait arm on all stations against the stored baseline | the `with` arms and the side table, by design. The baseline report is read from the working tree, not held to HEAD; it equals HEAD's here |
| `ttc_rule_commit` | the rule file's bytes at 672d2980 | nothing. The file is unchanged since |

## Findings

1. **[severity: bug]** scripts/temp_trait_candidates.R:70-76 (`ttc_low_share(months, st$linear_feature_id)`), and research/station_temperature_fill.md:255, 262 and 271 - at 3 of the 207 stations the "published low-flow share" is another channel's, and nothing says so. 08KH006, 08MH141 and 08NM050 are snapped to side channels and a 12 m connector. The same research file says at line 116 that routed PCIC's flow there "is not the river's", and `data/checks/temp_baseline_own_line.txt` prints it: 0.276 m3/s published at 08KH006's segment against 240 at the gauge, 0.99 against 6.6 at 08MH141, 0.0071 against 16.8 at 08NM050. The script reads those segments anyway.
   - Effect on the values: the shares used are 0.000, 0.442 and 0.159. At the river's own segments, which that report names (702643531, 701621626, 707355445), they are 0.294, 0.461 and 0.576. The report's "min 0.000" is 08KH006, the Quesnel River near Quesnel, given three months of zero flow (April to June).
   - The report's closing note lists the five gauges whose area is up to 0.2 % off and leaves out these three, whose published flow is 7 to 2,400 times below the gauge's.
   - Changes a published number: yes, slightly. Changes the verdict: no. I refitted the nine-trait regression with the river's shares at the three gauges and rescored all 207 stations: the gain is 0.5 in both pools, against the published 0.8, with 10 needed.
   - Either read the river's segment at the three (the rule says "at the station's segment", so that is a dated amendment), or keep the run and state the limit in the report and the write-up.
   - **Rule:** code-check-spatial.md "FWA lookup area follows watershed codes, so side channels get the river's"

2. **[severity: fragile]** scripts/temp_trait_candidates.R:75-78 - the check that the discharge build held still during the read passes in the one case it is for. It compares the manifest's digest before and after, on the ground that "the parts read are the manifest's only if it still stands". `scripts/discharge_publish.R` uploads the parts first and the manifest after them, and its header says "a reader during the upload can see a part that no longer matches the old manifest". A read made during an upload can therefore mix two builds, see the same manifest twice, and be cached under the old digest. `wet_catalog_verify()` on the parts read, after the read, compares the live parts themselves.
   - Changes a published number: no. All 209 cached shares equal, to the last bit, those I computed from fwapg's routed table.
   - **Rule:** code-check.md "A proxy is not the property"

3. **[severity: bug]** planning/active/task_plan.md:88 - a ticked item that was not done. It promises, in `research/catchment_traits_segments.md`, "what putting a new trait on every segment would take, and the floodplain layers' coverage of the frame today". The branch does not touch that file, and the file mentions neither floodplain nor #332. The coverage is in `station_temperature_fill.md`; what a trait on every segment would take is written nowhere in the branch's research files. Write it, or untick the item and say it was dropped. No number changes.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** research/station_temperature_fill.md:259 and 276 - "The baseflow index was the most a flow-based measure could add, since it reads the gauge's own record" is contradicted by the table above it, where the other flow-based measure gains more (0.8 against -0.9). Both are noise, but the sentence is the reason given for not carrying a baseflow index to reaches, and it holds only for a baseflow index: a modelled one is not expected to beat the measured one. "The most a modelled baseflow index could be expected to add" is what the test supports. #333's body repeats the claim ("it is the most a flow-based measure could add"). The registered rule's header words it as a premise and should stay as it is. No number changes.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** planning/backlog.md, order-table row 55 and move row 45 - left half-edited when #332 was dropped. Row 55 now holds #333 alone, yet still gives "the floodplain layer and its coverage" as a decision to make and says "both add an upstream-share trait by the catchment traits' recipe"; neither measure tested is an upstream share by that recipe. Row 45 counts 2 issues and still names the floodplain share as work the move carries. The next sweep reads these rows to place #332. No number changes.
   - **Rule:** code-check.md "Documentation Staleness"

## Checked, and holds

- **Headline gains**, from the cached scores without the script's functions: -0.916 and -0.899 (baseflow index), 0.781 and 0.827 (low-flow share). The eight error figures, the four plants' gains, the natural, not-a-lake-outlet and glacier rows, and the station and station-year counts all agree. A separate bootstrap gives the same intervals to within 0.2 °C-days.
- **The scores themselves**: 80 predicted GSDD values (10 stations per candidate, both arms, both pools, one year each) made again with `lm()` on the frame's own fits and a hand-written air2stream loop. Largest difference 3e-10. The calendars and air came from a saved copy of the author's series; the degree-day call is the package's.
- **The baseflow index**: all 188 values, the 21 stations without one and every count of complete years made again in Python straight from HYDAT 20260717. Largest difference 2e-16. 196 stations have any flow, 194 have 3 complete years. The days below 0 are the 4 at 08JB003 in 1961 and the 1 at 08LE020 in 2016, as the rule says.
- **The filter's settings** match hydroEvents' `baseflowB()` as published on CRAN's mirror: 0.925, 3 passes, 30 days reflected, and the same start for each pass.
- **The low-flow share**: equal to fwapg's routed table at all 209 stations, `NA` at the same two. The month counts give 156 and 47.
- **The correlations** 0.72, 0.55 and 0.04, and the 75 % (0.746).
- **The five gauges' areas** are within 0.2 % in `data/checks/segment_lut_area.txt`. The 132 stations in PCIC's gridded domains are 70, 45 and 17 by sub-drainage.
- **Order of commits**: the rule and its test are alone in 672d2980, before the script and the scores.
- **Tests**: the trait lib's 44 and the rule's 27 expectations pass with none skipped; `test-publish_own.R` passes with its known warning.
- **Private text**: no host name, tunnel, port, credential, client or private-repository reference found in this half's files. The floodplain project's repository is public.
- **Not checked**: the aquifer polygon count, the permeability archive's size and licence, and the two papers' quoted settings (sources outside the repository); the "hardly any spring-fed creeks" remark, which no report measures.
