# Roadmap — requests and iterations

> How the project grows. The owner writes requests; the agent shapes them; an
> accepted request is one iteration, one session and one review
> ([`PLAN.md`](PLAN.md), when the overlay is used).

## The queue

| id | request | status | iteration | notes |
|---|---|---|---|---|
| F-1 | "We want to create an exploration game for a boar" | landed | 1 | owner, 2026-09-23; shaped as its first slice, "The first wander" |
| F-2 | "I would like to add more animals in the world" | landed | 2 | owner, 2026-09-24; shaped as its first slice, "Neighbours" |
| F-3 | "Think about adding a female boar, either finding another model or modifying our existing one, and they need to be a couple at some point" | accepted | 3 | owner, 2026-09-24; three slices: "The sow at the Wallow" (landed 2026-09-24, tag `f3-the-sow`), then "The courtship" (landed 2026-09-25, tag `f3-courtship`), then "The piglets" (landed 2026-09-25, tag `f3-piglets`) |
| F-4 | "Also I am not sure about the camera, you cannot move it fully freely, I cannot turn the camera so that I see the boar walking towards me" | landed | 4 | owner, 2026-09-24; shaped as one slice, "Look around"; built first (owner decision 3, 2026-09-24) |
| F-5 | "Can we make a demo that runs also on the web and publish it on github pages" | accepted | 9 | owner, 2026-12-24; one slice, "The web demo" |
| F-6 | "next step is build a demo, so that the game plays itself automatically" | accepted | 10 | owner, 2026-12-25; one slice, "The self-playing demo" |

## Accepted requests

### F-6 — The self-playing demo

- **Original request:** "next step is build a demo, so that the game plays itself automatically"
- **Scope:** a demo mode that plays the whole game under the player's own rules: the five places, the courtship, the nest, the piglets, then over again. P or pad Start toggles it; `-- --demo` or `?demo` starts it; any other key or button ends it.
- **Done when:** `bash tools/gates.sh` is green with the new demo test; the web build shows it playing; the owner watches it.
- **Out of scope:** starting it when nobody touches the game, touch controls, a tour of the debug animations, recording a video.

### F-5 — The web demo

- **Original request:** "Can we make a demo that runs also on the web and publish it on github pages"
- **Scope:** a `Web` export preset, and a workflow that builds it on pull requests and publishes `main` to GitHub Pages; the game itself is unchanged.
- **Done when:** `bash tools/gates.sh` and the `web` workflow are green; the exported build loads and walks in a browser; the owner plays it at the Pages address.
- **Out of scope:** touch controls, a loading page of our own, installing as an app.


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
  7. **Owner decision** (2026-09-24, "I answered with the default"): the
     piglets are made from the existing boar model scaled down, with a
     striped texture variant painted from its texture. Recommended default:
     that. Reason: it keeps one style and rig, and no new licence. The
     alternative was the paid Unity "Boar family" pack, which has real
     piglets, but from a different publisher, in a different style, under
     the same EULA.
- **Invented under artistic license** (reversible): the slice's name, "The
  sow at the Wallow"; her home at the Wallow, since wild boar wallow; her
  size, about 0.85 of the boar's, and her coat colour; her home range, about
  15 m; her comfort distance and the distance floor, to be tuned by playing;
  the bond card the second slice may use, "She walks with you now."; the
  courtship's cues (her ear flicks marking the grunt rhythm, which is shown
  on screen while sounds are out of scope); the nest at the Wallow; four to
  six piglets; the shortened wait.
  As built in the first slice, all exports on `scripts/sow.gd` except the
  floor, which is in `tools/test_sow.gd`, and the look, which is in
  `scenes/main.tscn`:
  - **her look:** 0.85 of the boar's size and 0.92 of that in width (0.78);
    her coat is the boar's texture turned 85% of the way to grey, lightened
    1.4 times and cooled a little (0.92, 0.97, 1.06), by a shader material in
    the scene;
  - **her home:** she starts on the Wallow's mud; her calm walks, 3–10 m
    long at 1.2 m/s, stay within 15 m of its middle, and away from it they
    lead her back; where a place or a trunk stands across the way home, she
    goes round it in 3–8 m steps turned 0.7–2.4 rad to one side, keeping to
    that side until she is 3 m nearer home and never going more than 6 m
    farther (review 007, round 01);
  - **her wariness:** she walks off at 2.4 m/s, a little faster than the
    boar's 2.2 m/s walk, when it comes within 5 m (the fox moves off at
    8 m); she runs at 5.2 m/s, faster than its 4.4 m/s run, when it comes
    on at more than 3 m/s or attacks within 9 m, or when a walking boar
    corners her within 3.2 m; she settles once it has stayed beyond 8 m and
    stopped coming on (under 0.5 m/s) for 1 s, or is beyond 16 m; the floor
    is 2.5 m, centre to centre;
  - **her steps:** her clips play at her speed over the boar's own pairing
    (`Walk` at 2.2 m/s, `Run` at 4.4 m/s, at playback 1), scaled to her
    size and capped at 1.6: 0.64 for her calm walk, 1.28 walking off, 1.39
    running.
