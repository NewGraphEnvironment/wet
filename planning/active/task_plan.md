# Task: Backlog move 41: The rest of the archived planning text (#307)

If we do it: the archived planning records read cleanly for an outside reader, past the eight READMEs move 36
reworded. If we never do: lines in archived working and review records keep naming internal tooling and local paths a
reader of this repo cannot open, which is harmless but confusing, and git keeps the old wording either way.

One member, #301 (batch 47). One phase, one pull request. No rerun and no code.

## Decisions

Answered by the owner at the plan gate, 2026-12-19 (in #307's last "Answered at the plan gate" subsection):

1. How much of the remaining wording is worth changing: (a), only the 14 lines a reader is likely to open (4 in archive
   READMEs, 9 in `planning/backlog.md`, 1 in `CLAUDE.md`). Working and review records stay as they are. One small pull
   request closes #301.
2. If working and review records are reworded, which mentions: (b). Not reached, since 1(a) leaves those records alone.
3. Under 1(b), archives written after move 36's pass: (a). Not reached, for the same reason.
4. Whether the `CLAUDE.md` rule for new archive READMEs covers slash commands: (a), no. One clause says a command name
   may be written, since it says what it does. No command line is reworded anywhere.

## Decided at the gate

No plan gate in this pane; these are mechanism, decided while drafting and after the plan review (2026-12-19).

- The search patterns and private names stay outside the repo: not in a tracked file, commit message, pull request or
  issue. This machine's memory notes for #301 hold every pattern behind the counts below, and anything else the
  issue's text leaves out. If those notes are not present, stop and say so.
- Machine names stay unless decision 2(b) takes them: this repo's conventions keep a host label where the machine is
  the subject of a measurement, and an evidence citation needs the machine its logs are on. Under 2(b) any other host
  label becomes "the build machine" or "the other machine".
- A reworded path keeps what it cites. Keep the checkout the old path names: "the main checkout's `data/logs/101/`",
  or "the #16 worktree's `data/logs/77/`" for a numbered worktree. Keep the machine label. A file outside any
  checkout is "a script kept outside the repo", with its file name.
- A private name counts only where it means the repository or tool: an ordinary word or place name spelled the same
  stays.
- Code files kept in the archive (four `.R` files, 7 matching lines) are not edited: they record what ran.
- `research/`, `data/checks/`, `R/`, `scripts/` and the synced block of `CLAUDE.md` are not touched.
- One pull request, whatever the line count.
- A later backlog sweep may write such names into `planning/backlog.md` again. That is accepted, and is not a failed
  build.

## Phase 1: reword what the gate chose

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 307 307-backlog-move-41-the-rest-of-the-archived --batch 47`
      (`T` as `/planning-init` step 2 sets it). On a non-zero exit or any line but `FREE`, build nothing of this batch:
      write the line under `## Open decisions` and stop
- [x] Read the owner's answers in #307's last `### Answered at the plan gate`, record them here and move them out of
      `## Open decisions`. Decision 1 unanswered: ask and stop. Decisions 2 to 4 unanswered: apply their defaults
- [x] Read this machine's memory notes for #301 and follow them. Keep the list of matching lines in the session's
      scratch directory
- [x] `git merge origin/main`, then recount every class at that commit, READMEs and other records apart, leaving out
      move 36's archive and `planning/active/`, and write the counts (counts only) in `findings.md`
- [x] (1(a) chosen, so 1(c) does not apply) If 1(c): comment on #301 with the owner's words and close it; tick move 41's row and batch box in
      `planning/backlog.md` with #301's address; skip the two rewording boxes below. Decision 4, verification, commit
      and pull request still apply (the pull request closes #307)
- [x] Lines outside the working records, 14 in all: the 4 README lines the local-path search matches (other paths on
      the same lines included; the fifth README with a home-relative path names a config file, decision 2(b)'s class);
      the 9 lines of `planning/backlog.md` naming the private repository or a script of it (two phrases wrap over two
      lines, so reword the phrase, not the line); the 1 hand-written line of `CLAUDE.md` above the synced block. Each
      says what the thing does, with its numbers and claim unchanged
- [x] (1(a) chosen, so not reached) Only under 1(b): the working and review records, in the classes of decision 2 and the archives of decision 3,
      and under 2(b) the READMEs' lines of the added classes too. Keep one table of name to description outside the
      repo and apply it name by name, reading each changed line: a quoted command keeps its meaning ("ran the
      research-file check")
- [x] `CLAUDE.md`'s archive README rule: the clause decision 4 chose; under 4(b) also the slash-command lines
- [x] Verify (below), commit, and open the pull request, which closes #307 and, under 1(a) or 1(b), #301

## Validation

- [x] List each removed span with its replacement (outside the repo), strip those pairs from both sides, then compare
      the numbers and the code spans of each changed hunk: equal, any dropped number listed with its reason. The
      comparison fails on one digit changed by hand, and again on one code span changed by hand
- [x] The searches rerun against the recount. Under 1(a): archive README path lines 4 to 0; `planning/backlog.md` name
      and script lines 9 to 0; `CLAUDE.md` above the synced block 1 to 0; archive name lines unchanged and archive path
      lines 4 fewer; `git diff --name-only origin/main...HEAD` lists only those READMEs, `planning/backlog.md`,
      `CLAUDE.md` and `planning/`. Under 1(b): every match left in scope is listed with its reason (a homonym, a code
      file, a class not chosen). Under 4(b) the README slash-command lines also reach 0
- [x] The name search over the added lines (the commit message and PR text are checked again before they are posted) of `git diff origin/main...HEAD`, over `git log origin/main..HEAD --format=%B`
      and over each issue or pull request text before it is posted finds nothing (the member-check command above, until
      the archive step rewords it, is the one exception)
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion: the README follows the rule, and this issue's own records are reworded first,
      whatever the answers (the member-check command, the resume block's checkout path and the review round files among them)

## Counted at 29af034f (2026-12-19)

Lines and files under `planning/archive/`, leaving out move 36's own archive. Each is a floor from a text search.

| class | lines | files | of them in READMEs | #301's count |
|---|---|---|---|---|
| internal checker, helper script or repository names | 169 | 96 | 0 | 115 in 61 |
| local paths | 172 | 102 | 4 | 141 in 85 |
| slash commands | 923 | 370 | 26 | not counted |
| machine names (may include false matches) | 685 | 198 | 91 | not counted |
| local config files | 29 | 13 | 0 | not counted |

Home-relative and temporary paths outside that search: about 60 more lines. One further private name: 6 lines in 3
files. Other private repositories and tools by name are not counted: several of those names are ordinary words.
