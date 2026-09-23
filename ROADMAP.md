# Roadmap — requests and iterations

> How the project grows. The owner writes requests; the agent shapes them; an
> accepted request is one iteration, one session and one review
> ([`PLAN.md`](PLAN.md), when the overlay is used).

## The queue

| id | request | status | iteration | notes |
|---|---|---|---|---|
| F-1 | "We want to create an exploration game for a boar" | landed | 1 | owner, 2026-09-23; shaped as its first slice, "The first wander" |
| F-2 | "I would like to add more animals in the world" | accepted | 2 | owner, 2026-09-24; shaped as its first slice, "Neighbours" |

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
- **Player value:** the wood is empty apart from the boar. Animals that graze,
  wander and bolt when the boar comes close make it feel alive, and give the
  player something to watch and to approach carefully.
- **Scope:** this request can keep growing (more species, predators, herds),
  so this block shapes its **first slice**; the rest is under out of scope for
  the owner to request.
  - **Five animals of three species** from the Quaternius Ultimate Animated
    Animal Pack (CC0): two deer, one stag, two foxes. Each is scaled to real
    proportions against the boar: a deer about 1.8 m to the top of its head, a
    stag about 2.2 m to the tips of its antlers, a fox about 1 m long with its
    tail.
  - **Calm behaviour:** each animal idles, grazes (`Eating`), and walks
    (`Walk`) to a new spot on open ground now and then, staying inside the
    wood and out of the five places.
  - **Shy behaviour:** when the boar comes within a species' flee distance, the
    animal gallops (`Gallop`) away from it, then calms down again once the boar
    is far enough away.
  - The animals are on their own physics layer: they collide with the trees
    and the bank, and the places never see them.
  - The asset's provenance row goes in `README.md`.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new headless test, made to fail first and added to the gate and the
    gates table, checks that:
    - five animals of the three species spawn inside the wood and outside
      every place;
    - each plays `Idle`, `Eating` or `Walk` while calm, and has moved after a
      while;
    - none leaves the wood or walks through the bank;
    - one approached by the boar gallops away (its distance from the boar
      grows) and calms down again once the boar leaves;
    - no animal ever counts as finding a place;
  - the frames gate shows each species in the wood next to the boar, for scale;
  - the owner plays it and sees the animals graze, wander and run away.
- **Out of scope:** wolves and any predator or threat to the boar, the boar
  attacking or being attacked, herds and group behaviour, sounds, a
  navigation mesh (the animals steer simply and pick a new spot when blocked),
  the other Quaternius animals, an animal journal or counter, and saving.
- **Depends on:** F-1 (the wood, the bank and the places).
- **Owner decisions** (2026-09-24):
  1. **Owner decision:** low-poly art. Reason: it fits the boar and the wood,
     and most free animated animals are low-poly.
  2. **Owner decision:** free assets only.
  3. **Owner decision:** the repository stays private.
- **Open questions:**
  1. **Owner decision:** which animals. Recommended default: deer, stag and
     fox; reason: they belong in a wood and are calm, so the slice stays about
     wildlife, not danger. The wolf is the natural next request, as a threat.
  2. **Owner decision:** how they react to the boar. Recommended default: shy;
     they run when it comes close. Reason: it gives the player a reason to
     move slowly and watch, which suits exploring. The alternative is
     indifferent.
- **Invented under artistic license** (reversible): the slice's name,
  "Neighbours"; the numbers (two deer, one stag, two foxes); each species'
  flee distance, to be tuned by playing.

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
