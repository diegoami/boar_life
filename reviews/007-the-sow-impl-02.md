# Review 007 — F-3, The sow at the Wallow, implementation, round 02

- **Revision:** `0515626d9349417b63c21f135dc96b6140c00e3b` (pull request #7,
  `iteration-3-the-sow` → `main`).
- **File list (15):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `reviews/007-the-sow-impl-01.md`, `scenes/main.tscn`,
  `scripts/boar_controller.gd`, `scripts/fox.gd`, `scripts/sow.gd`,
  `scripts/sow.gd.uid`, `scripts/wary_animal.gd`,
  `scripts/wary_animal.gd.uid`, `tools/gates.sh`, `tools/test_sow.gd`,
  `tools/test_sow.gd.uid`.
- **How obtained:**
  - `gh pr view 7 --json headRefOid,files` gave head `0515626…` and the 15
    files above.
  - `git rev-parse HEAD` gave `0515626…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same 15
    files. The merge base is still `fea4ed4`, which is also `origin/main`
    after a fetch.
  - Since round 01 (`a1a5cd8`) there are four commits:
    - `b8dff75` records my round-01 file. It is unchanged from what I wrote.
    - `3dd36e0` and `9c76c10` are the builder's answers.
    - `0515626` is from the coordinating session: the drift bound.

  Target proven. The working tree was clean and was not switched.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This is the same
  fresh-context subagent session as round 01, continued for the re-review as
  `PRINCIPLES.md` allows. It was selected by the implementer's coordinating
  session and has not seen the implementation.
- **Mode:** Claude.
- **Contract:** as in round 01, the first slice of the F-3 block in
  `ROADMAP.md`, now with the detour rule recorded under artistic license
  (`ROADMAP.md`, "her home").

## How Godot was run this round

- I ran one Godot process at a time. No run was windowed, and no frames were
  taken this round, since the look is unchanged.
- Every break used a fresh copy with its own name, made by
  `git archive HEAD` into `<scratch>/r2/c_<break>`. I checked that the edit
  landed with `diff` against a pristine copy, and checked for `project.godot`
  and `scenes/main.tscn` in the copy before starting Godot. No copy was
  deleted or reused.
- At the end, `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"`
  found no Godot process.
- **A disclosure about round 01.** In round 01 I ran some Godot processes in
  parallel, each on its own copy or on the repository:
  - the three break gates;
  - the two long-chase probes;
  - the two stranding probes.

  No copy was deleted under a running process, and each result came from its
  own tree, so I stand by the round-01 numbers. But it went against the rule
  the owner has now set. Everything in this round ran one process at a time.

## What was checked

### The gate and CI

- Locally, on `0515626`, the gate printed `gates: PASS — import clean, scripts
  parse, 300 frames, the discovery, fox, camera and sow tests without errors (1
  warning line(s))` and exited 0. The warning is Jolt's; see "The Jolt
  warning" below.
- The sow test alone printed 69 `ok` lines and `test_sow: PASS`. Its numbers
  match the PR body:
  - The coat: luminance 0.148 against 0.109, and saturation 0.07 against
    0.61.
  - 1,237 calm walks from 31 spots.
  - Both cornering chases run at 3.2 m and 3.3 m.
  - She is home from all eight homecoming spots, the slowest in 97 s, with a
    drift of at most 5.6 m.
  - Carried away in the middle of a detour, she is home in 93 s.
  - 13 settles.
- The fox test's output is identical to round 01's head run and to `main`'s,
  apart from the engine banner.
- `gh pr checks 7` shows `smoke pass` and `GitGuardian Security Checks pass`.
  The run is `36039867635`, `headSha 0515626…`, `event pull_request`,
  `conclusion success`. Its gate line reports `0 warning line(s)`.

### Breaks, one at a time, each on a fresh copy of `0515626`