- **Done-when, extended in building** (the reason recorded, nothing
  weakened): the boar comes at her in ten chases from different sides of
  the Wallow and near the bank, walking, running, and walking while
  attacking, two of them walking her into the bank until she must run, each
  checking that the chase happened (the boar covers 70% of the way it could)
  and that she reacts at her own settings within 0.5 m either way, so a
  still boar, a stalled chase or a sow that reacts late or early fails, as
  F-2's review taught; the boar also attacks standing 6 and 8 m from her,
  where she must run, and 10 and 11 m, where she must not, so "near" is
  measured on both sides; every settle must come with the boar beyond her
  settle distance and no longer coming on; her calm walks are sampled at
  home, away from it, in every other place and beside a boar standing near;
  left at eight spots far from home, behind places and against trunks, she
  must walk home, and also when carried off in the middle of going round
  something; and her coat must come out clearly lighter and greyer
  than his over the colours the model shows.

### F-3, second slice — The courtship

- **Status:** landed — 2026-09-25, pull request #9, tag `f3-courtship`
  (2026-09-25).
- **The request and the owner's words:** F-3 above. For this slice
  (2026-09-24, quoted verbatim): "found her, but how do I catch her ?", then
  "Do that, and that start it. Also the instructions on bottom should be
  contestual to the mini game, telling me what to do and how, what to press
  and so on".
- **Player value:** the sow now only keeps away. This slice lets the boar win
  her over by the real ritual, played as a small minigame, with the screen
  always saying what to do next and which key does it. At the end she walks
  with him instead of away from him.
