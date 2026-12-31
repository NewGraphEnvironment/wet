# Review round 7: the branch before its pull request (#239)

## Checklist read

- index: in full, for R, Python and the first part of the rest; the shell and spatial index lines only as they appear in the project instructions.
- code-check.md: the prose under "## Mechanisms" for "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires"; "A shared working tree, and what generators leave in it" in part. The remaining 6 mechanisms and every "Rules that stand alone" heading: index line only.
- code-check-r.md: "A test from n random resamples...", "Rscript reads a script as it runs...", "A `function(...)` mock hides arguments...", "A `pkg::` call in a test..."; the other headings index line only.
- code-check-shell.md, code-check-python.md, code-check-spatial.md: not opened; the diff since round 6 has nothing in their areas.
- index, diff and changed files read from file

## Mechanical checks

| check | result |
|---|---|
| `tkg_code_of(tkg_code_sums())` at HEAD | afe540c544029df99406197373efe2d5, as both reports say; no file in `tkg_code_files` changed after the scores' commit 61c1c982 |
| rule file at HEAD against c8a2739d | same bytes; md5 3ad651e3..., as both reports say |
| network key, frame, network code | 8ea7af67e2 and df0de9be8a in all three reports; neither network file changed after 61c1c982; the two scripts refuse a network whose code md5 differs |
| order | c8a2739d (29 Dec, touches the rule file alone, holds no real score) is an ancestor of 36abee5c (recovery report) and that of 61c1c982 (scores) |
| the report's scores, worked out again from the cached `scores` | 289.8 / 293.9 / 296.9 / 298.0; better at 104 of 209 in both pools; no ties; 0 failed fits |
| tests | `test-temp_kriging_rule.R`, `test-worker_exports.R`: pass |
| private text (tracked files the branch adds or changes in its own lines, and issues 223, 411, 412, 413) | clean; searched: home paths, scratch paths, host labels, addresses and ports, tunnels, local env files, logins and keys, private repository names. The four repositories named are public |

## Enumeration: 94 statements

T true, F false or unsupported (finding number).

### research/station_temperature_fill.md (45)

| line | statement | verdict |
|---|---|---|
| 3, 103 | Verified and Issues entries (2) | T |
| 133 | row 289.8 / 296.9 / 1.92 / 1.97 | T, scores table |
| 137 | under the regression by 4.1 and 1.1; beside, never in place, rule 4 (2) | T |
| 162 | scripts and reports; rule commit | T |
| 162 | registered "before any station was predicted with a network part" | F (7) |
| 164 | 293.9, 298.0, 289.8, 296.9 | T |
| 164 | 90 % interval: 0.7 worse to 9.1 better, 3.3 worse to 5.7 better; from resampling stations | T: gain is regression less kriging, -0.7 to 9.1 and -3.3 to 5.7 |
| 164 | better at 104 of the 209 in each pool | T |
| 164 | gap 192 and 199 | T |
| 164 | "Very little, at a gauge with no record" | T of this holdout; see (1) for its scope |
| 166 | model; no covariance across outlets; one object, 44 outlets; 185 and 24; best of four starts; SSN2's search can stop on a poor fit (6) | T, rule file, network report, findings.md |
| 168 | 7.1 and 4.1 | T |
| 168 | "Traits already carry most of what neighbours on one stream share" | F (3) |
| 170 | 53 %, 52 %, 20 % of what the traits leave; 0.37 over 31 to 54 km (2) | T: 0.530, 0.521, 0.200; 30.7, 46.5, 54.4 |
| 170 | "The parameters do vary along the stream", of the response rate | F (4) |
| 170 | "helps only when another is that close" | T as a reading of the covariance |
| 170 | median 109 km; 13 stations within 43 km (2) | numbers T (109.4; 13), the median's population missing, no tracked source: F (2) |
| 176-183 | eight rows of the by-group table | T, all leak-free columns, counts right |
| 185 | 50 to 200 sets, three truths, three checks, no failed fit | T |
| 186 | no leak simulated or worked out; no leak-free fit changes | T (the second on one set, as the report says) |
| 186 | 0.9 to 1.9 % of the variance; 29 to 41 standard errors; too small to see (3) | T: 0.945 to 1.924 %; 29.0 to 41.0; simulated z -0.1 to -0.9 |
| 187 | half of what the traits leave, 0.5 at 30 km; 0.7 to 0.8 %; 0.4 to 0.7 % (3) | T: 0.65 to 0.84 %; 0.37 to 0.69 % |
| 187 | a network as strong as the simulated one is worth about what fitting an absent one costs; a small gain is what a real one would give | T, for a network of that strength: end to end the simulated gain is 2 degC-days |
| 190 | "where stations are close together. These gauges are not" | F (1) |
| 190 | "the logger sites are a second test" of that | F (5) |
| 191, 325 | joint model not tested; the bullet under "Not done" (2) | T |

