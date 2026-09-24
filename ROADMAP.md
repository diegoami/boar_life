# Roadmap — requests and iterations

> How the project grows. The owner writes requests; the agent shapes them; an
> accepted request is one iteration, one session and one review
> ([`PLAN.md`](PLAN.md), when the overlay is used).

## The queue

| id | request | status | iteration | notes |
|---|---|---|---|---|
| F-1 | "We want to create an exploration game for a boar" | landed | 1 | owner, 2026-09-23; shaped as its first slice, "The first wander" |
| F-2 | "I would like to add more animals in the world" | landed | 2 | owner, 2026-09-24; shaped as its first slice, "Neighbours" |
| F-3 | "Think about adding a female boar, either finding another model or modifying our existing one, and they need to be a couple at some point" | accepted | 3 | owner, 2026-09-24; three slices: "The sow at the Wallow" (shaped), then the courtship minigame, then the piglets |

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

### F-3 — The sow at the Wallow

- **Original request:** "Think about adding a female boar, either finding
  another model or modifying our existing one, and they need to be a couple
  at some point"
- **The owner's later words** (2026-09-24, quoted verbatim): "We must create a
  minigame where the boar tries to couple with the sow, btw how does it work ?
  Does he have to dance or fight ? And the prize would be the little boars."
  Then, choosing: "Courtship and piglets at first".
- **Player value:** the boar is alone in the wood, and the fox only ever
  keeps away. A sow gives the boar someone of its own kind, and a reason to
  come back to one part of the wood. Winning her over by approaching gently
  turns what the fox teaches, moving slowly and watching, into the game's
  first bond, played as a courtship minigame; the piglets that follow are
  the prize. After this slice she lives at the Wallow and can be approached;
  the second slice makes them a couple, and the third brings the piglets.
- **Scope:** this request is three iterations (owner decision 4), so this
  block shapes its **first slice**. The second, the courtship, and the third,
  the piglets, are under out of scope, and each is shaped when the one
  before it lands.
  - **A sow made from the existing boar model** (owner decision 1): a second
    instance of `assets/wild_boar/wild_boar.glb` in `scenes/main.tscn`, about
    0.85 of the boar's size and a little narrower, with a lighter, greyer
    coat from a material override set in the scene. No new asset and no
    change to the GLB. She has the boar's twelve clips; she uses `Idle`,
    `Walk` and `Run`.
  - **Her home at the Wallow:** while calm she idles and walks to new spots
    within about 15 m of the Wallow, inside the wood. The Wallow's place may
    hold her; places never see her.
  - **Gently wary:** a walking boar may come closer to her than to the fox.
    She moves off (`Walk`) when it comes within her comfort distance, and
    runs (`Run`) when the boar runs at her or attacks near her. She settles
    again once it keeps its distance, and never lets it reach her. She may
    share steering and calm-activity code with `scripts/fox.gd`.
  - She is on her own physics layer: she collides with the trees and the bank,
    and the places never see her.
  - The fox and the sow ignore each other in this slice.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new headless test, made to fail first and added to the gate and the
    gates table, checks that:
    - she spawns at the Wallow, inside the wood;
    - while calm she plays only `Idle` or `Walk`, moves after a while, and
      stays within her home range;
    - a boar walking slowly up to her gets closer than the fox allows before
      she moves off, but never within a distance floor;
    - a boar running at her, or attacking near her, makes her run, and she
      never lets it within the floor;
    - she settles again once the boar stops following;
    - she never leaves the wood or walks through the bank, and never counts as
      finding a place;
  - the fox test and the discovery test still pass;
  - the frames gate shows her beside the boar, side-on at the same depth, for
    size and colour, and at the Wallow;
  - the owner plays it, tells her from the boar at a glance, and can walk up
    to her closer than to the fox.