- **Scope:**
  - **The courtship, in four steps** (owner decision 2 of F-3). It starts
    when the boar walks, not runs, to within her comfort distance while she
    is calm.
    1. **Follow at her pace.** She walks slowly on through her home, and the
       boar keeps within a band behind or beside her, about 2.5–6 m, for about
       15 s in total. Too close and she moves off as before; too far and she
       loses interest. Either way the step's progress drains; it does not
       reset at once.
    2. **Grunt with her.** She pauses, and her ears flick in a steady beat,
       about every 0.8 s. The boar grunts on the beat. Four good grunts in a
       row finish the step; three misses in a row send her back to step 1.
    3. **Nudge her flank.** With her standing, the boar comes alongside her,
       within about 1.5 m of her flank, and nudges.
    4. **Rest your head on her back.** He holds the head on her back for about
       3 s, standing still. If he has been patient, she stands still for him,
       and they are a couple.
    - **Rushing:** running, attacking, or charging her during any step makes
      her trot off, and the courtship starts again from step 1. A rush, like
      any scare, switches the boar's run mode (key 3) off, so he walks
      again; RT held down still runs (owner decision 3).
    - During steps 3 and 4 she lets him touch her. Outside the courtship she
      keeps every distance rule of the first slice.
  - **The couple:** a card, "She walks with you now.", and from then on she
    follows the boar at a few metres and wanders near him when he stops,
    instead of keeping away. The fox is unchanged. Without saving, the couple
    is formed again each run.
  - **The boar's actions:** grunt and nudge/rest are new actions on keys that
    nothing else uses (proposed: keyboard `E` grunt, `F` nudge and hold to
    rest; pad `B` grunt, `Y` nudge and hold to rest, with `Y`'s debug hit
    reaction left on the keyboard's `6`). They show on the boar as small head
    movements (a dip for a grunt, a push for a nudge, a raised head for the
    rest), made procedurally or from existing clips, **never the attack
    clips**, which frighten her.
  - **Contextual instructions** (the owner's words above). The panel at the
    bottom of the screen says what to do now, how, and what to press:
    - exploring: moving, the camera, free look and zoom;
    - the sow in sight and not yet courted: walk, don't run, and get close;
    - each courtship step: what to do, the key on keyboard and pad, and
      progress (the follow bar, the grunt beat with hits and misses);
    - after a rush: why she left, and that the courtship starts again;
    - after any scare that switched run mode off: that he walks again;
    - the couple: that she walks with him now.
    - The animation debug keys move off the panel to a list shown while `F1`
      is held.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new headless test, made to fail first and added to the gate and the
    gates table, plays the courtship through real input and checks that:
    - each step completes as described, and the four together make the
      couple, with the card;
    - each step's failure works: following too close or too far drains the
      progress; three missed grunts send her back to step 1; running or
      attacking in any step makes her trot off and restarts it;
    - a courtship cannot be finished by holding keys, mashing them, or
      standing still: grunts off the beat miss, and a nudge or rest out of
      reach does nothing;
    - the instruction panel names the right step and keys at every stage,
      and switches back to exploring when the sow is out of sight;
    - after the bond she follows the boar: while he walks about the wood for
      a minute she stays within a few metres of him, never blocks him, and
      never leaves the wood;
    - outside the courtship every first-slice check still holds: the sow, fox,
      camera and discovery tests pass;
  - the frames gate shows each step with its instructions, and the card;
  - the owner plays it and can court her by following the instructions alone.
- **Out of scope:** the piglets (F-3's third slice), sounds (the grunt is
  shown, not heard), saving the couple, a rival male, the sow reacting to the
  fox, and a pause or options menu.
- **Owner decisions** (2026-09-24):
  1. **Owner decision:** the instruction panel at the bottom is contextual to
     what the player is doing, above all the courtship steps: what to do, how,
     and what to press. Recommended default: that, with the debug keys moved
     to a held `F1` list. Reason: the owner asked for it, and a minigame
     nobody can read is not played.
  2. **Owner decision:** build this slice now ("Do that, and that start it").
  3. **Owner decision** (2026-09-25): run mode switches off on any scare:
     when running or attacking near her frightens her, before or during a
     courtship. The owner answered "yes, drop run mode after a rush", then,
     choosing between a rush only and any scare, "Any scare
     (Recommended)". Recommended default: any scare. Reason: the owner
     stayed in run mode unawares after a spook, and every approach
     frightened her; their own spook was a run at her before any
     courtship. Whenever she is alarmed by a boar running at her or
     attacking within her alarm distance (9 m), key 3's run mode goes off,
     without cutting short an attack clip; RT held down still runs, and
     the panel's warning still says to let go of it.
- **Invented under artistic license** (reversible): the slice's name; the four
  steps' numbers (the 2.5–6 m follow band and 15 s, the 0.8 s beat, four
  grunts and three misses, 1.5 m for the nudge, 3 s for the rest); the keys;
  the head movements; the panel's wording.
  As built, all exports and constants in `scripts/sow.gd` unless named:
  - **the follow band, moved out:** from her comfort distance, 5 m, to
    9 m, instead of the proposed 2.5–6 m. In step 1 a boar within 5 m is
    following too close, and she walks off exactly as in the first slice,
    so its 2.5 m floor and its 3.2 m cornered run still hold (2.5 m was the
    floor itself, and a band inside 3.2 m would make her run); she leads
    at 1.4 m/s, slower than the boar's 2.2 m/s walk, so he follows by
    walking and stopping. 15 s in all, counted only while she walks on,
    leading him — not walking towards him at 0.5 m/s or more, as back
    past him — and he has not stood still (slower than 0.2 m/s) for more
    than 4 s: a boar who stands is not following her. While the bar holds
    for either, the panel says so (seed 5 of the courtship test,
    2026-09-25: cornered near the edge with the boar on her homeward
    side, her walks back past a boar who never moved filled 9.3 s of the
    bar; stood in that corner, the old rule gave 11.1 s on the gate's
    seed);
    out of the band the progress drains 1 s a second; with none left and
    him beyond 9 m for 5 s while she leads, she loses interest and it is
    over;
  - **the beat:** every 0.8 s; a grunt from 0.15 s early to 0.25 s late
    counts, since a cue that is seen is answered a little late; one grunt
    a flick, and a second is a miss; a flick with no grunt breaks the row;
    four in a row, three misses in a row; she hears him within 9 m. In
    step 2 she stands and lets him no nearer than 2.5 m, the first slice's
    floor, or she walks off and it is back to step 1; in steps 2–4 a boar
    beyond 9 m for 5 s sends her back to step 1;
  - **the nudge:** his snout, 0.8 m ahead of his centre, within 1.5 m of
    her flank, beside her middle (within 0.6 m along her), and facing her
    within 60°; **the rest:** the nudge key held 3 s unbroken, beside her
    flank, moving slower than 0.2 m/s;
  - **rushing:** running (faster than 3 m/s) or attacking within 9 m in any
    step: she runs, the courtship is over, and it begins again at step 1
    when he walks up once she has settled; the panel says why for 6 s. A
    boar that runs or attacks never begins it;
  - **the couple:** she keeps 2.6 m behind him and 1.8 m to one side while
    he moves, at 2.4 m/s, or at 5.2 m/s when more than 6 m off or when he
    runs; ahead of him and within 2.2 m of his way, the way he walks, she
    steps out of it at a run; once he has stood 1.2 s she wanders within
    6 m of him;
  - **the keys:** E / pad B grunt; F / pad Y nudge, held on to rest; pad
    Y's hit reaction stays on key 6 only; F1 held lists the debug keys;
  - **the head movements** (`scripts/boar_controller.gd`,
    `scripts/head_gesture.gd`): laid over the clips on the neck by a
    `SkeletonModifier3D`: a 0.4 rad dip for the grunt, a 14 cm push with a
    0.12 rad dip for the nudge, a 0.3 rad raise for the rest; her ear flick
    is a 0.18 rad twitch of her head and a "^ ^" mark over it for 0.25 s,
    lit on the panel too;
  - **the panel** (`scripts/instruction_panel.gd`): the sow is in sight
    within 25 m and out of it beyond 27 m; the wording is there;
  - **approaching her again** (the owner's play, 2026-09-25: "after
    spooking the sow once, it was not possible for me to approach her
    again"): she keeps away from a boar still in run mode and from one
    that keeps walking after her, by the first slice's settle rule, which
    is unchanged. While she is wary and no courtship is under way, the
    panel says so (after a rush, that he rushed her), to stop following
    her and stay back more than 8 m until she calms down, which keys stop
    and walk, and whether he is following her, too close or should stay
    still; once she is calm it says so and to walk up slowly. While the
    boar is set to run (key 3 until Space, 1 or 2; or RT held) with her
    in sight and not yet his, a warning above everything says so and that
    Space or letting go of RT walks. She is frightened from a rush until
    she settles, not for a fixed 6 s. Any scare switches run mode (key 3)
    off (owner decision 3), so the warning goes unless RT is held or key
    3 is pressed again, and the wary panel or the rush notice says he
    walks again;
  - **leading far from home:** when no way on leads nearer home, as with
    the boar between her and home far from it, her step 1 walks take any
    way that ends no nearer him and no more than 6 m farther from home.
    Near the edge of the wood with the boar on her inward side (review
    009, round 01: every such way led out of the wood, and she stood
    still for good while the panel said "Good"), she walks along the edge
    or back past him, on a way that never comes within her comfort
    distance of him and ends at least 1 m beyond it, with the same 6 m
    home rule; failing that, with no home rule and through the places'
    clear ground if need be, ending no farther out than she stands.
    Failing that too (review 012, finding 3: in a pocket at the edge, just
    inside 43 m, with a trunk 1–2 m off on one side and the boar 5.7 m off
    on the other, every way on ended beyond 43 m, came within her comfort
    distance of him or met the trunk, and she stood still for good), she
    takes the first open way in a sweep round her, every 1°, from
    straight away from him, 8 m down to 1 m, with the same rules about
    him, ending no farther out than 45 m, where she steers back from the
    bank, or than she stands beyond it; and failing that (review 013,
    finding 1: at 45 m, with the boar 5.7 m off on her inward side and
    trunks on both sides, only the way along the edge was open, and it
    ended at 45.9 m), the same again ending as far out as 46 m, 1 m
    beyond, or than she stands beyond that; the trees go on to 47 m. The
    sweep is that fine because review 013, round 02, found ways on 1–4°
    wide, and 1 m long, that a 5°, 2 m sweep missed. So she never stands
    still for good while a way on is open inside those bounds. Where none
    is she waits, pausing 0.5 s at a time, until he moves: in a census of
    4,239 picks 41–46.5 m out, with the boar 5.7 m off on 8 sides, that
    was one spot, 46 m out at (−46, 0) with the boar 45° off her inward
    side, where every way on that keeps her comfort distance of him meets
    a trunk or ends 46.7 m or more out;
  - **the courtship's first words:** it begins at her comfort distance, so
    she moves off at once. For the first 4 s, while the bar is empty and
    she moves off, the panel says "The courtship has begun: stop, let her
    walk ahead, then follow 5–9 m behind.", not "Too close" (review 009,
    round 01).
- **Done-when, extended in building** (the reason recorded, nothing
  weakened): the anti-cheese checks name what they hold — standing still
  for 40 s after walking up, forward held straight at her for 30 s, the
  grunt key held with the keyboard's repeats, mashing twenty times a
  second from a flick on, a second grunt on one flick, the nudge key held
  while walking up, the nudge key tapped over and over, a rest held half
  the time, and a nudge and a rest out of reach, each by its own rule; in
  steps 1 and 2 she keeps the first slice's 2.5 m floor, and in steps 3
  and 4 she lets him touch her, both checked; the first slice's test now
  states that every walking chase begins the courtship as she walks off
  and gets no further than step 1, where the floor holds, and starts each
  chase with no courtship under way; the boar's gestures are measured as
  a tilt of his head against the Idle clip at the same moment, since the
  clip alone lowers his snout to graze; and as a couple he also walks out
  and back on himself and straight through where she stands, since that
  is what her giving way is for. After review round 01: the rest held
  while inching in towards her, grunts on her flicks from beyond 9 m, and
  a walk straight at her in step 2 (the floor, and back to step 1) are
  each checked; the courtship's first panel line; four step-1 starts 39 m
  out near the edge with the boar coming from inside the wood; one grunt
  by the pad's B, and the last courtship's nudge and rest by the pad's Y;
  and the step-3 wording check takes whichever fault the panel names. The
  test's boar retries the head approach from her other end and, held up
  again and again, sidesteps longer and farther round (seeds 1–10 pass).

### F-3, second slice, follow-up — The courtship made playable

- **Status:** landed — 2026-09-26, pull request #15, tag `f3-courtship-playable`
- **The owner's words** (2026-09-25, quoted verbatim), after playing `main`:
  "well my problem is that I hardly manage to reproduce, I spook here and the
  only time I got to phase 2 I was not able to understand when to tap on
  rythm". This is the courtship's done-when item "the owner … can court her by
  following the instructions alone", waived at the merge, failing in play: a
  defect, fixed by this change (`PRINCIPLES.md`).
- **Player value:** the courtship is the game's minigame and its prize (the
  piglets) comes after it. Today a player scares her in step 1 and cannot read
  the beat in step 2. After this change, walking behind her is enough to win
  step 1, the beat is shown so it can be hit, and a scare costs time, not the
  whole courtship.