| break | edit | gate | first failing check, or the lone run |
|---|---|---|---|
| no detour | `return false` in place of `return not _at_home() and _start_detour(…)` (`scripts/sow.gd:183`) | exit 1 | `the calm sow finds walks everywhere … (960 walks from 31 spots; 0 walks from (-20.0, -38.0); 0 walks from (34.0, -20.0); …`, then `left at 8 spots … (from (-20.0, -38.0) not in 180 s …` |
| the detour not restarted after a carry | `if detour_side == 0.0:` (`:195`) | exit 1 | `carried from (-13.9, -14.7) to (34.0, -20.0) while going round a trunk, she still walks home (not in 180 s, at (34.0, -20.0))` |
| the boar's colours on her coat (my round-01 b2) | greyness 0, lightness 1, tint (1, 1, 1) in `scenes/main.tscn` | exit 1 | `her coat is clearly lighter and greyer than his …: luminance 0.109 against 0.109 …, saturation 0.61 against 0.61` |
| **detour unbounded** | the reach filter removed (`:204-205`) | **exit 0** | lone run: `slowest 98 s`; `never gets more than 7 m farther out … (at most 6.3 m)` |
| **detour forgets its side** | a new random side after the restart check, at every step (after `:197`) | **exit 0** | lone run: `slowest 100 s`; `(at most 3.5 m)` |

These agree with the PR body, and the two green ones are as it records. My
edit for "forgets its side" keeps `detour_from`, so my slowest time is 100 s
where the PR's is 91 s.

### Round-01 finding 1: stranded away from home

Re-run on `0515626`, one process at a time:

- **The grid probe** is my round-01 probe, now also reporting drift and the
  mean time. It covers 131 free spots on a 6 m grid with the boar parked
  outside the wood, and gives her 240 s from each spot. I did not reset the
  detour between spots, so each run starts from wherever the last one left
  her, as a chase would.

  | seed | never home | slow | mean time home | largest drift |
  |---|---|---|---|---|
  | 9 | 0 | 0 | 42.6 s | 2.3 m |
  | 10 | 0 | 0 | 43.3 s | 5.8 m |
  | 11 | 0 | 0 | 42.3 s | 3.9 m |

  Round 01 had 4 of 131 stranded. Seed 11 is the one the PR says was
  interrupted.
- **The stranding probe** chases her from the Wallow's middle through the
  real controller, 16 bearings each, with the boar then parked outside the
  wood. Round 01 left her stranded 5 times in 32; now 0 times.
  - Running for 20 s (seed 31): 0 of 16 stranded.
  - Walking for 45 s (seed 32): 0 of 16 stranded.
  - The slowest homecomings were 99 s and 106 s.
- **Reading the code.**
  - `_start_detour` (`scripts/sow.gd:192-210`) runs only when no homeward
    walk is found, and only away from home.
  - Each step goes through the same `_open_way` (`:215-220`), so it keeps out
    of places, the boar's way and blocked ways.
  - The detour ends at 3 m of progress (`:163-166`), and restarts when a
    chase carries her more than 6 m beyond it (`:195`).
  - If both sides are shut, it returns false. She then stands and tries
    again at the next activity.

  The grid, the chases and the eight homecoming spots over ten seeds (below)
  found no spot where that repeats for good.
- **The test** now leaves her at the eight spots, which include all of mine
  (`tools/test_sow.gd:51-55`). It also carries her away in the middle of a
  detour (`:591-607`), and both of those went red on their breaks.
  - The spots come from my probe, so they test the places this code once
    failed. The wider grid stays a scratch probe.
  - I accept that for a gate that runs on every change: one seed of the
    grid is about 95 minutes of simulated time, several minutes to run.

**Resolved.**

### The two rules the gate cannot show: keeping to one side, and the 6 m cap

The gate stays green without either rule, so I measured them where detours
happen: the test's eight homecoming spots, over ten seeds each, 80
homecomings per variant, on the head and on the two break copies.