### research/temperature_network_model.md, README.md, station_water_temperature.md (18)

| line | statement | verdict |
|---|---|---|
| network_model 3 | Verified, Issues (2) | T |
| 16 | one object, 44 outlets, a network each, 49,076 lines, observation sites, no prediction sites; #412 filed, not started (3) | T |
| 17 | 209 as observation sites | T |
| 55 | four scores; recovery with a tail-down part (2) | T |
| 76 | 24 with one station, 11 with two or three; open for one basin, #412 (3) | T: 24, 5 + 6 |
| README 15 | four tests; kriging lowers the miss by 4 or less (2) | T to the whole degree (4.1 and 1.1) |
| README 17 | "being built and by which issue" | F (6) |
| water_temperature 106 | under "Not yet done": kriging at #223 | F (6) |

The other copies the grep finds are still true: `CLAUDE.md` 76 and 81, `NEWS.md` 71 to 355, `research/temperature_bayesian_alignment.md` 33, the headers of `scripts/temp_baseline*.R`, the comment in `scripts/vignette_map_lib.R`. The article's account of kriging as a test to come is held by #413.

### CLAUDE.md (17) and NEWS.md (4)

| line | statement | verdict |
|---|---|---|
| 97-98 | model, frame, rule 4, env vars; 44 outlets; fork build; three gauges moved; key over both files; 34 minutes, 3.6 GB (6) | T |
| 99 | what the rule file holds; its commit; refusal | T |
| 100 | 50 / 200 / 50; about 11 hours on 6 free processes; sets kept; line 2 and why; the pilot switch (5) | T |
| 101 | refused unless... | T |
| 101 | the stored baseline's GSDD again "before any score" | F (8) |
| 102 | byte-identical from cache; four scores; what stales the recovery (3) | T |
| 110 | #223 and #219 have run; revision is #413 | T |
| 163 | four schemas; what the fourth holds | four T, contents F (9) |
| NEWS 3 | no function changed; 290 against 294; 297 against 298 (3) | T |
| NEWS 3 | "the other stations on its network add little" at a stream with no record | F as a general statement (1) |

### Issues (10 groups)

| issue | verdict |
|---|---|
| 223: what is built, 24 outlets with one station, the six scores, interval on each gain includes zero, 7.1 and 4.1, where each piece moved | T |
| 411: scores and interval | T |
| 411: median 109 km | F (2) |
| 411: small-stream sites, close neighbours, a test of that from the gauges alone | F (5) |
| 412: what was built, its size and time, what it leaves out | T |
| 413: four scores, #219 compared, the article's state | T |

### Reports and planning files

The two new reports agree with their own tables. `findings.md`'s four new bullets agree with the reports; `task_plan.md`'s ticks match the landed commits.

## Findings

1. **[severity: bug]** research/station_temperature_fill.md:190 — "What the network is worth where stations are close together. These gauges are not" is false. The tracked network report gives the 185 stations that share a network a median of 30.1 km to the nearest other one, minimum 1.2 km (`data/checks/temp_kriging_network.txt`, last line); 112 of them have one within 43 km, inside the fitted ranges. They are far apart in the test because the folds take near stations out together: only 13 keep one within 43 km in blocked cross-validation, 7 leak-free. The wrong cause matters: it tells a reader that the gauges cannot answer the question, when this holdout withholds the answer. For the same reason NEWS.md:3's "At a stream with no temperature record, the other stations on its network add little" is wider than the test, in which near stations were hidden too. Fix: say the holdout hides near stations with the one predicted, in both places.
   - **Rule:** code-check.md "A proxy is not the property"