- **Scope:**
  - **Step 1, much easier** (owner decision 1). While the boar walks, not
    runs, within about 3–12 m of her, she keeps leading him on through her home
    and the bar fills; she no longer walks off from a walking boar in that
    band. Nearer than about 3 m she steps on ahead instead of taking fright; if
    he stops, she waits and the bar holds. Only running or attacking near her
    scares her. Near the edge and the places she keeps the ways on that #13
    gave her, so she never stands still for good.
  - **Step 2, a rhythm bar** (owner decision 2). The panel shows a bar with a
    marker sliding to a target on every beat, and a large "GRUNT" flash on the
    beat; the beat is slower, about 1.2 s, and the window wider, about a
    quarter of a second each side. Her ear flicks stay, on the same beat. Four
    good grunts in a row finish it; three misses in a row start the row again,
    within step 2.
  - **A scare keeps the step reached** (owner decision 3). Running at her or
    attacking near her makes her run as now; once she settles and he walks up
    again, the courtship resumes at the step it had reached, with that step's
    own progress begun again.
  - **Steps 3 and 4** keep their rules; the panel shows where to stand for the
    nudge (her flank, her middle) plainly enough to be found without trying.
  - **The panel** says what to do at every moment, in words a first-time player
    follows; the deferred tidy-up findings on it are answered here (the opening
    line on a fall back, the advice at (−46, 0)).
  - **Deferred from the tidy-up, answered here:** courtship seed 42, the
    untested last fallback walk if still true, and the stale lines in the
    `CLAUDE.md` courtship row.
