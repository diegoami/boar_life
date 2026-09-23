# Review 001 — adopt harness, implementation, round 03

- **Revision:** `fec954f3e90ac6bc56e98b05cee5328730cd8e78` (pull request #1,
  `iteration-0-adopt-harness` → `main`; commits since round 02: `f5d6bf0`
  records the round-02 review, and `fec954f` answers findings 7 and 8 and
  records the owner's decision on finding 3).
- **File list (12):** `.github/workflows/check.yml`, `AGENTS.md`, `CLAUDE.md`,
  `PLAN.md`, `PRINCIPLES.md`, `ROADMAP.md`, `design/README.md`,
  `reviews/001-adopt-harness-impl-01.md`,
  `reviews/001-adopt-harness-impl-02.md`, `reviews/README.md`,
  `tools/gates.sh`, `verification/README.md`.
- **How obtained:**
  - `gh pr view 1 --json headRefOid,files` gave head `fec954f…` and the twelve
    files above.
  - `git rev-parse iteration-0-adopt-harness` and `HEAD` both gave
    `fec954f…`.
  - `git diff --name-only $(git merge-base main iteration-0-adopt-harness)..iteration-0-adopt-harness`
    gave the same twelve files.

  Target proven; the working tree was clean. `git show fec954f` touches
  `CLAUDE.md`, `ROADMAP.md` and `tools/gates.sh`. I re-read the changed
  sections of each. `f5d6bf0` adds only the round-02 review file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), the round-01/02 reviewer
  session continued (a re-review after fixes, per `PRINCIPLES.md`).
- **Mode:** Claude.

## What was re-run

- `bash tools/gates.sh` on the branch: `gates: PASS — import clean, 300 frames
  without errors (0 warning line(s))`, exit 0.
- I reproduced the break the pull request's table now lists. On a
  `git archive fec954f` copy outside the repository, I added
  `scripts/extra/unused.gd` with `func oops( -> void:`. The gate printed
  `SCRIPT ERROR: Parse Error: Expected parameter name.` and `gates: FAIL —
  godot --check-only --script res://scripts/extra/unused.gd exited 1`, exit 1.
  This matches the pull request's table.
- CI: `gh pr checks 1` shows `smoke` passing. Run 35904462283 is on head
  `fec954f`, event `pull_request`. Its log shows
  `Godot_v4.7.2-stable_linux.x86_64.zip: OK` and then the PASS line.

## Open findings

3. **Resolved.** I judged how the owner's decision is recorded, not the
   decision itself.
   - **The mark.** `ROADMAP.md:55-57` records it with an owner-decision mark,
     a date, a recommended default and a reason. That is all
     `PRINCIPLES.md:109-110` asks for.
   - **The owning file.** `ROADMAP.md` is where it belongs: the ownership map
     at `PRINCIPLES.md:20` gives "feature requests and artistic license" to
     that file.
   - **The limits are kept.** The license's list is unchanged, and so are its
     limits (`ROADMAP.md:66-68`: intent, scope, done-when and gates, owner
     decisions).
   - **The replacement example stays inside those limits.** "A place to
     explore nobody asked for" sits inside F-1's intent, an exploration game.
     The added clause, "the owner playing it decides whether it stays", agrees
     with the merge policy (`CLAUDE.md:70-71`, owner merges after playing). It
     also agrees with the harness's own "recorded … visible and reversible"
     rule.
   - **No new contradiction.** The slot's product description
     (`CLAUDE.md:39-44`) now matches.
7. **Resolved.** `CLAUDE.md:88-91` adds "a parse error in a script no scene
   loads" to the breaks that turned the gate red. The pull request's break
   table has the matching row, and I reproduced it (above).
8. **Resolved.** `tools/gates.sh:2-4` names the parse step.

Findings 1, 2, 4, 5 and 6 were resolved at round 02, and the files they cite
are unchanged since, apart from the lines above.

## New findings

9. **non-blocking** — `ROADMAP.md:80-81` still carries the harness's
   comparison-run bullet ("A comparison run copies a frozen subset as its task
   list"). That bullet serves a harness testbed, which the owner has just said
   this project is not. It is harmless, since nothing requires a comparison
   run. A later change can drop it or keep it by choice. It needs no action in
   this change.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `580a9fb` (merge of pull request #1 at `301b751`), merged
by the owner's instruction, 2026-09-23.

| done-when (`PLAN.md` iteration 0, `ADOPT.md` §6) | evidence |
|---|---|
| every chosen harness file exists | `PRINCIPLES.md`, `AGENTS.md`, `CLAUDE.md`, `PLAN.md`, `ROADMAP.md`, `design/README.md`, `reviews/README.md`, `verification/README.md` on `main` |
| the slot is filled from this repository; the gates table names commands that run here | `CLAUDE.md` project slot; rounds 01–03 checked the claims against the repository |
| the adapters carry only mode-specific text | rounds 01–03: harness files match `d67c94b` apart from the recorded adaptations |
| every collision is reported | none existed; the pull request body says so |
| the review records and the provenance exist | `reviews/001-adopt-harness-impl-01..03.md`; provenance in the `CLAUDE.md` slot and `PLAN.md` |
| nothing else in the repository changed | the pull request's file list: the harness files, `tools/gates.sh`, `.github/workflows/check.yml` |
| `bash tools/gates.sh` green locally | on `main` after the merge: `gates: PASS — import clean, 300 frames without errors (0 warning line(s))` |
| the `check` workflow green on the pull request | `smoke` passed on `301b751`: actions run 35904603297 |

— Claude Opus 5.5 (claude-opus-5-5), implementer
