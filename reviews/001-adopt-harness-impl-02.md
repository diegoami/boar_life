# Review 001 — adopt harness, implementation, round 02

- **Revision:** `51d4fb05cfce6dfcdc757a87901f275fc51b736e` (pull request #1,
  `iteration-0-adopt-harness` → `main`; commits after round 01: `a817956`
  records the round-01 review, and `51d4fb0` answers it).
- **File list (11):** `.github/workflows/check.yml`, `AGENTS.md`, `CLAUDE.md`,
  `PLAN.md`, `PRINCIPLES.md`, `ROADMAP.md`, `design/README.md`,
  `reviews/001-adopt-harness-impl-01.md`, `reviews/README.md`,
  `tools/gates.sh`, `verification/README.md`.
- **How obtained:** `gh pr view 1 --json headRefOid,files` gave head
  `51d4fb0…` and the eleven files above; `git rev-parse
  iteration-0-adopt-harness` and `HEAD` both gave `51d4fb0…`; `git diff
  --name-only $(git merge-base main iteration-0-adopt-harness)..iteration-0-adopt-harness`
  gave the same eleven files. Target proven; the working tree was clean. The
  round-01 answer, `git show 51d4fb0`, touches `check.yml`, `CLAUDE.md`,
  `PRINCIPLES.md` and `tools/gates.sh`. I re-read each of these files in full.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), the round-01 reviewer
  session continued. `PRINCIPLES.md` allows this for a re-review after fixes.
- **Mode:** Claude.

## What was re-run

- **`bash tools/gates.sh` on the branch:** `gates: PASS — import clean, 300
  frames without errors (0 warning line(s))`, exit 0.
- **The gate on scratch copies of `51d4fb0`** (from `git archive`, outside the
  repository), each run with `PROJECT=<copy> bash tools/gates.sh`:

  | copy | result |
  |---|---|
  | clean | PASS, exit 0 |
  | **finding-1 break:** unreferenced `scripts/unused.gd` with `func oops( -> void:` | `SCRIPT ERROR: Parse Error: Expected parameter name.` and `gates: FAIL — godot --check-only --script res://scripts/unused.gd exited 1`, exit 1 (it was PASS at round 01) |
  | unreferenced script in a directory with spaces (`scripts/sub dir/bad one.gd`) | FAIL, exit 1 — the loop's quoting holds |
  | unreferenced script with a static type error (`var i: int = "text"`) | FAIL, exit 1 |
  | round-01 null call in `_ready` | FAIL, exit 1 — still caught |
  | `@tool extends EditorPlugin` script under `addons/` | PASS, exit 0 — the new parse pass gives no false red on editor-only classes |
  | a second scene whose script fails only at runtime | PASS, exit 0 — outside the gate, as its "covers" cell states |

- **CI:** `gh pr checks 1` shows `smoke` passing. Run 35904115971 is on head
  `51d4fb0`, event `pull_request`. Its log shows
  `Godot_v4.7.2-stable_linux.x86_64.zip: OK` from the checksum step and then
  the PASS line.
- **The checksum step fails closed.** I checked locally that `sha512sum -c -`
  exits 1 on empty input, which is what the step gets when `grep` matches
  nothing or the sums download fails, and exits 1 on a wrong hash. The step
  runs under the default `bash -e` shell without `pipefail`, but the last
  command in the pipe still fails it.

## Round-01 findings

1. **Resolved.**
   - `tools/gates.sh:25-28` runs `--check-only` on every `.gd` file outside
     `.godot/`.
   - The break that passed at round 01 now fails (above).
   - The "covers" cell at `CLAUDE.md:83` now matches the behaviour.
2. **Resolved.** `PRINCIPLES.md:43-45` adds `addons/**`, `export_presets.cfg`,
   `.gitattributes` and `.gitignore`.
3. **Open, and with the owner** (not changed, by the implementer's choice).
   - `ROADMAP.md:55` still says "its content is not the deliverable".
   - This remains non-blocking. `PRINCIPLES.md` gives an owner decision its own
     path, and nothing in the change's aim, correctness or verification depends
     on it.
   - The decision should be recorded in the slot or in `ROADMAP.md` when made.
4. **Resolved.**
   - The CI owner decision now carries its reason (`CLAUDE.md:84`, "the gate
     runs on a clean machine without the local `.godot/` cache").
   - The overlay decision is recorded at `CLAUDE.md:76-78`.
5. **Resolved.**
   - `CLAUDE.md:58-62` now uses `../animal-god` and a description of Unity's
     download cache.
   - `CLAUDE.md:66-68` adds "one machine's absolute paths" to never read or
     echo.
   - A grep of the eleven files finds absolute paths only in
     `reviews/001-adopt-harness-impl-01.md:34,109`, where my round-01 review
     quotes them as evidence. That is a frozen record, and I raise no finding.
6. **Resolved.**
   - `check.yml:8-9` sets `permissions: contents: read`.
   - `check.yml:25` verifies the archive against the release's
     `SHA512-SUMS.txt`, and the step fails closed (above).

## New findings

7. **non-blocking** — `CLAUDE.md:88-91` records the three breaks that made the
   smoke gate fail, but not a break for the parse pass added in this round.
   The pull request body does not record one either. I made the pass fail
   above, so the pass is shown to bite, but nothing in the change records that
   it was made to fail first (discipline 3). Add "an unreferenced script with a
   parse error" to the slot line and the pull request's break table.
8. **non-blocking** — `tools/gates.sh:2-3`, the header comment ("import every
   asset headless, then run the main scene"), does not mention the new parse
   step. This is a comment only.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
