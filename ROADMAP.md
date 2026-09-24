# Roadmap — requests and iterations

> How the project grows. The owner writes requests; the agent shapes them; an
> accepted request is one iteration, one session and one review
> ([`PLAN.md`](PLAN.md), when the overlay is used).

## The queue

| id | request | status | iteration | notes |
|---|---|---|---|---|
| F-1 | "We want to create an exploration game for a boar" | landed | 1 | owner, 2026-09-23; shaped as its first slice, "The first wander" |
| F-2 | "I would like to add more animals in the world" | landed | 2 | owner, 2026-09-24; shaped as its first slice, "Neighbours" |
| F-4 | "Also I am not sure about the camera, you cannot move it fully freely, I cannot turn the camera so that I see the boar walking towards me" | in review | 4 | owner, 2026-09-24; shaped as one slice, "Look around"; built first (owner decision 3, 2026-09-24) |

## Accepted requests

### F-1 — The first wander

- **Original request:** "We want to create an exploration game for a boar"
- **Player value:** today the boar has nowhere to go: one clearing, a fence you
  cannot see, nothing to find. An exploration game starts when walking is
  rewarded. After this slice there is a wood bigger than the screen, with
  named places worth reaching, and the game notices when you reach them.
- **Scope:** this request is larger than one iteration, so this block shapes
  its **first slice**; the rest is listed under out of scope for the owner to
  request.
  - **A wood about four times the clearing's area** (roughly 110 m across), still
    built from primitives in `scripts/main_world.gd`, with a visible edge: the
    boar is stopped by dense trees and a rising bank, not by an invisible
    radius.
  - **Five named places** (artistic license, recorded below), each an
    `Area3D` placed as a node in `scenes/main.tscn` so the owner can move it
    in the editor, and each with something you can see from a distance.
  - **Discovery:** entering a place for the first time shows its name as a
    title card that fades after about three seconds, and counts it once.
  - **A small HUD counter**, "Places found 2 / 5", and a closing card when all
    five are found.
  - **A headless test** that walks through the discoveries (below), run by a
    plain `SceneTree` script — no addon.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new gate, `godot --headless --path . --script res://tools/test_discovery.gd`,
    is green and has been made to fail first: it puts the boar in each place
    and asserts the card shows that place's name, the counter goes up by one
    exactly once (re-entering does not count), the closing card appears after
    the fifth, and the boar cannot get past the wood's edge; it is added to
    `tools/gates.sh` and to the gates table in `CLAUDE.md`;
  - the frames gate shows each place and the title card, attached to the
    review;
  - the owner plays it and can find all five places without being told where.
- **Out of scope:** scent or foraging (sniffing out truffles and acorns), a
  map or journal screen, day and night, weather, sound, other animals, hunger
  or stamina, saving progress, terrain from a heightmap, real art assets (a
  separate request, with licences checked), and the animation debug keys and
  HUD hint, which stay as they are.
- **Depends on:** none.
- **Owner decisions** (2026-09-23; the owner took the recommended default on
  all three):
  1. **Owner decision:** the wood is about 110 m across, with five places.
     Reason: big enough to need the camera and to lose sight of the clearing,
     small enough to cross in about 25 s at a run or 50 s at a walk (the
     shaping first said "about a minute at a run"; the boar runs at 4.4 m/s).
  2. **Owner decision:** places are shown only by what you can see (a tall
     oak, a glint of water): no markers, no compass. Reason: finding them is
     the game.
  3. **Owner decision:** primitives only in this slice. Reason: the layout and
     the feel are what this slice tests; a later request can swap in CC0
     models once the places are right.
