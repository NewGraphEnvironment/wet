# Code-check round 5 (#189): the round-4 fixes, e79a8a95..17ca9509

## Checklist read

- The index: /private/tmp/claude-501/s/099435961872/scratchpad/cc/codecheck.DMM9sc/index (1,116 lines).
- code-check.md `## Mechanisms`: the prose of all fourteen H3s, `|` table rows skipped (920 lines). The ones that applied: "A guard's scope, escape hatches, and remedies" (compression in both directions, a reviewer's prescribed wording is an unexecuted claim), "One fact derived twice" (one name carrying two populations), "Verification that reads its own output".
- The diff: `git diff e79a8a95 HEAD -- research/ planning/active/findings.md`. Three lines in research/water_balance_method.md (11, 64, 337) and two places in planning/active/findings.md (213, 334–336). review-round4.md is new and is the input, not under review.

index read from file; diff read with git

## What was opened for each changed claim

**Line 11, the run label.** P (`wb_pooled_test_20260717.txt` L3) and D (`wb_gauge_diversion_20260717.txt` L3) both name run 962a9cc2c4. SS L10 names `data/wb/_pre16/962a9cc2c4/fit_20260717` as "the fit set aside before #16", and U (`wb_upstream_identity.txt` L1–3) does the same. So "the run set aside before #16" holds.

**Line 11, "both use only the annual balance".**
- D reads `cv_aet-cfu.rds` and uses only `cv`, `raw` and `obs` per gauge (`scripts/wb_gauge_diversion.R` L241–244, L404, L449, L502). It reads no months or shares.
- P reads `fits.rds` and refits `wet_wb_fit()`, the annual model, under `pooled_adjust` 'other' and 'none'. It scores "MAE (%) on annual runoff" (`scripts/wb_pooled_test.R` L37–73; P L16). `with_predictors()` attaches `share_*` columns, but P never uses them.
- So both use the annual balance only. This holds.

**Line 11, the 8.4e-15.** `scripts/wb_share_snow.R` L44–68 compares the shipped fit's directory, which is run 768876badf (SS L3), with `_pre16`. It compares `cv_ann` and `raw` by relative difference and `gate_pass` with `identical()`, for every `cv_aet-*.rds` present in both. SS L10 prints 8.4e-15 "for: cfu".
- The shipped AET is cfu, P runs under "annual AET cfu" and D reads `cv_aet-cfu`. The sentence is not wider than cfu on that axis.
- It is wider on another axis. See finding 2.

**Line 64.** Today 13 files under `scripts/*.R` name `aet_winner.txt`. At #89's merge, a46a70ee, 8 files named it. See finding 1.

**Line 337, Greata.** D L189, row 08NM173, prints:
- `cons 2  stor 1  dams 1`, `S 0.14` and `top consumptive purposes 01A 100%`.
- `top_purpose()` (L478–485) prints the top two purpose codes by weighted volume. Its mask is the same `base_mask & class == "consumptive"` that `n_cons` uses (L287). A single printed code therefore means that both consumptive points are 01A.
- The held-out figure also checks: (243 − 50)/50 = +386 %.
- "Domestic" for 01A comes from no line in D. The #53 findings L117 list 01A among the domestic, irrigation, waterworks and stockwatering codes without mapping them one to one. 01A is BC's code for domestic use, so this is not flagged.

**findings.md L336.** Round 4's own numbers check: 225 lines, 169 class (b), about 1,100 tokens and Table 1 not used (review-round4.md L13, L17, L268–269). So does the provenance of line 11's error (review-round4.md L278). The reader count does not; see finding 1.

## Findings

- **[severity: bug]** research/water_balance_method.md:64 — "13 scripts under `scripts/` on 2026-12-03, 7 when #89 wrote the rule". The two numbers count different things, and 13 is not a reader count.
  - Of the 13 files that name the file, `wb_aet_compare.R` never reads it. It deletes it (L33) and writes it (L340). That leaves 12 readers, and round 4's own finding said so (review-round4.md L78, "12 read it").
  - The 7 counts readers only: at a46a70ee, 8 files name the file, and they are the 7 the old text listed plus `wb_aet_compare.R`.
  - So the sentence sets a file count beside a reader count under one verb, "read". The fix to round 4 counted with `grep -l` and did not use round 4's figure.
  - planning/active/findings.md:336 repeats it: "(7 at #89, 13 now)".
  - Fix: "12 scripts" (or "13 name it, 12 read it"), in both places.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** research/water_balance_method.md:11 — the source cited covers D but not P. The same reach is restated wider at planning/active/findings.md:213.
  - SS L10 measures the shipped fit's cfu held-out annual, raw P − AET and gate at the 315 calibration gauges. That is exactly what D reads.
  - P's figures come from other places:
    - It predicts 110 test gauges (P L12) from the set-aside run's `upstream/` means (`scripts/wb_cv_lib.R` L29–35).
    - It uses fits refitted under both 'other' and 'none' (`scripts/wb_pooled_test.R` L68–73).
    - SS L10 covers none of these: the test gauges' predictors and the 'other' variant are never compared.
  - The evidence that does cover P's inputs is U. U L3–7 says every column of 962a9cc2c4 agrees with e675918817 to a relative 1e-10 (worst 6.6e-14) over 3,245,453 watersheds. That reaches the shipped run through #76 (e675918817 to 92b893c4da) and #163 (768876badf equal to 92b893c4da in every file).
  - As written, the sentence is literally true. Its "and" invites the inference that P's numbers stand for the shipped fit, on a source that does not reach them.
  - findings.md:213 states it wider still: "both use the annual balance only, which equals the shipped fit's to 8.4e-15, SS L10". SS L10 is about the held-out annual, raw P − AET and gate for cfu at the calibration gauges, not about "the annual balance".
  - Fix: say D reads only the held-out annual and raw P − AET, which SS L10 shows equal. Say P refits the annual balance on that run's upstream means, which agree with the shipped run's to rounding (U; #76).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