- **Done when:**
  - `bash tools/gates.sh` is green, on fresh copies and in CI;
  - `tools/test_courtship.gd`, changed to the new rules and made to fail first
    against the old ones, checks each step, each failure and each scare;
  - **a scripted first-time player**, new in the test, that knows nothing but
    the panel: it reads the panel's text each frame for what to do and which
    key to press, and in step 2 presses on the rhythm bar's cue, and it courts
    her to the couple from several starts and seeds; the test fails if it
    cannot — so the panel is shown to be enough;
  - courtship seeds 1–10 and 42 pass; the sow, fox, camera, discovery and
    piglets tests still pass;
  - the frames show each step's panel, the rhythm bar mid-beat and on the beat;
  - **the owner plays it and courts her to the couple by following the panel.**
- **Out of scope:** sounds (the grunt and the beat stay visual), the nest's
  look and the piglets' coat, a practice mode, difficulty settings.
- **Owner decisions** (2026-09-25, the owner took the recommended default on
  all three):
  1. **Owner decision:** step 1 much easier: walking within about 3–12 m fills
     the bar and only running or attacking scares her. Recommended default:
     that. Reason: the owner could hardly get past step 1; stop-and-go
     following was the hard part. The alternatives were a slightly easier
     stop-and-go, or leaving step 1 as it is.
  2. **Owner decision:** a rhythm bar on the panel, a slower beat and a wider
     window. Recommended default: that. Reason: the owner could not tell when
     to grunt from her ear flicks. The alternative was only a slower beat and a
     wider window, with the ears as the cue.
  3. **Owner decision:** a scare keeps the step reached. Recommended default:
     that. Reason: losing the whole courtship to one mistake made it feel
     impossible. The alternative was starting again from step 1, as now.
  4. **Owner decision** (2026-09-26, after review 015, round 01, finding 4):
     forgive misses. A miss no longer undoes the good grunts; only three
     misses in a row start the four again, still in step 2, and a good grunt
     clears the misses. Recommended default: that. Reason: as built, every
     miss already started the row again, so the Misses counter meant
     nothing, and forgiving a miss suits "much easier". The alternatives
     were dropping the counter, or leaving it as built.
  5. **Owner decision** (2026-09-26, after review 015, round 02, finding 1):
     one grunt a beat counts. A second grunt on the same beat makes that
     beat a miss, taking back its good grunt, and it counts towards the
     three misses in a row; misses otherwise stay forgiven. Recommended
     default: that. Reason: with misses forgiven, tapping steadily two or
     three times a beat, without watching the beat, finished step 2 from
     any phase, which made the step pointless. The alternative was
     accepting that on the record.
  6. **Owner decision** (2026-09-26, after review 015, round 03, finding 1):
     forgive one miss. Two misses in a row, not three, start the four good
     grunts again; decision 5's one grunt a beat stays. Recommended default:
     that. Reason: with two misses forgiven, tapping every 0.8–0.9 s gave a
     hit and two forgiven misses every two beats, so tapping without
     watching the beat still won. The alternatives were accepting it on the
     record, or narrowing the window, not recommended since it makes the
     step hard at human reaction times. **Accepted on the record:** tapping
     at about once a beat, steadily at the beat's own pace (every
     1.05–1.35 s) or unsteadily (0.8–1.6 s apart), drifts through the 0.5 s
     window and can land four beats in a row; no rule about misses closes
     it, only a narrower window, and it is close to keeping the rhythm
     (review 015, round 04, finding 1: the round-03 table the owner decided
     from showed both).
