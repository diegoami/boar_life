# Review 001 — adopt harness, implementation, round 01

- **Revision:** `0a1b16d5112a574c17bd640bbfa267d19435bfe8` (pull request #1,
  `iteration-0-adopt-harness` → `main`).
- **File list (10):** `.github/workflows/check.yml`, `AGENTS.md`, `CLAUDE.md`,
  `PLAN.md`, `PRINCIPLES.md`, `ROADMAP.md`, `design/README.md`,
  `reviews/README.md`, `tools/gates.sh`, `verification/README.md`.
- **How obtained:** `gh pr view 1 --json headRefOid,files` gave head
  `0a1b16d…` and the ten files above; `git rev-parse iteration-0-adopt-harness`
  and `HEAD` both gave `0a1b16d…`; `git diff --name-only
  $(git merge-base main iteration-0-adopt-harness)..iteration-0-adopt-harness`
  gave the same ten files. Target proven; the working tree was clean.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session that had not seen the implementation.
- **Mode:** Claude.

## What was checked

- **Harness diffs** against `git -C harness_template show origin/main:<file>`
  (`d67c94b`): `AGENTS.md`, `design/README.md`, `reviews/README.md`,
  `verification/README.md` are byte-identical. `PRINCIPLES.md` differs only in
  the conservative-floor path list (lines 42–45). `CLAUDE.md` differs only
  inside the slot markers. `PLAN.md` differs in the iteration rows, the fork row
  and the added provenance line; `ROADMAP.md` only in the F-1 row. Every
  difference is an adaptation; I found no invented rule. (All four adapted
  files also differ from `r4`, as expected, since the text is `main`'s.)
- **ADOPT.md §6:**
  - Every chosen file exists. `design/` is kept, which matches
    `design: required` for OpenCode with `modes: both`.
  - The slot is filled from this repository, and I checked its claims:
    - `.godot/` is gitignored;
    - the GLB is 5.2 MB and the PNG 4.6 MB;
    - `animal-god` is a clone of `diegoami/boar_life` at `c3df42d`;
    - `%APPDATA%\Unity\Asset Store-5.x\RedCambala` exists;
    - the editor is `4.7.2.stable.mono`;
    - both scripts indent with tabs only;
    - `project.godot` has an inert `[dotnet]` section.
  - All four gate commands run here: smoke (below); frames, which wrote 60
    PNGs and exited 0, and frame 59 shows the clearing, the boar and the HUD;
    CI (below); and play, which is the same binary.
  - The adapters carry only mode text, verbatim from the harness, and I found
    no contradiction with `PRINCIPLES.md`.
  - The PR body reports that there were no collisions, which is true: before
    this change the repository had only `README.md`, and that file is
    untouched.
  - Provenance is recorded at `CLAUDE.md:98` and `PLAN.md:59`.
  - Nothing outside the ten files changed.
- **Gate, reproduced:**
  - `bash tools/gates.sh` on the branch: `gates: PASS — import clean, 300
    frames without errors (0 warning line(s))`, exit 0.
  - On a clean `git archive` copy with no `.godot/`, run as
    `PROJECT=<copy> bash tools/gates.sh`: PASS, exit 0.
  - CI run 35903463808 ran on head `0a1b16d`, event `pull_request`, and
    printed the same PASS line.
- **Break claim reproduced** (scratch copy `review_b1_null`): I added
  `var broken: Node = null; broken.queue_free()` to `_ready` in
  `boar_controller.gd`. The gate printed `SCRIPT ERROR: Cannot call method
  'queue_free' on a null value.` and `gates: FAIL — 1 error line(s)`, exit 1.
- **Extra breaks:**
  - `run/main_scene` pointed at a missing scene: FAIL, exit 1 (the
    `--quit-after` step exits 1).
  - A new, unreferenced script with a parse error: PASS, exit 0 (finding 1).
  - A second scene whose script fails at runtime: PASS, exit 0. That is
    expected for "the main scene runs", and the table says so.

## Findings

1. **non-blocking** — `tools/gates.sh:23-24` (`run --import` then
   `run --quit-after "$FRAMES"`) never parses a script that the main scene does
   not load.
   - **Reproduced:** in a copy with `scripts/unused.gd` containing
     `func oops( -> void:`, the gate printed `gates: PASS … (0 warning
     line(s))` and exited 0. `--import` does not compile GDScript.
   - **Why it matters:** the `CLAUDE.md:77` "covers" text is accurate ("the
     main scene runs 300 frames"). The adoption PR body, which
     `CLAUDE.md:82-85` cites as the evidence, says otherwise: it says a passing
     gate would have caught "any script that fails to parse". Only scripts
     reachable from `main.tscn` are covered. Today both scripts are reachable,
     so nothing is missed now. The first new scene, autoload-less helper or
     `class_name` utility would be missed silently.
   - **Fix:** add a pass over the tracked `*.gd` files:
     `"$GODOT" --headless --path "$PROJECT" --check-only --script res://<file>`.
     I verified that it exits 1 with `Parse Error: Expected parameter name.` on
     the broken copy, and 0 with no `ERROR` line on both current scripts.
     Otherwise, correct the PR body's claim.
2. **non-blocking** — `PRINCIPLES.md:42-45` swaps the harness's "the package
   manifests" for Godot paths but has no equivalent for dependencies. A diff
   that only adds `addons/**` (an editor plugin) is not caught by the floor,
   yet `CLAUDE.md:88-89` requires an owner decision for one. The same gap holds
   for `export_presets.cfg` and `.gitattributes`: the latter decides that
   `*.glb`/`*.png` are binary. The (a)–(d) test still applies, so this is a
   gap in the floor, not a contradiction. Consider adding `addons/**`,
   `export_presets.cfg` and `.gitattributes`.
3. **non-blocking** — `ROADMAP.md:55`, "The project exists to exercise the
   process; its content is not the deliverable.", is the harness's toy-project
   text kept verbatim. It conflicts with the slot's product at `CLAUDE.md:39-44`
   ("It is for the owner, and for players who like calm, wandering exploration
   games"). Whether the agent's artistic license (`ROADMAP.md:53-71`) applies
   to this game is an owner decision. Record it, or adapt the sentence.
4. **non-blocking** — `CLAUDE.md:78` records the CI owner decision with a
   recommended default but no reason; `PRINCIPLES.md:109-110` requires "a
   recommended default, the reason, and an owner-decision mark". Also, the
   overlay decision (`PLAN.md` + `ROADMAP.md`), which the PR body lists as an
   owner decision, is not recorded in the slot or in `PLAN.md`. ADOPT.md §5
   (Claude, step 1) asks for the answers to be recorded in the slot.
5. **non-blocking** — `CLAUDE.md:58-65`: the harness slot template lists "one
   machine's paths" under never read or echo. This slot's never-echo list
   drops that category, and the slot itself records `C:\Users\diego\projects\…`
   and `%APPDATA%\…` paths. That is low risk in a private repository, but
   either say that these local paths may be named here and nowhere else, or
   list them.
6. **non-blocking** — `.github/workflows/check.yml:8-25` has no
   `permissions:` block, so the job gets the repository's default token
   scope; `contents: read` is enough. The Godot zip is downloaded without a
   checksum check. This is hardening only. The trigger set, Godot version and
   `GODOT` hand-off are correct, and the run is green on the head.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
