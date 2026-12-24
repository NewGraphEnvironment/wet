# Review, round 5 (closing enumeration): the condition on holding the catchment tree

## Checklist read

- index: the headings of all five files; the first sentences as the repo's `CLAUDE.md` carries them.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; the other H3s by heading only.
- `code-check-python.md`, `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: headings only (the fix is prose in `planning/`).
- Code read: `scripts/segment_traits.R`, `R/wet_segment_traits.R`, `tests/testthat/test-wet_segment_traits.R` and `data-raw/traits_example_data.R` in full; `scripts/segment_traits_lib.R` from the row builder to the status check; `R/wet_catalog.R`, `scripts/segment_lut_area.R`, `scripts/segment_point_trees.R` and `scripts/discharge_publish.R` in part.
- Not read: the whole-branch diff, and the parts of sections 63 and 64 that say nothing on the upload or the two trees agreeing (rounds 1 to 4 hold those).

index, diff and changed files read from file

## Clean

No defect inside round 4's fix, and no sentence in set B at odds with it.

## Enumeration

Set A: 7 claims. Set B: 24 sentences or clauses. Set C: 2 comparisons.

### Set A: what the round 4 fix wrote (`planning/backlog.md:1620` and `:1633`)

1. A column changes what `wet_segment_traits()` asks for: held. The query names every entry of `wet_traits_cols`; run on the example tree with one more name, it stops with `Binder Error: Referenced column "area_source" not found`.
2. A `v2` changes it: held. The reader's ID and default manifest are constants (`wet_traits_id`, `wet_traits_catalog_url`); set to `v2`, the default read stops with HTTP 403.
3. A test holds the reader to the build: held (`test-wet_segment_traits.R:56-58`: columns, ID and manifest URL). `data-raw/traits_example_data.R` also stops on other columns.
4. The merged reader would fail on the live tree until the upload: held, from 1 to 3.
5. "Only with neither": the other gate answers (a status, the help alone, shares and means gone to missing, the 362 and the 812 either way) leave the columns, ID and URL alone, so a held tree reads as before: held.
6. The gate offers "held" only with neither a column nor a `v2`: held, the same condition as the sentence.
7. Uploaded when built stays open under every answer: held. The upload writes and deletes only under the build's own ID, so a `v2` leaves `v1` in place; a column added in `v1` does not break the released reader, which names its own columns.

### Set B: the other sentences on the upload or the two trees

Section 63 and #378
1. The air tree is not rebuilt here, and its next upload needs a build: consistent; not this tree's upload.
2. After the upload `scripts/segment_lut_area.R` finds no gap: consistent. While held, the build's report still names the live digest (`live_line()`), so the script runs on the old area. Under a `v2` it follows the reader's ID.
3. `upstream_area_m2`, which neither upload changes: consistent.
4. The two trees agree today: consistent.
5. They disagree from this tree's upload until batch 64's: consistent when built or held; under a `v2` it is the new tree against the flow tables' `v1`, and the two `v1` trees still agree.
6. Listed files are edited before the build, the help worded to be true before and after the upload: consistent; round 4's gap, the reader's code, is what the new sentence covers.
7. Uploaded when built, both helps say the trees differ until batch 64 uploads: consistent, under a `v2` too, since the merged reader then reads `v2`.
8. If held, batch 64 uploads it: consistent; the condition follows it.
9. After the upload `scripts/segment_point_trees.R` reruns, and the outside reader is told: consistent under every answer.
10. Touches, "only if this tree is uploaded before batch 64's": consistent; this list is not reached when held.
11. Touches, "only if the answer is a `v2`" and "only if a column or a status is added": consistent. A status can be held, a column or a `v2` cannot, and neither list says otherwise.
12. Gate, a correction inside `v1` or a `v2` beside it, one answer for both trees: consistent; it says the `v1` numbers stay readable.
13. #378's opening ("reads its own upstream area in `wet_segment_traits()`") and "Move 50 waits on it": consistent; a statement of the result, with no upload date.

Section 64 and #379
14. If its tree was held, this batch uploads it before the flow tables, from a checkout with no listed file changed: consistent (`scripts/segment_traits.R:87-96`). The held tree is now always a `v1` with the live columns, and its upload reads no crate schema.
15. If it was uploaded, this batch takes the note out of both trees' help: consistent.
16. Schemas go in a crate release first where the row is marked or the answer is a `v2`: consistent. A held tree can still carry a status, which marks the flow rows.
17. The `watershed_monthly` parts are compared with the live manifest: consistent; under a `v2` the live one before the upload is `v1`'s.
18. "After the upload, what read the build before it is rerun or kept": consistent.
19. Touches, the two catchment reports if held: consistent.
20. Touches, the catchment help and research file if uploaded first: consistent.
21. Gate, the upload overwrites in place or lands beside as a `v2`: consistent.
22. #379's Order line: consistent; it names no upload order.

Order rows
23. Batch 63 ("when to upload, since the two trees disagree until batch 64's"): consistent. It names the question and not its answers; the condition is in the gate it points at.
24. Batch 64 ("the upload, which changes the default source on 603 segments if that depth is kept"): consistent.

### Set C: the live bodies against the sections

Compared word by word by script, headings, the "Carried by" line and the Members line aside.

1. #378 against section 63: 921 words each, no difference.
2. #379 against section 64: 1,019 words each, no difference.