- **Invented under artistic license** (reversible): the 3–12 m band, the
  1.2 s beat and the window, the bar's look and the "GRUNT" flash, her
  stepping ahead nearer than 3 m, the panel's wording.
  As built, all exports and constants in `scripts/sow.gd` unless named:
  - **step 1:** it still begins when a walking boar comes within her comfort
    distance, 5 m, while she is calm. The bar fills while he walks (0.2–3 m/s)
    3–12 m from her, whatever way she finds; she leads on at 1.4 m/s, on the
    walks on that #13 gave her. Nearer than 3.5 m she steps on ahead at 3 m/s,
    faster than his walk, along her way on, until he is 4.5 m off, picking a
    new way on when hers leads at him (review 015, finding 2: with him set on
    her way she ran straight at him); only with no way on open does she turn
    from him as when wary (in a pocket at the edge that took her back past him
    within 2.2 m), and only cornered within 3.2 m does she run, so the first
    slice's 2.5 m floor holds. Once he has stood 0.3 s she waits where she is
    and the bar holds. Beyond 12 m it drains 1 s a second; with it empty and
    him beyond 12 m for 5 s she loses interest;
  - **step 2:** a beat of 1.2 s and a window of 0.25 s either side; one miss is
    forgiven and two misses in a row start the good grunts again, still in
    step 2 (owner decisions 4 and 6); a second grunt on one beat makes it a
    miss and takes back its good grunt (owner decision 5); a beat that passes
    with no grunt near it, judged half a beat after it, is a miss too, and the
    panel counts each, "a miss (1 of 2)"; she hears him within 12 m, and
    nearer than 3.5 m she steps away from him. The rhythm bar
    (`scripts/instruction_panel.gd`) is 440 px and spans one beat, half a beat
    either side of a line in its middle; its marker slides from the left end
    to the line on every beat and on to the right end, the window drawn green
    about the line, and turns green on a hit and orange on a miss; "GRUNT!"
    lights, and the window brightens, as the marker enters the window, 0.25 s
    before the beat, until 0.2 s after it, so a player who answers it in
    0.2–0.45 s, as a person does, is on the beat (review 015, finding 1: lit
    0.1 s before the beat, a player answering in 0.35 s could not finish the
    step); her ear flicks and their lamp stay;
  - **a scare, or leaving her** (beyond 12 m for 5 s in steps 2–4, or with
    the bar empty in step 1), stops the courtship and keeps the step it had
    reached; once she is calm, walking up to her within her comfort
    distance goes on at that step, its progress begun again, and for 4 s
    the panel says the courtship goes on from that step;
  - **steps 3 and 4:** a ring on the ground, yellow, green once a nudge
    would reach her, 1.7 m out from her middle, square to her flank, on
    the boar's side of her unless his body standing on it facing her (0.9 m
    behind the ring) would meet a trunk there; the rules are unchanged;
  - **the couple:** having stood once beside a standing boar, she wanders
    next (the courtship test's seed 42: five stands in a row, 21 s);
  - **the lead walks:** a walk on stays clear of him by her comfort
    distance, or by where he stands when he is nearer; the random pass with
    no home rule before the sweep is gone (review 009, round 02, finding 1:
    no check saw it, and with the sweep in place the gate stayed green
    without it);
  - **the panel:** its lines are there; it keeps its 1000 px width, each
    line of the rush notice on its own.
- **Deferred from the tidy-up, as answered:** courtship seed 42 passes; the
  untested random lead-walk pass is removed rather than tested; the
  courtship's opening line shows only when it begins, and "goes on from
  step N" when it goes on after a scare, never on a step reached in play
  (review 009, round 02, finding 3); at (−46, 0), where no way on is open
  while he stands, the bar no longer waits on her leading, and the panel
  says she waits for him and to walk after her, which finishes the step
  (review 013, round 04, finding 4) — no invented fix was needed; the
  `CLAUDE.md` courtship row is rewritten, and its 64th-start freeze is
  named as the first pocket, which #13 took on (review 013, round 04,
  finding 2); `CLAUDE.md`'s unwrapped line is wrapped (review 014, round
  02, finding 3).

### F-3, third slice — The piglets