- **Out of scope:**
  - **The courtship minigame and the couple, F-3's second slice** (owner
    decisions 2 and 3), after the real wild boar courtship: the boar follows
    her at her pace, and crowding her sends her off while falling behind
    loses her interest; when she pauses he grunts in rhythm with her, cued on
    screen, then nudges her flank; last, he rests his head on her back, and
    if he has been patient she stands still for him and they are a couple,
    with a card; if he rushes, she trots off and the courtship starts again.
    After it she follows the boar and wanders with it instead of keeping
    away.
  - **The piglets, F-3's third slice** (owner decision 6): after the pairing
    the sow builds a nest at the Wallow; after a short wait, the real 115
    days shortened, four to six striped piglets follow her, and follow the
    boar when she is with him.
  - Smaller tusks: they are part of the one mesh, so shrinking them means a
    derived GLB edited in Blender from the same package; the owner can ask
    for it after seeing the frames.
  - **A rival male and a shoving fight for the sow** (owner decision 5): not
    in F-3; the owner can request it later. Also other boars, the rut and
    seasons.
  - Sounds, saving (without it, a later couple is formed again each run), and
    the fox and the sow reacting to each other.
- **Depends on:** F-1 (the wood, the bank, the Wallow); F-2 (the fox's
  wariness and steering, which she builds on).
- **Owner decisions** (2026-09-24; the owner took the recommended default on
  1–3; decisions 2, 4, 5 and 6 were refined or added by the owner's later
  words above):
  1. **Owner decision:** make the sow from the existing boar model, rescaled
     and recoloured in the scene. Recommended default: that. Reason: she
     matches the boar's style, rig and twelve animations exactly, with no new
     licence. The alternatives were a dedicated sow model (paid, under the
     same EULA, from a different publisher whose style and rig will not
     match) or a free model (few are animated, fewer are sows, none match).
  2. **Owner decision:** they become a couple by the boar's gentle approach,
     earned over time. Recommended default: that. Reason: it extends what the
     fox teaches, approaching carefully, and makes it the reward. The
     alternatives were a scripted moment (for example, after all five places
     are found) or both. **Refined by the owner:** the approach is played as
     a courtship minigame, after the real ritual: follow, grunt in rhythm,
     nudge, and she stands. Recommended default: the ritual alone, with no
     fight; the owner chose "Courtship … at first". Reason: a wild boar
     courts the sow and fights only rival males; courting her fits the calm
     game and the gentle approach.
  3. **Owner decision:** as a couple, she follows the boar and wanders with
     it. Recommended default: that. Reason: a companion changes how the
     whole wood feels without new systems. The alternative was a home place
     the boar returns to.
  4. **Owner decision:** three slices: the sow, then the courtship, then the
     piglets. Recommended default: that (first two slices, then three once
     the owner added the piglets). Reason: each fits one iteration, her look
     and wariness must be right before the courtship is built on them, and
     the couple must exist before the piglets.
  5. **Owner decision:** no rival male or fight in F-3 ("Courtship and
     piglets at first"). Recommended default: leave it out for now. Reason:
     it would be the game's first fighting, which F-1 and F-2 kept out; it
     can be requested later, and the boar's attack, hit and stun clips are
     ready for it.
  6. **Owner decision:** the piglets are the prize, in the third slice.
     Recommended default: that. Reason: they are what the real courtship
     leads to, and they make the couple visible in the wood.
- **Open questions:**
  1. **Owner decision, needed before the third slice is shaped:** the
     piglets' model. Recommended default: the existing boar model scaled
     down, with a striped texture variant painted from its texture. Reason:
     it keeps one style and rig, and no new licence. The alternative is the
     paid Unity "Boar family" pack, which has real piglets, but from a
     different publisher, in a different style, under the same EULA.
- **Invented under artistic license** (reversible): the slice's name, "The
  sow at the Wallow"; her home at the Wallow, since wild boar wallow; her
  size, about 0.85 of the boar's, and her coat colour; her home range, about
  15 m; her comfort distance and the distance floor, to be tuned by playing;
  the bond card the second slice may use, "She walks with you now."; the
  courtship's cues (her ear flicks marking the grunt rhythm, which is shown
  on screen while sounds are out of scope); the nest at the Wallow; four to
  six piglets; the shortened wait.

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
