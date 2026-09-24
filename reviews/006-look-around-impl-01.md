# Review 006 — F-4, Look around, implementation, round 01

- **Revision:** `5b224ad9cc066e680b3e1e5a1bc7cc6c69e592d9` (pull request #6,
  `iteration-4-camera` → `main`).
- **File list (11):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `project.godot`, `scenes/main.tscn`, `scripts/boar_controller.gd`,
  `scripts/main_world.gd`, `tools/gates.sh`, `tools/test_camera.gd`,
  `tools/test_camera.gd.uid`.
- **How obtained:**
  - `gh pr view 6 --json headRefOid,files,body` gave head `5b224ad…` and the
    11 files above.
  - `git rev-parse HEAD` gave `5b224ad…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `ecf4542`, which is also `origin/main`) gave the same 11 files.
  - The branch holds three commits: `c5bbd3f` and `63f62af` (the shaping and
    the owner's build-first decision) and `5b224ad` (the build). The shaping is
    reviewed here with the build, as for earlier iterations.

  Target proven. The working tree was clean and was not switched. All breaks
  and probes ran in scratch copies or scratch scripts outside the repository
  (`<scratch>`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer's coordinating session. It had not seen
  the implementation.
- **Mode:** Claude.
- **Contract:** the F-4 block in `ROADMAP.md`: its scope, done-when and
  out-of-scope, and the owner's three decisions. The artistic-license choices
  (the bindings, the ranges, the notch and pad rates) are not judged as
  preferences. They are judged only for what the test can see and what a
  player would notice.

## What was checked

### Done-when 1: `bash tools/gates.sh` is green, locally and in CI

- Locally, on `5b224ad`, the gate printed `gates: PASS — import clean, scripts
  parse, 300 frames, the discovery, fox and camera tests without errors (0
  warning line(s))` and exited 0.
- `gh pr checks 6` shows `smoke pass` and `GitGuardian Security Checks pass`.
  `gh run list --branch iteration-4-camera` gives run `35992756383`, `headSha
  5b224ad…`, `event pull_request`, `conclusion success`. Its log ends with the
  same PASS line.

### Done-when 2: the new test, made to fail first, in the gate and the table

- `godot --headless --path . --fixed-fps 60 --script res://tools/test_camera.gd`
  printed 15 `ok` lines and `test_camera: PASS`, exit 0. The numbers match the
  PR body: the swing 181° with the way straying 0.0°, towards the camera 2.6°
  off, the release 0.0° off; the stick 90°, 0.0° stray; the tilt 69.9° and
  3.0°; 0.92 m above the feet; one notch 0.70 m, at most 0.04 m a frame; 12.00
  and 3.00 m; the D-pad 3.0 → 4.6 m in 0.5 s; `Death1` and 3.00 m.
- The test runs at `tools/gates.sh:88`, and the gate needs its PASS line
  (`tools/gates.sh:97`). The `camera` row and the made-to-fail sentence are in
  `CLAUDE.md`.
- I reproduced three of the PR's thirteen breaks. Each was one edit in a
  scratch copy, run with `PROJECT=<copy> bash tools/gates.sh`. Each gate exited
  1 on the check the PR names:

  | break | first failing check | exit |
  |---|---|---|
  | free look ignored (`if true:` at `scripts/boar_controller.gd:85`) | `with the right mouse button held, the camera swings 181° and the boar keeps its way (strays 179.9°)`, then `…towards the camera (180.0° off) and faces it (179.1° off)` and the stick's `(strays 91.6°)` | 1 |
  | the right stick's button removed from `free_look` in `project.godot` | `with the right stick pressed in held, the camera swings 90° and the boar keeps its way (strays 91.6°)` | 1 |
  | the camera snaps (`camera.global_position = desired`) | `one notch of the wheel down moves the camera out 0.70 m, gliding (at most 0.70 m in a frame)` | 1 |

- **Four breaks of my own passed the gate.** Each was one edit in a scratch
  copy. Each gate exited 0 with `gates: PASS`. A probe on each copy shows that
  the break took effect:

  | break | what the probe shows on the copy | gate |
  |---|---|---|
  | the boar stops while free look is held (`if view_held: direction = Vector3.ZERO` after `scripts/boar_controller.gd:99`) | in 2 s of free look it walks 0.09 m, slowest 0.00 m/s, against 4.40 m and 2.20 m/s on the head; the test itself prints `ok — …the boar walks towards the camera (0.0° off)` | exit 0 (finding 1) |
  | strafing steers by the live camera (`var camera_right := camera.global_basis.x` at `:93`) | W + D held through a 180° free-look swing: the way strays 130.7°; D alone, 180.0°; on the head, 0.0° for both | exit 0 (finding 2) |
  | the stick's deadzone at 0.9 (`scripts/main_world.gd:31`) | the camera does not turn at any tilt from 0.17 to 0.75; only full tilt turns it | exit 0 (finding 3) |
  | the mouse path keeps the old clamp (`orbit_pitch = clamp(…, 0.14, 0.82)` in place of `_turn_view` at `scripts/main_world.gd:70`) | in a windowed run with the mouse captured, dragging up and down stops at 47.0° and 8.0°, against 69.9° and 3.0° on the head | exit 0 (finding 4) |

