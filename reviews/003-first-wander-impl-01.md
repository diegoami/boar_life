# Review 003 — F-1, The first wander, implementation, round 01

- **Revision:** `6d4aaf51061a517341794dc2fac379e69157e799` (pull request #3,
  `iteration-1-first-wander` → `main`).
- **File list (10):** `CLAUDE.md`, `ROADMAP.md`, `scenes/main.tscn`,
  `scripts/boar_controller.gd`, `scripts/main_world.gd`, `scripts/place.gd`,
  `scripts/place.gd.uid`, `tools/gates.sh`, `tools/test_discovery.gd`,
  `tools/test_discovery.gd.uid`.
- **How obtained:**
  - `gh pr view 3 --json headRefOid,files,body` gave head `6d4aaf5…` and the
    ten files above.
  - `git rev-parse HEAD` gave `6d4aaf5…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same ten
    files.

  Target proven. The working tree was clean and was not switched.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session that had not seen the implementation.
- **Mode:** Claude.
- **Contract:** the F-1 block in `ROADMAP.md`: its done-when, scope and
  out-of-scope, and the owner's three decisions. The artistic-license choices
  (names, the closing line) are not judged.

## What was checked

### Done-when 1: `bash tools/gates.sh` is green, locally and in CI

- Locally it printed `gates: PASS — import clean, scripts parse, 300 frames and
  the discovery test without errors (0 warning line(s))`.
- `gh pr checks 3` shows `smoke pass` and `GitGuardian pass`.
  `gh run view 35919487890` gives `headSha 6d4aaf5…`, `conclusion success`.

### Done-when 2: the discovery gate is green, was made to fail first, and is wired in

- `godot --headless --path . --fixed-fps 60 --script res://tools/test_discovery.gd`
  printed 17 `ok` lines and `test_discovery: PASS`, with exit 0. The PR's
  numbers hold: 17 checks, and the boar stops at `radius 49.8 m, height -0.18 m`.
- The done-when's literal command, without `--fixed-fps`, also passes all 17.
- I reproduced three breaks, each in a scratch copy outside the repository
  (`review3_*`), with `PROJECT=<copy> bash tools/gates.sh`. Each first failing
  check matches the PR's table:

  | break | first failing check | exit |
  |---|---|---|
  | `place.gd` `if found:` → `if false:` | `walking into The Old Oak again does not count (reads 'Places found 2 / 5')` | 1 |
  | `bank.create_trimesh_collision()` removed | `the bank stops the boar (radius 64.0 m, height -0.18 m)` | 1 |
  | `_queue_card(place.place_name)` → `_queue_card(place.name)` | `the card shows 'The Old Oak'` | 1 |

- The test is in `tools/gates.sh:85`, and the gate goes red without the PASS
  line (`tools/gates.sh:94-98`). It is also in the `CLAUDE.md` gates table.

### Done-when 3: the frames gate

I ran `godot --path . --fixed-fps 60 --script res://tools/test_discovery.gd -- --shots=<scratch>/review3_shots`
and looked at all 12 PNGs.

- **From the clearing:**
  - The Old Oak's crown stands clear above the conifers.
  - Beech Hollow reads clearly as pale trunks with yellow-green round crowns.
  - The trail leads the eye to a band of ferns at its end.
  - The Wallow's grey snag rises above the canopy. It is thin, but it is
    distinct.
  - The Stone Circle is only a few pale slabs seen between trunks at eye
    height (finding 2).
- **Up close:** each place reads as itself, with the right card and the
  counter in step: oak trunk, mud, pond and reeds, the beech ring, the nine
  stones, and the ferns. The ferns no longer hide the boar.
- **The card** is legible. The gate's own shots catch it mid-fade (finding 1).
  At full opacity it is crisp cream on a dark outline.
- **The closing card** "The wood knows you now." shows after the fifth place.
- **The edge** reads as a brown earth wall with trunks along its top. It is
  plain, but it is visibly the wood's end.

Nothing looks broken. The camera clipping into the bank is already noted in
the PR body.

### Done-when 4: the owner plays it

This is the owner's check, and it is still open.

### Defects a passing test would not catch

I hunted with a probe script, `tools/hunt.gd`, in a scratch copy only.

- **The edge holds all round.** I started the boar at 47.5 m on 24 bearings,
  15° apart, and pressed forward for 7 s. I ran four cases: walking and
  running, each straight outward and skewed 50° to slide along the bank. The
  largest radius reached was 49.84 m and the largest height −0.18 m. The boar
  leaves the wood nowhere.