2. **[severity: fragile]** research/station_temperature_fill.md:170 and issue 411 — "the nearest training station on the same network is a median 109 km away" does not say what it is a median of. It is over the 137 stations that have a training station on their network; the other 72 of 209 have none (the 24 alone, and 48 whose neighbours are all in their fold). Read as written it covers all 209, and hides that a third of the holdout has nothing to krige from. The section's "Produced by" names three reports and none holds the 109 km or the 13 stations: they are only in `planning/active/findings.md`, with no script named. The numbers themselves are right (109.4; 13, worked out again from the network and the frame). Fix: "for the 137 stations that have one; 72 have none", and name the source in that sentence.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: bug]** research/station_temperature_fill.md:168 — "Traits already carry most of what neighbours on one stream share" does not follow from 7.1 against 4.1 and is contradicted two lines on: the network part, which is what neighbours share beyond the traits, is 53 % and 52 % of what the traits leave in the intercept and slope. Nothing in the reports measures the traits' portion of the shared part. The reports support another reason for the small gain: the near stations are hidden (finding 1). Fix: delete the sentence.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: bug]** research/station_temperature_fill.md:170 — "The parameters do vary along the stream" is not supported for the response rate by the share given. The recovery's truth C, which has no network part, gives a fitted share of 0.068 / 0.24 / 0.572 (quartiles) for the rate in blocked cross-validation, so the 20 % quoted, and the real blocked fits' median of 0.209, are what the method returns with nothing there. The rate is also predicted worse by the kriging than by the regression leak-free (r2 0.1745 against 0.1853). The intercept and slope are better placed: their 0.53 and 0.52 are above truth C's upper quartiles (0.354 and 0.346). Fix: make the claim for the intercept and slope, and say that the rate's share is no more than a fit gives with no network there.
   - **Rule:** code-check.md "A guard that fails toward pass"

5. **[severity: bug]** issue 411 (first paragraph, "Problem", "Proposed approach") and research/station_temperature_fill.md:190 — the issue as scoped cannot answer the question it is filed for. It gives as the reason that "a site's neighbours are often close" and that several sites are on one river, but it predicts the sites "from the gauges alone" and rules out training on logger sites, so a neighbouring logger never helps. What counts is the nearest training gauge, and the tracked report says it is neither upstream, downstream nor on the watershed at 17 of the 28 scored sites; sites within 0.5 km of a kept gauge are dropped, and each site's fold's gauges are left out in the blocked pool. "Small-stream logger sites" is also wrong for the scored ones: 22 of 28 are on order 5 and over and none on 1 or 2 (`data/checks/temp_baseline_loggers.txt`). Fix: state it as a second pool outside the gauge network, drop the close-neighbour claim, or change the scope; and drop line 190's pointer to it as the test of close stations.
   - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

6. **[severity: fragile]** research/station_water_temperature.md:106 and research/README.md:17 — two copies of a fact this branch changed. The first lists "with kriging at #223" under "Not yet done", and it is done. The second says the network-model file gives each input as "in place, being built and by which issue, or not yet anyone's work"; the branch changed the only two "being built" rows, and none is left (they now read built, and "filed, not started (#412)"). Fix: point the first at the result, and reword the second's list.
   - **Rule:** code-check.md "Documentation Staleness"

7. **[severity: fragile]** research/station_temperature_fill.md:162 — "registered at c8a2739d before any station was predicted with a network part" is wider than the truth. The pilot had by then predicted these same 209 stations with a network part on simulated parameters, which the rule's own header discloses; the header's claim is "before any station's own theta". A reader checking the registration against the header finds them at odds. Fix: "before any station's own parameters were predicted with a network part".
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

8. **[severity: fragile]** CLAUDE.md:101 — "It gives the stored baseline's GSDD again before any score" is not the order of the code. `scripts/temp_kriging.R` scores the regression and the kriging in one pass, saves both to the scores cache, and only then compares the regression with the stored GSDD; its header says "before any verdict". Fix: "before any verdict".
   - **Rule:** code-check.md "Documentation Staleness"

9. **[severity: fragile]** CLAUDE.md:163 — the new parenthesis says the fork's `fwapg` schema is read for "the main-flow tree's area tables". wet reads other tables there too: `fwapg.blk_paths` (`scripts/channel_scale_pilot.R:578` and 595) and, on this branch, the pilot's `fwapg.mainflow_tree_ssn_edges` and `mainflow_tree_ssn_sites` (`scripts/temp_kriging_network.R:91-92`). The SSN tables are optional (the build skips that check without them), `blk_paths` is not, so a database given only what the sentence names cannot run the channel-scale pilot. Fix: name the other tables, or drop the parenthesis.
   - **Rule:** code-check.md "Documentation Staleness"

No finding sits inside an earlier round's fix. No wrong number, no stale report and no code defect was found.

Older than this branch and left out of the count: `research/temperature_network_model.md`:15 says the tree is "being checked on every watershed group (NewGraphEnvironment/fwapg#19)"; that issue is closed.