| variant | never home | mean | slowest | largest drift | the slowest spot |
|---|---|---|---|---|---|
| head | 0 | 71.0 s | 102 s | 5.0 m | (34, −20), 102 s |
| detour unbounded | 0 | 71.0 s | 102 s | 5.0 m | the same, spot for spot |
| detour forgets its side | 0 | 72.3 s | **145 s** | 5.1 m | **(−20, −38), mean 70 s against 60 s, slowest 145 s against 71 s**, 34 detour walks against 22 |

On the grid, the unbounded copy matches the head on seeds 9 and 10 and
differs only slightly on seed 11 (largest drift 4.9 m). The forgets-side
copy is no slower on the grid (mean 42.2–43.2 s), because few grid spots need
a detour.

- **Keeping to one side earns its place.** Behind Beech Hollow, where she has
  to go round a place's 8 m clear ground, a sow that picks a new side at every
  step goes back and forth: 12 more detour walks over the ten seeds, and one
  homecoming took twice the slowest time with the rule. That is what the rule
  is for, and it costs two lines. The gate's single seed cannot see it: the
  forgets-side copy's slowest was 100 s there, under the 180 s bound. I would
  keep the rule and record this measurement as its reason. A gate check would
  need many seeds at that spot, which is too slow for every change.
- **The 6 m cap binds nowhere in this wood.** Across 80 homecomings and
  3 × 131 grid spots, lifting it changed nothing I could measure. Only the
  test's own sequence moves (6.3 m against 5.6 m). It is a safety bound
  against a detour that walks off round a large obstacle, and it does no
  harm. It may keep its place as that, recorded as unguarded.
  - The drift check added in `0515626` (`DRIFT_LIMIT := 7.0`,
    `tools/test_sow.gd:65`) does not hold the cap. The commit message gives
    that as its reason ("no check held it"), and the break still passes.
  - What the check does hold is a behaviour worth keeping: she does not
    wander far out on her way home.
  - Its 7 m is 1.2–1.4 m above the largest drifts measured: 5.6 m in the
    gate, 5.8 m on the grid and 6.3 m with the cap lifted. It is
    deterministic, but it is set from few measurements. The PR body says all
    this plainly; see finding 2 for the records.

### Round-01 findings 2–4

- **2, the coat.** Resolved.
  - `_check_coat` (`tools/test_sow.gd:229-260`) runs the texture at the
    model's own UVs through a GDScript copy of the shader's ALBEDO line. It
    is guarded by that line's exact text (`:234`), so a changed shader fails
    rather than going unchecked.
  - My b2 break now goes red.
- **3, the long line.** Resolved: `ROADMAP.md` is rewrapped.
- **4, the fox's defaults.** Resolved.
  - `scripts/fox.gd` sets `PROBE_HEIGHT` and `BLOCKED_WEIGHT` itself.
  - The base now defaults both to 0.0 (`scripts/wary_animal.gd:44,48`), so a
    new animal that forgets to set them gets a probe at its feet, and every
    way would read as blocked. That fails loudly, which is better than
    silently taking the fox's tuning.
  - The fox's output is unchanged.

### Other changes since round 01

- **Two cornering chases replace (0, 43).** The PR body and the test's
  comment record that the old start cornered her in only half of twelve
  seeds. Each chase now begins with her grazing in place
  (`activity_time_left = 30.0`). Both new chases corner her (3.2 m and
  3.3 m). This is a real flake found and fixed in building, and it is
  recorded.
- **The calm-walk check away from home is relaxed.**
  - A walk may now end up to 6 m farther from home.
  - From the open spots 22–34 m out, three in four must lead nearer.
  - This follows from the detour, and the homecoming checks now hold the
    stronger property, getting home.
- **The chasing and wary code is unchanged** for her, so I did not repeat
  round 01's 528 long chases.

### The process incident

- The builder ran breaks in parallel on one reused scratch copy. One run
  deleted the copy while another was starting Godot in it, and the owner saw
  Godot's "cannot find the main scene" alert boxes.
