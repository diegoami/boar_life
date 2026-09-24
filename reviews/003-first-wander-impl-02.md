# Review 003 — F-1, The first wander, implementation, round 02

- **Revision:** `ea0e07489f92568841ba0b1e043d722feac4e7f8` (pull request #3,
  `iteration-1-first-wander` → `main`). Two commits follow round 01's
  `6d4aaf5`:
  - `4d33af2` records the round-01 review file;
  - `ea0e074` answers findings 1, 3 and 4.
- **File list (11):** `CLAUDE.md`, `ROADMAP.md`,
  `reviews/003-first-wander-impl-01.md`, `scenes/main.tscn`,
  `scripts/boar_controller.gd`, `scripts/main_world.gd`, `scripts/place.gd`,
  `scripts/place.gd.uid`, `tools/gates.sh`, `tools/test_discovery.gd`,
  `tools/test_discovery.gd.uid`.
- **How obtained:**
  - `gh pr view 3 --json headRefOid,files,body` gave head `ea0e074…` and the
    eleven files above.
  - `git rev-parse HEAD` gave `ea0e074…`, on `iteration-1-first-wander`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same
    eleven files.

  Target proven. The working tree was clean and was not switched.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This continues the
  round-01 fresh-context subagent session, which `PRINCIPLES.md` allows for a
  re-review after fixes. I re-read the current revision.
- **Mode:** Claude.

## What was checked

The fix commit `ea0e074` touches only `CLAUDE.md` and
`tools/test_discovery.gd`. The review file in `4d33af2` is round 01 as I
wrote it. `scripts/`, `scenes/` and `tools/gates.sh` are unchanged since
round 01, so the round-01 probe results still apply to the game code:
- the bank holds on 24 bearings, walking and running;
- every place is reachable, and the trail is clear;
- no trees stand in places;
- quick cards queue correctly.

### Gates and CI

- `bash tools/gates.sh` printed `gates: PASS — import clean, scripts parse,
  300 frames and the discovery test without errors (0 warning line(s))`.
- The discovery test printed 26 `ok` lines and `test_discovery: PASS`. The
  breakdown:
  - 3 start checks;
  - 5 × 2 per place;
  - the closing card;
  - 2 re-visit checks;
  - 2 due north;
  - 8 bearings.

  Every bearing stopped at radius 49.8 m, height −0.18 m.
- `gh pr checks 3`: `smoke pass`, `GitGuardian pass`.
  `gh run view 35920768430` gives `headSha ea0e074…`, `conclusion success`.

### Breaks reproduced

Each ran in a fresh scratch copy of `ea0e074`, outside the repository
(`review3r2_*`), with `PROJECT=<copy> bash tools/gates.sh`. The failing checks
match the PR body's new rows.

| break | failing checks | exit |
|---|---|---|
| the bank's collision body shifted 20 m east (`bank.get_child(0).position.x = 20.0` after `create_trimesh_collision()`) | `walking north from the Fern Bank reaches the edge (radius 48.3 m)`, `the bank stops the boar at bearing 17° (radius 54.8 m, …)`, then 62°, 107° and more | 1 |
| a re-visit shows its card without counting (in `place.gd`, `if found:` calls `_queue_card(place_name)` on the world, then returns) | `walking into every place again shows no card (shows 'The Old Oak')`, the only failure | 1 |
| `place.gd` `if found:` → `if false:` (counts again) | `walking into every place again does not count (reads 'Places found 10 / 5')`, then the no-card check | 1 |

### Frames

I ran `godot --path . --fixed-fps 60 --script res://tools/test_discovery.gd -- --shots=<scratch>/review3r2_shots`.
It wrote 12 PNGs and printed PASS.

- **The cards are at full opacity.** In each of the five place shots and the
  closing-card shot, the brightest pixel in the card band is
  `(247, 229, 184)`. That is the card's `font_color` `(0.97, 0.9, 0.72)` at
  full alpha. Round 01's gate shot peaked at `(198, 179, 142)`.
- **The cards read cleanly.** "The Stone Circle" and "The wood knows you
  now." are crisp over the ground and the ferns.

## Round-01 findings

1. **Resolved.** `tools/test_discovery.gd:167-175`: `_shot_card` waits up to
   60 frames for `modulate.a >= 0.99` before the shot. It is used at `:50` and
   `:53`, and the measured pixels confirm full opacity.
2. **Left open on purpose, and accepted.** The Stone Circle is faint from the
   clearing. The PR body's frames section now names it beside the Wallow for
   the owner to judge in the play-test. That judgement belongs to the owner
   under owner decision 2, and it is the last done-when item.
3. **Resolved.** `CLAUDE.md:39-46`: the product line now describes the wood
   about 110 m across, the earth bank, the five places, and the card and
   counter. `README.md:3` still says "forest clearing", but it is outside this
   change.
4. **Resolved.** `tools/test_discovery.gd:86-97`: `_revisit` walks into all
   five places once all are found, and checks there is no count and no card.
   `:101-116`, `_walk_out_at_bearings`, walks out on eight bearings (17° + k ×
   45°), none of them the trail's. Both are made to fail above. The
   `CLAUDE.md` gates-table row and the made-to-fail sentence are updated to
   match.
5. **Left open on purpose, and accepted.** About 1,000 draw calls is fine for
   this slice, as round 01 said. It is not a change request.

## New findings

1. **non-blocking** — `tools/test_discovery.gd:96`: the passing line reads
   `walking into every place again shows no card (shows 'The wood knows you
   now.')`.
   - The label keeps its last text at alpha 0, so an `ok` line claims the card
     "shows" something.
   - On failure the text is useful. On a pass it misleads a reader of the gate
     log.
   - Printing the text only on failure would fix it, or wording it as
     "(last text '…', alpha …)". This is cosmetic.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `408a9b6` (merge of pull request #3 at `e7d5e31`), merged
by the owner's instruction, 2026-09-24.

| done-when (`ROADMAP.md`, F-1) | evidence |
|---|---|
| `bash tools/gates.sh` green, locally and in CI | on `main` after the merge: `gates: PASS — import clean, scripts parse, 300 frames and the discovery test without errors (0 warning line(s))`; `smoke` passed on `e7d5e31`: actions run 35921271257 |
| the discovery test, made to fail first, added to the gate and the gates table | 26 checks; the break tables are in the pull request description; `CLAUDE.md` gates table |
| the frames gate shows each place and the title card | 12 screenshots, examined in the implementation and in both review rounds |
| the owner plays it and finds all five places without being told where | **not met: the owner found four of five.** The owner merged anyway, 2026-09-24. Recorded as an owner **waiver** of this item (`PRINCIPLES.md`); it is not a pass. The owner does not remember which place they missed (2026-09-24). Review round 01 had flagged the Wallow and the Stone Circle as faint from the clearing. |

— Claude Opus 5.5 (claude-opus-5-5), implementer
