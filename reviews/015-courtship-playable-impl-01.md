# Review 015 — the courtship made playable, implementation, round 01

- **Revision:** `241d178d6b03ce4fdc62a6dd520fb0fdd0a0ecc6` (pull request
  #15, "The courtship made playable (iteration 8)", `courtship-playable` →
  `main`). The base is `main` at `42b2511`.
- **File list (8):**
  - `CLAUDE.md`
  - `PLAN.md`
  - `README.md`
  - `ROADMAP.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
  - `tools/test_sow.gd`
- **How obtained:**
  - `gh pr view 15 --json headRefOid,files` gave the head `241d178…` and
    the 8 files above.
  - `git rev-parse HEAD` in the checkout gave `241d178…`.
  - `git diff --name-only $(git merge-base main 241d178)..241d178` (merge
    base `42b2511`, which is `main`) gave the same 8 files.
  - The head was checked again before this file was written. It had not
    moved.

  Target proven. The checkout stayed on `courtship-playable` at `241d178`,
  clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context
  subagent session selected by the implementer's coordinating session. It
  has not seen the implementation.
- **Mode:** Claude.

## What I checked

I read `CLAUDE.md`, `PRINCIPLES.md`, `reviews/README.md`, the `ROADMAP.md`
block "F-3, second slice, follow-up — The courtship made playable",
`PLAN.md` row 8 and the pull request's body. I read the whole diff of
`scripts/sow.gd`, `scripts/instruction_panel.gd` and `tools/test_sow.gd`,
and the new parts of `tools/test_courtship.gd`: the first-time player, the
step 1 and step 2 checks, the rushes, the ring and the no-way spot.

**One Godot at a time.** Before every Godot start I listed the `Godot*`
processes and waited until none ran. No Godot I did not start was ever
running. Every run used its own fresh `git archive 241d178` copy in my
scratch directory. Each copy was checked for `project.godot` and
`scenes/main.tscn` before Godot started, and deleted only after its Godot
had exited. The runs were one after another, in the foreground.

| run | result |
|---|---|
| `bash tools/gates.sh`, fresh copy | `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets tests without errors (0 warning line(s))`, 1 m 34 s |
| courtship test, seeds 42, 11, 17, 23, 99 | `test_courtship: PASS`, 108 `ok` lines each; the first-time player reached the couple from all four starts on each, in 24–37 s |
| piglets test, seeds 13 and 42 | `test_piglets: PASS` both |
| courtship test, windowed, `-- --shots=<scratch>` | `test_courtship: PASS`, the panel at its 1000 px width, 19 frames, all looked at |
| 5 breaks and 3 probes of my own | below, in the findings and in "Made to fail" |

## Findings

### 1. blocking — the GRUNT flash is too late for a person who reacts to it, and the first-time player reacts faster than any person

The owner's complaint was that he could not tell when to grunt. The
contract answers it with a flash to press on. It lights 0.1 s before the
beat (`scripts/instruction_panel.gd:39`, `FLASH_LEAD := 0.1`), and the
window closes 0.25 s after the beat. A player who presses when he sees the
flash has about 0.35 s from its lighting, including the game's own input
latency.

The first-time player, the done-when's proof that "the panel is enough",
answers the flash 7 frames after it lights: 0.117 s
(`tools/test_courtship.gd:140-142`, "as a person does"). No person reacts
that fast. A simple reaction to a light takes about 0.2–0.25 s, and a real
screen and keyboard add more that a headless run does not have.

I changed only `REACTION_FRAMES` on fresh copies and ran the test at the
gate's seed:

| `REACTION_FRAMES` | reaction | first-time player |
|---|---|---|
| 7 (as built) | 0.117 s | couple from all 4 starts |
| 18 | 0.30 s | couple from all 4 starts, `test_courtship: PASS` |
| 21 | 0.35 s | **stuck in step 2 from all 4 starts**, 4 failures |
| 24 | 0.40 s | **stuck in step 2 from all 4 starts**, 4 failures |

At 0.35 s, the first-time player failed. It ended on this panel:
`… On the beat ○○○○    Misses ●●○ …` (courtship log, first-time-player
check, start (−28, 10)).

The window's edge sits between 0.30 s and 0.35 s after the flash lights.
That covers a quick player on a fast screen, but not a slow or tired one.
Four hits in a row are needed, so a player who lands near the edge half the
time finishes step 2 about one time in sixteen.

The contract's text says "so a player who answers it is on the beat"
(`ROADMAP.md`, line 645). The pull request says "A slower human still lands
in the window". The probe does not bear either out past 0.3 s.

**To fix:**
- Light the flash earlier, for example 0.2–0.25 s before the beat, so that
  a 0.25–0.45 s reaction lands in the window. Or widen the late side.
- Set the first-time player's reaction to a human value (at least 15–18
  frames).
- Better, run the first-time player at a spread of reactions, for example
  0.2, 0.3 and 0.4 s, and fail if any cannot finish.
- Record the new values in the block's invented list.

### 2. non-blocking — cornered in step 1, she runs along her walk even when he stands on it, and runs through him

In step 1, when he comes within 3.5 m she hurries on along her current walk
(`scripts/sow.gd:427-437`). She runs once he is within 3.2 m. The comment
says her walk "never takes her nearer him (_start_lead_walk)". That holds
only when the walk is picked, not later, after he has moved.

My probe (`probe_ahead.gd`) did this 14 times on seed 1, at 7 spots round
the wood:
- walk up to her until step 1 has begun and her walk is under way;
- put the boar 6 m or 9 m ahead of her on that walk;
- walk at her for 4 s.

Every time she hurried, then ran, straight at him:

```
probe_ahead: start (-10, 0) ahead 6 m: nearest 0.01 m, 29 frames she came at him >1.5 m/s, ran true, step 1, wary false
…
probe_ahead: 14 trials, nearest 0.01 m
```

This breaks the contract's "so the first slice's 2.5 m floor holds". In
play she would charge through the boar.

I could not reach that state without putting him there. These runs, all
walking at her, all held the floor:
- `probe_lead.gd`: a boar aiming 2 s ahead of her, seed 1, and 5 s ahead
  of her, seed 2, each from 16 bearings round 4 spots (128 chases). The
  closest was 3.13 m.
- `probe_circle.gd`: a boar that stops, walks round her 6 m off to her
  front, then walks at her (6 reached her front). The closest was 3.50 m.
- `probe_edge.gd`: 127 edge starts, 42 m and 44 m out, the boar 5.7 m off
  on 8 sides, as in the pockets. The closest was 2.76 m.

So I rate it non-blocking. The fix is small, though, and belongs to this
change's invented rule:
- If her way on leads towards him (her way against the direction from her
  to him above zero), pick a new lead walk, as the step-2 branch does with
  `activity_time_left = 0.0`, or turn from him.
- Add a check with the boar on her way.

### 3. non-blocking — the first-time player walks at her whatever the panel says, until step 2

In `_play_as_first_timer`, "Walk after her" (`tools/test_courtship.gd:1752`)
and the fallback (`:1763`) both drive straight at her. So from the first
sighting to the end of step 1, its moves do not depend on the panel's words.

The break `b_stephint` changed step 1's line to "Stand still and let her
come to you, …". It turned the test red on one check only, the `_says`
check for "Walk after her". The first-time player still reached the couple
from all four starts.

In data it is honest. It reads `panel.text()`, the flash's visibility,
where she and the ring are, and his own speed. It never reads her state or
the courtship's numbers. The keys it presses come from the panel's text,
and the ring's spot from the ring.

But the claim "knows nothing but the panel … so the panel is shown to be
enough" rests, for step 1, on the `_says` checks, not on the player. Walking
at her is also what a person does, so the risk is small.

Say so in the gates-table row. Or make the fallback do nothing, so that a
panel with no instruction leaves the first-time player standing.

### 4. non-blocking — "three misses start the row again" no longer does anything a player can feel

Every miss already sets `good_grunts = 0` (`scripts/sow.gd:550`). A beat
with no grunt does too (`:512`). So the row starts again on the first
miss. The third miss only clears the Misses pips and shows
"3 misses — start the row again".

Before this change, three misses sent her back to step 1, and the counter
meant something. Now the panel says "Off the beat — a miss: the row starts
again" on the first miss and shows a Misses counter that counts towards
nothing. In `step2_grunt_miss.png` and `step2_rhythm_mid.png` the
`Misses ○○○` pips sit beside `On the beat ●○○○`.

This meets the owner's decision 2 as written, but it is noise on a panel
meant to be plain. Drop the Misses pips and the three-miss line, or give
the rule a use. Owner's call.

### 5. non-blocking — `Sow.beat_offset()` is dead code

`scripts/sow.gd:532` defines `beat_offset()`. Nothing calls it
(`grep -rn beat_offset scripts tools` finds only the definition). The panel
works out its own offset (`scripts/instruction_panel.gd`, `_show_rhythm`).
Remove it, or have the panel use it so there is one formula.

### 6. non-blocking — Godot crashes (exit 139) are not recorded in the gates table

I saw `godot --headless --path . --import` exit 139 (segfault) twice in 24
imports on fresh copies (23 of my own runs and the gate's): the `b_sow5` copy and the piglets seed-13 copy.
Both came after the import had printed `[ DONE ] import` and while it
printed `loading_editor_layout`. The tests after each ran normally. I kept
both logs in my scratch directory.

The pull request reports two more exit-139 crashes of the builder's, after
test output. It records them only in its body.

The smoke row's failure model lists one earlier `--import` crash with no
log (review 013), and says to record every flake seen. A crash in the
gate's own `--import` would turn the gate red.

This is not caused by this change: `tools/gates.sh` and the assets are
unchanged. The record belongs in the smoke row. Record these four
sightings there, or in a follow-up.

## The contract, point by point

- **Owner decision 1, step 1 much easier:** met. Walking 3–12 m fills the
  bar whatever way she goes (`_court`, step 1). Nearer than 3.5 m she steps
  on ahead. In steps 1–2 only a run or an attack frightens her: the test
  counts no frame wary there on six seeds, and the sow test's walking
  chases never make her wary. The one defect is finding 2.
- **Owner decision 2, a rhythm bar:** built as specified: 1.2 s beat, window
  0.25 s either side, a marker sliding to a line, a GRUNT flash, three
  misses keeping step 2. The frames show it plainly.
  - `step2_rhythm_mid.png`: the marker left of the green window, GRUNT dim.
  - `step2_rhythm_beat.png`: the marker on the line, GRUNT lit in yellow.
  - `step2_grunt_miss.png`: a hit shown green in the window.

  Finding 1 is about the flash's timing, not its look. Finding 4 is about
  the Misses counter.
- **Owner decision 3, a scare keeps the step:** met. Rushes in steps 1–4
  keep the step (`resume_step`). Walking up goes on from it, with that
  step's progress begun again, and the panel says so, as
  `panel_calm_again.png` and `rushed.png` show.
- **Steps 3 and 4 and the ring:** met. The ring is yellow, and green in
  reach (`step3_ring.png`). The side check allows for his body, and the
  break `b_ringside` turned the trunk check red.
- **The panel at every moment:** readable and plain in all 19 frames, and
  every line fits the 1000 px width (the windowed run's own check). Its
  step-2 flash is the concern of finding 1.
- **The deferred items:**
  - Courtship seed 42 passes, which I ran.
  - The untested random pass is removed. `range(5)` became `range(4)`, and
    the pass-4 branch is gone.
  - The opening line shows only on a real start. A resume says "goes on
    from step N".
  - At (−46, 0) the panel says she waits and to walk after her, and doing
    so finishes step 1 (`_no_way_on`, green on every seed I ran).
  - The `CLAUDE.md` courtship row is rewritten, with its historical probes
    marked as "of step 1 before iteration 8".
  - The unwrapped line is wrapped: no prose line outside the table is
    longer than 80 characters.
- **The two changes beyond the decisions:** both are recorded in the
  block's invented list, which is reversible.
  - The cornered run along her way is in the step 1 bullet. Its flaw is
    finding 2.
  - The couple wandering after one stand
    (`stationary_in_a_row >= 1`, `scripts/sow.gd`, `_next_activity`) is in
    the couple bullet. It is sound: the piglets test passes on the default
    seed and on seeds 13 and 42, and seed 42's courtship couple check
    passes.
- **`tools/test_sow.gd`:** changed only as the new rule requires.
  - The walking chases now check that the courtship begins at 5 m, that she
    steps ahead at 3.5 m, and that she is never wary.
  - The two corner chases still require her run at 3.2 m.
  - The settle count now counts the eight frights, and I recounted:
    3 running + 2 attacking chases + 3 standing attacks that frighten her.
  - A sow still leading him may be as near as 3 m when he stops.

  The floor and the 70% coverage checks are unchanged.
- **Nothing else broken:** the gate is green, with the fox, camera and
  discovery tests inside it. The piglets path through `Sow._bond()` passes
  on three seeds (`_bond()` now also clears `resume_step`). The edge
  pockets and grain checks pass on six seeds.
- **The gates table against the tests:** the courtship row matches the test
  I read: 108 checks. It names the first-time player's 7-frame reaction
  honestly, which finding 1 asks to change. The sow row's "eight" matches.
  The frames row lists the frames the run saved.

## Made to fail, spot-checked

Each break ran on its own fresh copy, one Godot at a time. The failure
counts agree with the pull request's record where it names the same break.

| break | where | result | the record says |
|---|---|---|---|
| a scare forgets the step (`resume_step = 0` in `_stop_courtship`) | `scripts/sow.gd` | courtship test red, **39** failures, among them "the courtship waits at step 1" and the goes-on checks | 39 |
| three misses send her back to step 1 | `scripts/sow.gd`, `_on_boar_grunted` | red, **31**, first on "three grunts off the beat … start the row again, still in step 2 … (step 1 …)" | 31 |
| the ring always on his side | `scripts/sow.gd`, `_show_ring` | red, **1**, on "with a trunk 2.82 m out … the ring goes to her other side" | (the ring's short body check, 1) |
| step 1's line tells him to stand still | `scripts/instruction_panel.gd` | red, **1**, the `_says` check only; the first-time player still passed (finding 3) | not in the record |
| the step-ahead distance at 5 m | `scripts/sow.gd` | sow test red, **7**: five walking chases "stepped ahead at 5.0 m", and both corner chases "never ran" | 7 |

The claim that each break is red on the check written for it held in all
five.

## Summary

Finding 1 is blocking. It goes to the heart of the owner's complaint. The
flash that tells a player when to grunt lights too late for a person who
reacts to it. The first-time player that is meant to prove the panel is
enough reacts in 0.117 s, and at a human 0.35 s it cannot finish step 2
from any start. The fix is to light the flash earlier, or widen the late
side, and to test the first-time player at human reaction times.

Findings 2–6 are:
- a floor breach reachable only with the boar on her walk's way;
- the first-time player ignoring step 1's words;
- a Misses counter that counts towards nothing;
- dead code;
- Godot crashes not yet recorded in the gates table.

The rest of the contract is met. The gate is green, the seeds I ran pass,
and the frames are plain.

No Godot process of this review is left running: the last check found
none, and every scratch copy is deleted.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
A blocking finding remains.