- The coordinating session stopped the builder, discarded the builder's
  results, and re-ran every break itself, one at a time, on fresh copies
  checked for the project files.
- **I accept that handling.** The PR body keeps the builder's results out of
  the record and the re-run's in it. My own five breaks this round agree with
  the re-run's table.
- The rule ("one Godot at a time, fresh named copies, check the project files
  first") lives only in the PR body and the coordinator's instructions. It is
  a process rule that protects the owner's screen, and it applies to every
  future builder and reviewer. It belongs in the project slot. That needs an
  owner decision, so it is not a finding against this change (see the
  closing note).

### The Jolt warning

- The line is `WARNING: Jolt Physics job system exceeded the maximum number
  of jobs … Waiting for jobs to become available`.
- It is not new in `0515626`. My round-01 probe logs on `a1a5cd8` hold it
  once each, in five of them: the two long-chase probes, the grid probe and
  the two stranding probes.
- In a round-01 chase probe it came after about 18 chases. In the round-02
  lone sow test it came straight after the coat check, before the calm walks
  are sampled.
- Those probes sample no calm walks in bulk. So the PR body's guess, "the
  calm-walk sampling firing hundreds of her steering casts in one frame", is
  not supported by what I see. It looks like an intermittent engine warning
  under this machine's Windows scheduling.
- CI on Linux reports 0 warnings.
- The gate fails only on `ERROR:` lines and counts warnings, so it neither
  hides nor fails on this.
- The results stay deterministic: the sow test's numbers matched the PR's
  exactly, with the warning present.
- No action on the code. The PR body's explanation should say "cause unknown;
  also seen on `a1a5cd8`" rather than name a cause.

## Findings

1. **non-blocking** — `tools/test_sow.gd:360,595,719`: the test reaches
   `detour_side` by name, with `sow.set(&"detour_side", 0.0)` and
   `sow.get(&"detour_side") != 0.0`, where `sow` is typed `Sow` and could use
   the property directly.
   - If the property is ever renamed, `set` silently does nothing, and `get`
     returns `null`.
   - A scratch script confirmed that `null != 0.0` is `true` in this Godot. So
     the carried-detour check's precondition, `detouring`, would pass
     vacuously, and the resets in `_teleport_sow` and `_calm_walks` would stop
     resetting.
   - Direct access (`sow.detour_side`) makes a rename a parse error instead.
   - In the same spirit, `_check_coat` takes "his" colours from her coat's
     `coat` parameter (`:235`), not from the boar's material. They are the
     same texture today, but the check would compare her against herself if
     that parameter changed.
2. **non-blocking** — `CLAUDE.md` is behind the test. The one source of truth
   for the gates is the table.
   - The `sow` row (`CLAUDE.md:95`) does not mention the drift bound added in
     `0515626`: never more than 7 m farther out than where she was left.
     `0515626` changed only the test.
   - The made-to-fail sentence (`CLAUDE.md:133-152`) still says "27 breaks".
     It does not list the round-01 breaks that went red: no detour, the detour
     not restarted after a carry, and the three coat breaks.
   - It does not record the two that stay green, the unbounded detour and the
     forgotten side, as it records the two that first passed in round 01.
   - I suggest adding the drift bound to the row, and to the made-to-fail
     sentence the new breaks and the two green ones, with the reason each
     stays green: the cap binds nowhere in this wood, and the side rule shows
     only over many seeds (above).

**On the owner's questions.**
- Keep the side rule: behind Beech Hollow it halves the worst homecoming.
- The 6 m cap is inert but harmless: keep it as a recorded, unguarded safety
  bound, or drop it. Either is the builder's call.
- The drift check holds a real behaviour, but not the cap.

**Owner decision, suggested, not required for this change.** Record in the
`CLAUDE.md` project slot that Godot runs one process at a time, on fresh
named copies checked for `project.godot` and `scenes/main.tscn`, because
parallel runs raised alert boxes on the owner's screen (2026-09-24).
Recommended default: adopt it.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

F-3's first slice, "The sow at the Wallow", landed on `main` as `585ddd1`
(merge of pull request #7 at `db48176`), merged by the owner's instruction
("merge it when the review is clean"), 2026-09-24. Tagged `f3-the-sow`, at
the commit that adds this note, so the landed state can be returned to.

| done-when item | evidence |
|---|---|
| `bash tools/gates.sh` green, locally and in CI | on `main` after the merge: `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox, camera and sow tests without errors (2 warning line(s))`, the two lines being Jolt's intermittent job-system warning; `smoke` passed on `db48176`: actions run 36047557127 |
| a new headless test, made to fail first, added to the gate and the gates table | `tools/test_sow.gd`, 69 checks, run by `tools/gates.sh`; the `sow` row in `CLAUDE.md`; 36 of 38 breaks red, run one at a time on fresh copies, the two green ones recorded in the pull request description |
| she spawns at the Wallow, inside the wood | `the sow starts at the Wallow, inside the wood (2.8 m from its middle, 28.6 m from the wood's centre)` |
| while calm she plays only `Idle` or `Walk`, moves after a while, and stays within her home range | `saw [Idle, Walk]`; `farthest 10.0 m from where she started in 60 s`; `stays within 15 m of the Wallow (farthest 10.3 m)`; away from home she walks back from eight spots 29–69 m out, slowest 97 s |
| a boar walking slowly up to her gets closer than the fox allows before she moves off, but never within a distance floor | she walks off at 5.0 m, against the fox's 8.0 m; walking chases closest 5.0 / 5.0 / 4.1 m, and 3.2 / 3.2 m when he corners her against the bank, where she runs; the floor is 2.5 m |
| a boar running at her, or attacking near her, makes her run, and she never lets it within the floor | running: she runs at 9.0–9.1 m, closest 9.0 / 9.1 / 7.3 m; walking and attacking: she runs at 7.0 m, closest 6.9 m; standing and attacking at 8 m and 6 m: she runs at once; at 10 m and 11 m she stays calm |
| she settles again once the boar stops following | calm 1.0–2.1 s after the boar stopped, in every chase |
| she never leaves the wood or walks through the bank, and never counts as finding a place | `farthest 45.5 m from the centre, heights -0.15 to 0.05 m`; `the sow in every place finds none (counter 'Places found 0 / 5', 0 found)` |
| the fox test and the discovery test still pass | both in the gate on `main`; the fox test's output unchanged from before the refactor |
| the frames gate shows her beside the boar, side-on at the same depth, and at the Wallow | frames taken by the builder and examined in review round 01, where she reads "clearly smaller and a pale grey-beige against his rust brown" |
| the owner plays it, tells her from the boar at a glance, and can walk up to her closer than to the fox | **not met: the owner has not played it** and asked for the merge once the review was clean, 2026-09-24. Recorded as an owner **waiver** of this item (`PRINCIPLES.md`); it is not a pass. The tag `f3-the-sow` marks this state. |

Left open, for later changes, from round 02:
- the test reaches `detour_side` by name;
- the coat check takes "his" colours from her shader's own texture setting;
- the `CLAUDE.md` `sow` row is behind the test: the 7 m drift bound, and the break count and list;
- the reviewer's suggestion to record the one-Godot-at-a-time rule in `CLAUDE.md`, for the owner to decide.

F-3's second slice, the courtship, is shaped next.

— Claude Opus 5.5 (claude-opus-5-5), implementer

### Owner's play, after the merge

2026-09-24, the owner played `main` at `ba28410`. They found her at the
Wallow once told where to look ("found her"), then asked "how do I catch
her ?". She kept her distance as this slice intends; catching her is the
courtship, F-3's second slice. Whether the owner could tell her from the boar
at a glance, and walk closer to her than to the fox, was not reported.