### Behaviour beyond the test (probes in `<scratch>`, not in the gate)

- **Free look holds the way for every direction on the head.** Forward, W + D
  and D alone through a 183° swing: the way strays 0.0° in each.
- **The boar keeps walking under free look.** 4.40 m in 2 s, never slower than
  its 2.2 m/s walk.
- **The stick's response on the head**, as a share of full speed, against the
  old code: 0.10 and 0.15 → 0 (0); 0.17 → 0.012 (0.17); 0.21 → 0.06 (0.21);
  0.30 → 0.17 (0.30); 0.50 → 0.40 (0.50); 0.75 → 0.70 (0.75); 1.0 → 1.0 (1.0).
  A small diagonal, 0.15 on each axis, turns the camera (0.04), so the actions'
  own 0.2 deadzone does not cut it off.
- **Any pad:** a second pad (device 1) turns the camera at full speed and its
  right stick button holds free look.
- **The mouse path can be reached with a window.** `Input.mouse_mode =
  MOUSE_MODE_CAPTURED` took effect in a windowed run on this machine, and
  parsed `InputEventMouseMotion` events turned the camera to both new bounds.
- **The camera at the bank.** With the boar stopped by the north bank and the
  camera swung outward, the new zoom takes the camera outside the ring: at
  12 m and the default tilt it is at radius 59.8 m and the boar is hidden
  behind the crest, and at 12 m and 3° the whole frame is the bank's outer
  face (finding 5). The old lowest view (8°, 5.8 m) already put the camera
  inside the bank there, so this is not new, only larger.

### Done-when 3: the frames gate

I ran `godot --path . --fixed-fps 60 --script res://tools/test_camera.gd -- --shots=<scratch>/shots`,
which gave `test_camera: PASS`, and looked at all six PNGs at 1280 × 720.

- **`free_look_towards`:** the boar comes down the trail at the camera, face
  and tusks forward, in the walk pose. This is the owner's request, seen.
- **`released_away`:** the boar's back, walking away up the trail.
- **`tilt_lowest`:** a low view along the ground: the horizon at mid-frame,
  the trunks and the far bank beyond the boar. It reads as the boar's eye
  level.
- **`tilt_highest`:** nearly top-down, the boar small and centred, its shadow
  beside it. Readable.
- **`zoom_nearest`:** the boar fills the lower middle; no clipping into it.
- **`zoom_widest`:** the boar small in the clearing, with the trail and the
  treeline. Easy to find at the centre.
- **The hint panel:** its four lines fit inside the panel in every frame, with
  even margins. The longest line, the new one, is about 880 px of the 1000 px
  panel. `UP·DOWN` renders.

### Done-when 4: the owner plays it

This is the owner's check, and it is still open.

### The builder's two choices

- **The boar reads `free_look` itself** (`scripts/boar_controller.gd:85-89`),
  rather than the world exposing a yaw. I agree with it. The boar already
  steers by the camera's basis and reads `move_*` itself, so holding the basis
  is the smallest change and keeps the world free of movement state. It
  freezes the full basis, but the flattening at `:93-98` is safe up to the
  70° tilt. The cost is that two nodes act on one action (the world
  recaptures the cursor on a right click, `scripts/main_world.gd:60-62`), which
  the comment at `:61` states.
- **Stick look moved onto input actions** (`project.godot`, `look_*`;
  `scripts/main_world.gd:73`). I agree with it as well. `Input.get_vector` with
  the same 0.16 deadzone rescales from the deadzone's edge, which removes the
  old jump from 0 to 16% speed there, and it is what lets the test reach the
  stick headless. The PR body understates the curve change, though: "about
  20% slower" holds at half tilt (0.40 against 0.50), but at 0.3 it is 44%
  slower (0.17 against 0.30). Listening to any pad matches the boar's pad
  buttons, which already take any device; movement, running and the left
  trigger still read only the first pad (`scripts/boar_controller.gd:126-151`).
  With one pad, nobody will notice. See finding 3 for the check it lacks.

### Regressions

- The discovery and fox tests place the camera by `orbit_yaw`,
  `orbit_pitch` and `camera_distance`. All the values they set (0.12–0.46 rad,
  5.5 m) are inside the new bounds, neither presses `free_look`, and both
  pass unchanged inside the gate.
- The D-pad left still plays `Death1` (in the test). The D-pad right is still
  matched at `scripts/boar_controller.gd:73-74`, and no action binds it. The
  D-pad up and down had no binding before.
- The right click's recapture is not reachable headless. The code path is
  the left click's, with one more `match` label.

### Scope and records

- **Nothing from the out-of-scope list crept in.** There is no collision, no
  recentring, no sensitivity or invert setting, no lock-on and no photo mode.
- **The records agree** with each other and with the code:
  - `CLAUDE.md`: the product line, the `camera` and `frames` rows and the
    made-to-fail sentence;
  - `README.md`: the two controls rows and the test's name;
  - `ROADMAP.md`: the F-4 block, the status `in review` and the values chosen
    while building (12% a notch; 3 → 12 m in ln 4 / 0.9 ≈ 1.54 s);
  - `PLAN.md`: the iteration row.

  The exceptions are finding 4 and finding 6.