- **Status:** landed — 2026-09-25, pull request #11, tag `f3-piglets`
- **The request and the owner's words:** F-3 above; for this slice, "And the
  prize would be the little boars." and, 2026-09-25, "then start the
  piglets".
- **Player value:** the couple is the courtship's reward; the piglets are the
  prize the owner asked for. Bringing her home, staying while she makes a
  nest, and then walking the wood with a family behind him gives the boar a
  reason to come back to the Wallow and something to watch as he explores.
- **Scope:**
  - **Home to the Wallow.** After the bond, when the boar and the sow are both
    within about 8 m of the Wallow's middle, she begins a nest there. Until
    then she follows him as a couple, as now, and the panel says to take her
    home to the Wallow.
  - **The nest.** She gathers for about 20 s, walking short loops about the
    spot, and a mound of grass and twigs grows there in stages. It is built
    from primitives in `scripts/main_world.gd` or its own script, like the
    wood. Then she rests on it, on `Idle`, and does not follow him.
  - **The wait:** the real 115 days shortened to about 60 s. It counts only
    while the boar is within about 20 m of the nest. If he goes farther, it
    pauses, and she stays at the nest. The panel shows the wait as a bar and
    says to stay near.
  - **The birth:** four to six piglets, the number from the sow's seed, appear
    at the nest, with a card.
  - **The piglets** (owner decision 7 of F-3): each is the boar's model scaled
    to about 0.3 of his size, with a striped coat, pale bands along the body
    over the brown, from a shader set in the scene over the boar's texture,
    as the sow's coat is. There is no new asset and no change to the GLB. They
    use `Idle`, `Walk` and `Run`, played faster to match their size.
  - **The family.** After the birth the sow follows the boar as before, and the
    piglets follow her in a loose line, keeping within a few metres of her.
    - They trot when the family walks, and run when the boar runs.
    - They stay inside the wood.
    - They step out of the boar's way as she does.
    - The places never see them, and the fox ignores them, as it ignores her.
  - **The panel** says at every stage what to do now: take her home; she is
    building a nest, so stay near; wait with her, with the bar, or go back if
    he has wandered off; the piglets are born; your family follows you.
- **Done when:**
  - `bash tools/gates.sh` is green, locally and in CI;
  - a new headless test, made to fail first and added to the gate and the
    gates table, begins from a bonded couple and checks that:
    - the test may make the bond through the sow's own bond path, which the
      courtship test already covers, and says so;
    - no nest begins until both are at the Wallow;
    - the nest grows in stages while she gathers;
    - the wait counts only with him near, pauses when he leaves, and goes on
      when he comes back;
    - four to six piglets are born, each about 0.3 of the boar's size, smaller
      than the sow, striped, their coat's bands clearly lighter and darker
      along the body, checked from the shader as the sow's coat is;
    - as a family, over a minute of the boar walking and running about the
      wood, every piglet stays within a few metres of the sow and inside the
      wood, none is stuck for more than a couple of seconds, and none stands
      in the boar's way for more than a quarter of a second;
    - the places never see them, and the fox does not react to them;
    - the panel names the right stage and what to do at each;
  - the sow, fox, camera, discovery and courtship tests still pass;
  - the frames gate shows the nest, the birth card, the piglets close up for
    their stripes and size beside the sow, and the family walking with the
    boar;
  - the owner plays it: brings her home, waits, and walks with the piglets.
- **Out of scope:** the piglets growing up, more litters, the sow wary again
  after the birth, predators or rivals, the piglets straying or being lost,
  saving the family (without it, the family is made again each run), and
  sounds.
- **Depends on:** F-3's first two slices (the sow, the courtship).
- **Owner decisions** (2026-09-25):
  1. **Owner decision:** build the piglets now ("then start the piglets").
     The model was decided as F-3's decision 7: the boar's model scaled
     down, with a striped coat.
