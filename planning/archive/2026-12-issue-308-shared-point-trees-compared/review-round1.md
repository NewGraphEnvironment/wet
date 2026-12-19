## Checklist read

- code-check.md: in full for three Mechanisms H3s that the diff bears on ("A guard that fails toward pass", "One fact derived twice", "Verification that reads its own output"); the other Mechanisms H3s and the "Rules that stand alone" sections were not read in full (about 70 KB of Mechanisms prose skimmed by index only).
- code-check-r.md: read by index only; no heading applies beyond the NA, `match()` and `paste()` traps, each checked by hand against `apc_trees()` and `trait_check_points()` (NA handled by `is.na(d) |`; `match()` NA ids fall through to NA differences; `sprintf()` over the vector `apc_tol` gives two lines by design).
- code-check-shell.md, code-check-spatial.md, code-check-python.md: index only; nothing in the diff uses their tools beyond `git show` and a HEAD request.

## Checks made

- `apc_trees()`, `apc_trees_ok()`, `apc_trees_lines()`: read against the tests; an NA coordinate, a dropped segment, a changed group and an empty overlap each fail the comparison, as the tests state. No defect found.
- `trait_check_points()` and its call in `scripts/segment_traits.R`: the old inline count (NA-fragile, a missing-row term) is replaced by a count that treats a missing id and an NA coordinate as one difference each; `compared` is still the 2,000 sampled ids; the lines print through `trait_check_line()`, which handles a NA `largest`. No defect found.
- `scripts/segment_point_trees.R`: each tree's digest is held to its tracked report's live parts md5, read from git at HEAD; the dataset's parts are verified by HEAD request; only four columns are read. The report `data/checks/segment_point_trees.txt` carries both digests (5d56e3b1... and e03da9dd...), which equal the "live parts md5" lines of `data/checks/air_publish_2025.txt` and `data/checks/segment_traits_768876badf.txt`. No defect found.
- Prose claims against the reports: 4,907,441 segments in both trees; 92,881 moved (1.9 %), none north of 49.4637 N, up to 2.481e-5 degrees (2.27 m) match `data/checks/air_point_compare_2025.txt`; 246 parts and the BULK (32,472 rows, 2,181,368 bytes) and LKEL (2,382 rows, 163,776 bytes) sizes match the live manifest read anonymously; the group counts match `data/checks/segment_traits_768876badf.txt`; "published on 2026-12-15" matches the commit that recorded the live builds; no remaining "not yet published" or "once anonymous reads are opened" text for these two trees in `R/`, `scripts/`, `research/`, `CLAUDE.md` or the vignettes.

## Findings

- **[severity: fragile]** scripts/segment_traits_lib.R:22-30 — the comment on `trait_point_pipeline` now holds two figures for the same quantity: the older sentence says the grid moves points "about 2 % of segments south of 49.46 N, ... up to 2.3e-5 degrees", and the sentence this branch adds, three lines below, gives the measured province figures as none north of 49.4637 N and up to 2.481e-5 degrees. A segment moved at 49.4637 N is north of 49.46 N, and 2.481e-5 exceeds 2.3e-5, so the first sentence is contradicted by the second and by `data/checks/air_point_compare_2025.txt`. The new sentence is right; the old figures should be brought to it, since the comment is the one a later editor reads to decide the tolerance (`trait_point_tol` and `air_point_tol` are 1e-7, unaffected). No behaviour changes.
  - **Rule:** code-check.md "One fact derived twice"

No other issues found.

index, diff and changed files read from file