- **Style:** GDScript indents with tabs only. Names follow the surrounding
  snake_case. The comments are `##` doc comments, as in the other scripts.
  There is no new dependency or addon. `tools/test_camera.gd.uid` is
  Godot-written. The `project.godot` block is in the editor's own format.
- **Player-facing text:** the hint line is plain and matches `README.md`
  ("Hold the right button", "Hold the right stick pressed in", "Wheel",
  "D-pad up / down").

## Findings

1. **blocking** — `tools/test_camera.gd:106-109`, `:208` and `:267-268`: the
   test's free-look checks pass when the boar stands still.
   - `_angle` measures the angle between the boar's velocity and a direction.
     `Vector3.ZERO.angle_to(x)` is 0, so a boar that has stopped counts as
     "keeps its way" (`:208`) and as "walks towards the camera (0.0° off)"
     (`:107`). The facing check also passes, because the boar faced the way
     the camera ends up.
   - Break: add `if view_held: direction = Vector3.ZERO` after
     `scripts/boar_controller.gd:99`. The boar stops dead whenever the right
     button is held (0.09 m walked in 2 s). The gate stays green, and the test
     prints `ok` on every free-look line.
   - The done-when (`ROADMAP.md:183-185`) asks that the boar "keeps … walking
     the same way, so it walks towards the camera". The headline check cannot
     tell walking from standing, and a player would notice the break at once.
     The frames gate does not close it either: a still frame of a standing
     boar that faces the camera looks the same.
   - Fix: assert the boar's ground speed while free look is held (for
     example, at least 0.8 × `walk_speed` in every watched frame after the
     first few, or the distance covered during the hold). Also make `_angle`
     fail on a zero vector rather than return 0. Then show the break above
     going red.
2. **non-blocking** — `tools/test_camera.gd:84` and
   `scripts/boar_controller.gd:93`: the test holds only forward, so the
   sideways half of the held view is untested.
   - The scope says that while free look is held, "movement keeps the camera
     direction" (`ROADMAP.md:172-173`), not only forward.
   - Break: take `camera_right` from the live camera at `:93`. The gate stays
     green. With W + D held the way then strays 130.7° through the swing, and
     with D alone 180°.
   - The head is right (0.0° for both). The fix is to hold `move_right` with
     `move_forward` in one of the two free-look runs.
3. **non-blocking** — `scripts/main_world.gd:31` and `:73`: nothing checks the
   stick below full tilt.
   - The test sends only ±1.0 on the right stick. So a deadzone of 0.9, which
     leaves the camera dead until the stick is nearly at its edge, passes the
     gate.
   - This is the part the move to actions changed. A check at half tilt (for
     example, between 0.3 and 0.5 of full speed) and at 0.1 (no turn) would
     pin the curve.
   - For the owner's play, the numbers are in "The builder's two choices"
     above. Also try the right stick held in while pushing it sideways: that
     is the pad's free look, and it can be awkward on some pads. The binding
     is artistic license, so it is the owner's call.
4. **non-blocking** — `CLAUDE.md:92` ("it shares the tilt clamp with the
   stick, and the frames and play cover it"). The PR body says the same.
   - The frames run sends no mouse motion: `tools/test_camera.gd` has no
     `InputEventMouseMotion`. Its tilt frames come from the stick. So only
     play covers the mouse path.
   - A windowed run can reach it. On this machine the mouse captured, and
     parsed motion events turned the camera. With the mouse path set back to
     the old clamp, the gate is green, while the windowed probe stops at 47.0°
     and 8.0°.
   - Either add a check that runs only when not headless (the frames run), or
     correct the sentence to "play covers it".
5. **non-blocking** — `ROADMAP.md:193-194` and the PR body's "For the
   reviewer": at the bank, the wider zoom takes the camera out of the wood.
   - The records name only the trees ("a wide zoom can put the camera inside
     one"). At the north bank, with the camera swung outward, 12 m puts it at
     radius 59.8 m and the boar is hidden behind the crest. At 12 m and 3°, the
     frame is all bank.
   - It is camera collision, which owner decision 2 defers, and the old lowest
     view already clipped into the bank there. So nothing is to be fixed here.
     But the owner should play it knowing, since the Fern Bank sends the player
     to the edge. One line in the out-of-scope entry would record it.
6. **non-blocking** — small record slips:
   - `ROADMAP.md:168` ("the courtship to come") and `:209-211` ("F-3", "the
     sow and the courtship") refer to a request that is not in this branch's
     table. It lives on `iteration-3-the-sow`. The F-4 row at `ROADMAP.md:13`
     says F-3 "is shaped on its own branch", which explains it, but until F-3
     lands, `main` carries references with no F-3 row behind them. Whichever
     of the two lands second will need a table merge.
   - The PR body's "What a passing check would have caught" says the check
     catches "a free look that only half works". Findings 1 and 2 are two
     halves it does not catch.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
One blocking finding remains (finding 1).