- **Every place is reachable, and the trail is clear.**
  - I ran a flood fill from the clearing on a 0.5 m grid, with a 0.5 m sphere
    at boar height against layer 1.
  - It reached every cell of the trail from z = 11 to z = −41.
  - It also reached the centre and most of the area of each place:
    - The Old Oak: 289 of 317 cells;
    - The Wallow: 311 of 317;
    - Beech Hollow: 309 of 317;
    - The Stone Circle: 253 of 317;
    - The Fern Bank: 317 of 317.

    The cells it could not reach are the landmarks' own trunks and stones. No
    place is walled in.
- **No trees stand in places.** No scattered conifer stands within 8 m of any
  place centre.
- **No place triggers without the boar.** The counter reads
  `Places found 0 / 5` after 20 frames. The areas' mask is layer 2 only
  (`scenes/main.tscn`), and only the boar is on layer 2.
- **No card is lost in quick succession.** I entered three places one physics
  frame apart. All three cards showed, in order (`The Old Oak`, `The Wallow`,
  `Beech Hollow`), and the counter read 3 / 5.
- **Performance is fine.** A rendered run of the main scene gave 60 fps
  (vsync-capped), 1002 draw calls, 1408 objects and 2203 nodes. The GPU was an
  RTX 4090 Laptop.

### Scope and records

- **Nothing from the out-of-scope list crept in.** There is no sound, map,
  save, marker or new asset. The animation keys and the hint panel are
  untouched. The only change to `boar_controller.gd` removes the 23 m clamp.
- **The PR body's numbers check out:**
  - the positions of the five places;
  - the oak's crown top at about 17.3 m;
  - the conifers at 3.8–7.5 m;
  - the card at 0.4 + 2.2 + 0.6 = 3.2 s;
  - the 140 m ground;
  - the bank sunk 2 m, with a 3 m crest;
  - the 17 checks and the 49.8 m.
- **The `ROADMAP.md` block and status** (`in review`) match the change.
- **The `CLAUDE.md` gates-table rows** are accurate. So is the made-to-fail
  sentence: five breaks, plus the PASS-line gate.
- **Style:** tabs are used throughout, and names follow the surrounding
  snake_case. There are no unused constants or functions.

## Findings

1. **non-blocking** — `tools/test_discovery.gd:108` (`card.modulate.a > 0.5`),
   used for the shot at `:50`: the frames gate captures each card part-way
   through its fade-in.
   - At the centre of the text, the gate's shot has pixel `(168, 158, 121)`.
     The same frame at full opacity has `(247, 229, 184)`.
   - So the evidence makes the card look weaker than a player sees it.
   - Taking the shot once the card is fully in (for example, wait for
     `modulate.a >= 1.0`, or 0.4 s more) would make the frames honest about
     legibility.
2. **non-blocking** — `scripts/main_world.gd:399-404`: the standing stones are
   2.4–2.9 m tall, below the conifers' lowest crowns at a distance.
   - From the clearing, the Stone Circle shows only as a few pale slabs between
     trunks. It is as faint as the Wallow, or fainter.
   - The PR body's frames section names the Wallow as the faint one and says
     nothing about the Stone Circle.
   - Owner decision 2 ("only by what you can see") stands. This is for the
     owner to judge in the play-test, and the PR body should name it alongside
     the Wallow.
3. **non-blocking** — `CLAUDE.md:40-44`: the project slot still reads
   "Today it is a prototype: one forest clearing built from primitives … the
   exploration itself is roadmap request F-1."
   - After this change it describes the wrong game.
   - The change edits `CLAUDE.md` but leaves this line stale. `README.md:3`,
     which is outside this change, says the same.
4. **non-blocking** — `tools/test_discovery.gd:69-85` and `:51`: the test has
   two blind spots.
   - It checks the edge on one bearing only (north from the Fern Bank). It
     checks re-entry for the first place only.
   - My probe shows the bank holds on all 24 bearings, walking and running, so
     the code is right.
   - But a later change that breaks the bank elsewhere (a gap, an arc, a
     taller landmark by the edge) would pass. Four bearings would close most
     of that gap cheaply.
5. **non-blocking** — `scripts/main_world.gd:204-235`: each conifer builds its
   own trunk and three crown `CylinderMesh` resources, about 1,300 unique
   meshes for 320 trees.
   - The measured cost is 1,002 draw calls and 60 fps (capped) on a strong
     GPU. That is no problem for this slice.
   - Shared meshes or a `MultiMesh` per crown tier would be the fix if a
     weaker machine struggles. It is a candidate for the art request, not for
     now.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