- **Invented under artistic license** (reversible):
  - the slice's name;
  - taking her home to the Wallow as the trigger, within about 8 m;
  - the 20 s nest of grass and twigs, and the 60 s wait counted within 20 m;
  - four to six piglets from her seed, about 0.3 of the boar's size;
  - the look of the stripes;
  - the loose line behind her;
  - the card's wording and the panel's.

  As built, all exports and constants in `scripts/sow.gd` unless named:
  - **home to the Wallow:** both within 8 m of the Wallow's middle, and the
    boar standing still there (slower than 0.3 m/s) with her for 2 s. The
    standing is added to the scope's "both within about 8 m" so that
    walking through the Wallow does not begin a nest by accident — "take
    her home" means stopping there — and so that a couple formed at the
    Wallow, as the courtship test's is, walks on as a couple; the panel
    says to stand still there. Before the nest, with him home at the
    Wallow and her not yet 1 m inside its 8 m, she comes in at once rather
    than standing a while, and her walks near him end inside it, falling
    back to any spot near him only when none inside is open from where she
    stands (review 011, finding 3: at its rim her walks often ended beyond
    8 m, and the nest took up to 30 s to begin; iteration 7);
  - **the nest** (`scripts/nest.gd`): on the Wallow's dry side, 4.7 m from
    its middle (`scenes/main.tscn`), out of the mud and the pond; four
    stages of primitives, each shown once her gathering reaches it — a
    trampled bed of straw-coloured grass with tufts at once, a low rim of
    grass with the first twigs at a third, a higher rim with more twigs
    and standing grass at two thirds, and a loose heap of long stalks
    leaning in over the rim, with branches, at the end; about 1 m high and
    3 m across when built;
  - **gathering:** 20 s, counted while she is within 2.6 m of the nest's
    middle; she walks at 1.2 m/s from stop to stop 1.4 m out round it, each
    1.25 rad farther round (about a fifth of a loop), pausing 0.6 s at each
    to gather; from farther off she first walks there at 2.4 m/s. The
    gathering goes on wherever he is; only the wait pauses;
  - **the wait:** 60 s, counted while the boar is within 20 m of the nest's
    middle; she stands on it, within 0.3 m of its middle, on `Idle`;
  - **the litter:** four to six, drawn from her seed by a generator of its
    own, so her other choices do not change it; the birth card is
    "<Number> piglets are born." (`scripts/main_world.gd`);
  - **the piglets** (`scripts/litter.gd`, `scripts/piglet.gd`): the boar's
    model and collision capsule at 0.3 of his size, on their own physics
    layer (5), colliding only with layer 1; their coat, a shader in
    `scenes/main.tscn` over the boar's texture, is his colours times (1.3,
    1.0, 0.7), a warmer, lighter brown, turned 85% of the way to a pale
    cream (linear 0.78, 0.62, 0.36) in eight bands round the body's long
    axis, running from shoulder to rump, pale where the cosine of eight
    times the angle round the body is above about a half, on the body
    between the shoulders and the rump and above the legs; the shader works
    in the model's own space, given it from the skin (a bone's rest pose
    times its bind pose, undone), so the bands stay on the body as it moves;
  - **the loose line:** each piglet keeps to its place along the way she has
    come, the first 1.5 m behind her and each next 0.8 m farther, swaying
    0.3 m to either side as she walks, within 44 m of the wood's centre; it
    moves as its place does and closes the gap at 2 m/s for each metre, and
    runs at 6.0 m/s, faster than her run, when more than 4 m off. It plays
    `Walk` below 1.6 m/s and `Run` above, a trot at the family's walk and a
    run at the boar's, at its speed over the boar's clip speed at its size,
    up to 4.5 times;
  - **out of his way:** ahead of the moving boar, within 6 m along his way
    and 1.6 m of it, a piglet steps out to 1.9 m from it at 6.0 m/s, steered
    round a trunk on that side; a place in his way is held beside it until
    he has passed. Held up 0.5 s (0.15 s while stepping out of his way), it
    tries a way to one side for 0.4 s;
  - **the panel** (`scripts/instruction_panel.gd`): as a couple, "She walks
    with you now", to take her home to the Wallow and stand still there, and
    how far it is, or, once he is home and she is not, how far she is from
    its middle; "She is making a nest — stay near", with the gathering's
    bar, that she gathers wherever he is and that the wait after counts only
    within 20 m, and, from farther off, that she gathers on without him
    (review 011, findings 3 and 4; iteration 7); "Wait with her at the
    nest", with the wait's bar, and whether he is near or has wandered off
    and should go back within 20 m; "The piglets are born!" and how many,
    for 8 s; then "Your family follows you".
- **Done-when, extended in building** (the reason recorded, nothing
  weakened): the home rule is checked both ways — standing in the clearing
  and just outside the Wallow, and walking through it with her, begin no
  nest; with the boar standing at home and her carried 25 m off, none
  begins until she is home too; the wait is checked on both sides of its
  20 m, at 18 m and at 22 m; the family is followed from three starts, the
  second and third near the east and the south-west edges with the
  piglets scattered about her, walking and running, and the boar then
  walks straight at a piglet three times after each; the piglets are set
  down in every place and about the fox; the coat's way back to the
  model's own space is checked against every bone's bind; a stuck piglet
  is one that walks less than 0.3 m, or less than half her way while she
  draws 1 m farther off, in 2 s while she walks more than 1.5 m with the
  boar more than 3 m off, since following her round a loop, stepping out
  of his way and back, and trailing out as her way straightens are not
  stuck; or, since iteration 7, one that falls 1 m farther behind its place
  in the line while getting less than half her way from where it was, as a
  piglet circling on the spot does (review 011, finding 2), except while
  the boar walks with its place in his way; the rim of the Wallow and the
  panel far from the gathering are checked too (review 011, findings 3 and
  4); and it passes on seeds 1–20 as well as its own.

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
  3. **Owner decision:** F-4 is built before F-3 ("build F-4 first").
     Recommended default: that. Reason: it is small, and free look makes
     watching the sow and the courtship much easier.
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