- **Invented under artistic license** (reversible): the slice's name, "The
  first wander"; the five places — **The Old Oak** (a huge oak on a rise),
  **The Wallow** (a mud pool by the stream), **Beech Hollow** (a dip ringed
  with pale trunks), **The Stone Circle** (mossy standing stones), and **The
  Fern Bank** (a slope of tall ferns at the wood's edge); the closing card,
  "The wood knows you now."

### F-2 — Neighbours

- **Original request:** "I would like to add more animals in the world"
- **Player value:** the wood is empty apart from the boar. A fox that goes
  about its business and keeps its distance makes the wood feel lived in, and
  gives the player something to watch and to approach carefully.
- **Scope:** this request can keep growing (more species, predators, herds),
  so this block shapes its **first slice**; the rest is under out of scope for
  the owner to request.
  - **One fox** from the Quaternius Ultimate Animated Animal Pack (CC0),
    scaled to real proportions against the boar: about 1 m long with its tail
    (the pack's fox is 5.9 m long as imported).
  - **Doing its thing:** it idles, sniffs (`Idle_2_HeadLow`), eats (`Eating`),
    and walks (`Walk`) to a new spot on open ground now and then, staying inside
    the wood and out of the five places.
  - **Keeping its distance:** when the boar comes closer than the fox's comfort
    distance, the fox moves away from it (`Walk`, or `Gallop` if the boar is
    close or quick), then goes back to its business once it is far enough
    away. It never lets the boar reach it.
  - The fox is on its own physics layer: it collides with the trees and the
    bank, and the places never see it.
  - The asset's provenance row goes in `README.md`.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new headless test, made to fail first and added to the gate and the
    gates table, checks that:
    - the fox spawns inside the wood and outside every place;
    - while calm it plays `Idle`, `Idle_2_HeadLow`, `Eating` or `Walk`, and has
      moved after a while;
    - it never leaves the wood or walks through the bank;
    - when the boar walks straight at it, the distance between them never
      drops below a floor, and the fox goes back to calm once the boar stops
      following;
    - it never counts as finding a place;
  - the frames gate shows the fox in the wood next to the boar, for scale;
  - the owner plays it and sees the fox go about its business and keep its
    distance.
- **Out of scope:** the deer, the stag and the other Quaternius animals;
  wolves and any predator or threat to the boar, the boar
  attacking or being attacked, herds and group behaviour, sounds, a
  navigation mesh (the fox steers simply and picks a new spot when blocked),
  an animal journal or counter, and saving.
- **Depends on:** F-1 (the wood, the bank and the places).
- **Owner decisions** (2026-09-24):
  1. **Owner decision:** low-poly art. Reason: it fits the boar and the wood,
     and most free animated animals are low-poly.
  2. **Owner decision:** free assets only.
  3. **Owner decision:** the repository stays private.
  4. **Owner decision:** one animal, a fox (recommended default was deer, stag
     and fox). The owner's words: "a fox, it does its thing but avoids being
     close to the boar".
  5. **Owner decision:** it keeps its distance from the boar (recommended
     default: shy, running when the boar comes close). Reason: it gives the
     player a reason to move slowly and watch, which suits exploring.
- **Invented under artistic license** (reversible): the slice's name,
  "Neighbours"; the fox's comfort distance and the distance floor, to be tuned
  by playing. As built: the fox moves off when the boar is within 8 m,
  gallops when it is within 5.5 m or the boar is faster than 3 m/s (running),
  and goes back to its business beyond 13 m; it walks at 0.8 m/s and gallops
  at 5.6 m/s, faster than the boar's 4.4 m/s run. The clips play up to 2.5×
  faster to match, which is enough for the walk; at a gallop the feet travel
  about 3.0 m/s against 5.6 m/s, so nearly half the motion is slide — for the
  owner to judge in play (the levers are a higher cap, or a gallop nearer
  4.5 m/s). The distance floor is 3 m, centre to centre. All are exports on
  `scripts/fox.gd` except the floor, which is in `tools/test_fox.gd`.
- **Done-when, extended in building** (the reason recorded, nothing
  weakened): the boar both walks and runs at the fox, in five chases on
  different sides of the wood, each driving the fox towards the bank; the
  chasing boar sidesteps when a tree holds it up, because a chase stalled on
  a tree passed without testing anything; each chase also checks that the fox
  moved off by its comfort distance and bolted by its bolt distance; the
  fox's calm walks are sampled beside every place and near the bank; and the
  fox must not fall through the ground. Round 01 of the review found the
  first version could not tell a fox that reacts late from one that does not.

### F-4 — Look around

- **Original request:** "Also I am not sure about the camera, you cannot move
  it fully freely, I cannot turn the camera so that I see the boar walking
  towards me"
- **The owner's later words** (2026-09-24, quoted verbatim), answering the
  options: "and free walk", then "or 1+2+3 as you recommend". Read as: the
  free look of option 1, with options 2 and 3.
- **What was found:** the camera already turns a full 360° around the boar.
  But the boar walks relative to the camera: forward always walks away from
  it, and back walks towards it (checked in the engine, 2026-09-24). So
  swinging the camera round to the boar's face and holding forward turns
  the boar away. The real limits are the tilt, locked between about 8° and
  47° above the boar, and the distance, fixed at 5.8 m.
- **Player value:** the player can watch the boar from any side, including
  walking towards the camera, look along the ground or down from above, and
  frame it close or wide. That matters more as the wood fills with animals
  to watch.
- **Scope:** one slice.
  - **Free look** (option 1): holding the right mouse button, or holding the
    right stick pressed in, swings the camera without changing where the
    boar is walking. While it is held, movement keeps the camera direction
    from the moment it was pressed. On release, movement follows the camera
    again.
  - **A wider tilt** (option 2): from about 3° to about 70° above the boar.
  - **Zoom** (option 3): the mouse wheel and the D-pad up and down move the
    camera from about 3 m to 12 m, smoothly.
  - The hint panel and the `README.md` controls table show the new controls.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new headless test, made to fail first and added to the gate and the
    gates table, checks that:
    - with free look held and forward held, turning the camera to face the
      boar keeps it walking the same way, so it walks towards the camera and
      faces it;
    - after release, forward walks away from the camera again;
    - the tilt stops at its new bounds and goes no further;
    - the zoom changes the distance and stays between its bounds;
  - the discovery test and the fox test still pass;
  - the frames gate shows the boar walking towards the camera, a low view
    along the ground, and the widest zoom;
  - the owner plays it and can watch the boar walk towards the camera.
- **Out of scope:** camera collision with trees (option 4; the owner can
  request it), the camera recentring behind the boar by itself, sensitivity
  and invert-axis settings, locking the camera onto an animal, and a photo
  mode. Without collision, at the bank the widest zoom and the low view can
  put the camera behind the crest, hiding the boar (seen in review round 01).
- **Depends on:** F-1 (the orbit camera).
- **Owner decisions** (2026-09-24):
  1. **Owner decision:** free look, a wider tilt and zoom, options 1, 2 and
     3. Recommended default: that. Reason: free look answers the request,
     watching the boar walk towards you while walking forward; the tilt and
     the zoom remove the other two limits. The alternatives were changing
     movement to follow the boar instead of the camera, which makes steering
     harder, and any subset of the options.
  2. **Owner decision:** no camera collision in this slice. Recommended
     default: leave it for later. Reason: it matters most once the player
     follows animals through the trees, and it is independent of the other
     three options.
  3. **Owner decision:** F-4 is built before the owner's next animal
     request, which is shaped separately and joins this table when it
     lands ("build F-4 first").
     Recommended default: that. Reason: it is small, and free look makes
     watching the animals much easier.
- **Invented under artistic license** (reversible): the slice's name, "Look
  around"; the bindings (right mouse button, right stick pressed, mouse
  wheel, D-pad up and down); the tilt range, about 3° to 70°; the zoom
  range, about 3 m to 12 m. Chosen while building: one wheel notch moves
  the camera 12% nearer or farther, and the held D-pad goes from 3 m to
  12 m in about 1.5 s; the camera glides to a new distance as it already
  glided round the boar; a right click also recaptures the cursor, as a
  left click does.

## Statuses

`requested` → `accepted` → `in design` → `in review` → `landed`; plus `parked`
and `refused`. The agent sets the middle states. **Only the owner parks or
refuses**, and the reason is recorded.

## How to request

Add one row to the table, in your own words — or say it in a session ("add to
the roadmap: …") and the agent appends the row and stops. **A request is not a
request to implement**: the shaping still happens — and the design stage, where
the project has one — and the original wording is quoted verbatim in the block
and never silently reworded.

## The block, written when a request is accepted

```
### F-N — <title>
- **Original request:** "<verbatim>"
- **Player value:** why this matters
- **Scope:** what will exist after it lands
- **Done when:** the runnable checks
- **Out of scope:** the temptations deferred, so they are recorded not lost
- **Depends on:** other requests, or none
- **Open questions:** owner decisions marked as such
```

## The agent's job

- **Shape** a request when it is picked up: player value, scope, done-when,
  out-of-scope, dependencies, open questions, recorded as the block above.
  Where the project has a design stage ([`AGENTS.md`](AGENTS.md)), the block
  is where its design record starts.
- **Size it to one iteration.** Split before starting if it does not fit; never
  let a task grow while in flight.
- Take the **first unblocked** request when told "do the next roadmap item",
  and stop after it.
- Never implement an unshaped request; never mark an owner status; never edit
  the original wording.

## Artistic license

The game is the deliverable — owner decision, 2026-09-23 (recommended default:
the game is the deliverable, with the license kept; reason: Boar Life is a game
the owner wants to play, not a harness testbed). Inside a request the agent
still has **artistic license**:

- invent the names, the prose, the puzzles, the small mechanics;
- implement the thing that reads best, not the thing that follows the request
  word for word;
- record what was invented, so the choice is visible and reversible;
- do not ask the owner about wording, names, or flavour.

What the license does not cover: **the intent of the request**, **scope**, **the
done-when and the gates** (extendable with the reason recorded, never
weakened), and **owner decisions**.

A place to explore nobody asked for, landed through a review that caught the
right things, is a better result than a literal request landed through a rubber
stamp. The request is a direction; the done-when is the contract; the owner
playing it decides whether it stays.

## How it plugs into the rest

- **Iterations after the scaffold are the landed requests**, in order.
- **When GitHub exists**, each row becomes an issue, with the block as its body
  and the status as a label; the posting rule is in `PRINCIPLES.md`.
- **A comparison run copies a frozen subset** as its task list: same text, same
  base commit, same gates for every arm.
- The design and review records refer to the request id.
