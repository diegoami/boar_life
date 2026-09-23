# Review 004 — asset docs, implementation, round 01

- **Revision:** `6ee1f7960eabe63c2db9a3447f01767f4419d1b4`. This is the head of pull request #4 (`gh pr view 4 --json headRefOid`), and it equals local `git rev-parse HEAD` on `docs/asset-pipeline`.
- **Files checked:** `CLAUDE.md`, `README.md`, `ROADMAP.md`, `docs/assets/sourcing.md`, `docs/assets/unity-to-godot.md`. This is the pull request's file list (`gh pr view 4 --json files`), and it equals `git diff --name-only $(git merge-base main HEAD)..HEAD`.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent session that has not seen the implementation.
- **Mode:** Claude.

## What was reproduced

- **The Unity project (`../boardemo`), read only.**
  - `ProjectVersion.txt` is `6000.6.2f1`. The manifest has `com.unity.formats.fbx` `5.1.6` and URP `17.6.0`.
  - `Export/Boar.fbx` is 134,064 B and `Export/BoarPrefab2.fbx` is 6,306,480 B.
  - The layout is under `Assets/RedCambala/Animals/WildBoar/`.
  - In `BoarPrefab.prefab`, the top-level `BoarPrefab` Animator has `m_Controller: {fileID: 0}`. The child `Boar` Animator points at `Prefabs/BoarAnimator.controller`.
  - `MaterialBoar.mat` uses the built-in Standard shader with `_Metallic: 0` and `_Glossiness: 0`.
  - All of these match the doc.
- **`wild_boar.glb`.** I read the JSON chunk and took each animation's sampler input max:
  - Idle 2.331, Walk 1.0656, Run 0.333, Attack1 0.999, Attack2 1.3986, Hit1/Hit2/Death1/Death2 0.666, StunGet 0.6327, Stun 0.999, StunOut 0.6327.
  - These match the table at `unity-to-godot.md:97-108` to two decimals.
  - The generator is Blender glTF I/O v5.2.40, and the skin has 18 joints.
- **Direct FBX import.** I copied `BoarPrefab2.fbx` into a scratch project (`review4_fbx`), ran `godot --headless --import`, then an inspection script. The result:
  - `Skeleton3D bones=19`
  - `MaterialBoar` with an albedo texture extracted from the FBX (`BoarPrefab2_0.png`, 2048², mean colour (170,155,147))
  - `ANIMS 12`
  - The claim is reproduced, with the length caveat in finding 5. I did not render a frame.
- **`scripts/boar_controller.gd`.**
  - `LOOPING_ANIMATIONS := [&"Idle", &"Walk", &"Run"]` (line 10).
  - One-shots set `one_shot_active` and hand back through `_on_animation_finished`.
  - Stun is `_play_sequence([&"StunGet", &"Stun", &"StunOut"])`.
  - This matches the doc, apart from finding 6.
- **`scenes/main.tscn:141-143`.** `BoarVisual` sits at `position = Vector3(0, 0.62, 0)` with `rotation_degrees = Vector3(0, 180, 0)` under the `Boar` `CharacterBody3D`. This matches the doc.
- **Unity Asset Store EULA** (`unity.com/legal/as-terms`, fetched 2026-09-24). The texts behind findings 1–2 are:
  - **§2.2.1(a):** "to incorporate the Asset, together with substantial, original content not obtained through the Unity Asset Store, into [a Licensed Product] … such that the Asset does not comprise a substantial portion of the Licensed Product".
  - **§2.2.2:** Restricted Assets carry their own terms.
  - **§2.3.2:** a single-seat licence, "only on a maximum of 2 computers", for "any Asset categorized in the Asset Store as an 'Editor Extension' 'Scripting', or 'Services' (collectively, 'Extension Asset')". Build farms and VMs are exempt.
  - No clause restricts the engine.
- **The listing, 262076.**
  - Title "Wild boar", publisher RedCambala.
  - "License agreement: Standard Unity Asset Store EULA", **"License type: Extension Asset"**.
  - Version 1.0, released Jan 27 2026, category 3D/Characters/Animals/Mammals.
- **Quaternius and Poly Pizza.** Quaternius shows the pack as CC0, with 12 animals, "more than 12 unique animations", and FBX/OBJ/Blend/glTF. The Poly Pizza bundle is Quaternius, CC0, and lists Cow, Donkey, Deer, Alpaca, Bull, Fox, Shiba Inu, Stag, Husky, Wolf, White Horse and Horse. This matches `sourcing.md:20`.
- **Fab.** The fab.com/eula summary says: "Use the assets with any compatible tools (usage is not limited to Unreal Engine)" and "Share the asset (directly, via a private repository …) with your collaborators". Fab's documentation also notes products that stay under the legacy UE Marketplace License. The linked forum thread is a single unanswered question (Discourse JSON: `posts_count` 1).
- **Sketchfab.** The API for `eba1ee49…`: 3DRT.com, `isDownloadable: false`, `price: 1900` (US$19, Store), licence "Standard", 2,044 faces. The tag page resolves. A `q=boar&animated&downloadable` search returns many CC-BY and CC-BY-NC boars.
- **The never-read-or-echo rule.** The five files contain no absolute path, user directory or Godot install path; `../boardemo` is relative. ROADMAP F-2 quotes the owner verbatim, has status `requested` and leaves the iteration empty.
- **Gates.**
  - `bash tools/gates.sh`: `gates: PASS — import clean, scripts parse, 300 frames and the discovery test without errors (0 warning line(s))`.
  - `gh pr checks 4`: `smoke pass`, `GitGuardian pass`.

## Findings

1. **blocking.** `docs/assets/sourcing.md:24` and `CLAUDE.md:113-115` misstate the Unity EULA.
   - They say §2.2.1 lets us embed "in a product with 'substantial, original content', in any engine". The quote drops two conditions of the same sentence: the content must be "not obtained through the Unity Asset Store", and "the Asset does not comprise a substantial portion". Both matter for F-2, whose plan (`sourcing.md:44-46`) is to convert more Asset Store animals.
   - "In any engine" is not in §2.2.1. It holds only by silence, and only for non-Restricted Assets. §2.2.2 Restricted Assets, and Unity-published assets under the Unity Companion License, can be tied to Unity.
   - A builder picking the next Unity animal would act on this row. Fix: quote the full condition, and add to the checklist: "not a Restricted Asset; not Unity-published under the Companion License".
2. **blocking.** The seat limit on the boar is not recorded. `README.md:53` and `docs/assets/sourcing.md:24` omit it.
   - The listing states **"License type: Extension Asset"** for the boar. The README row gives only "Standard Unity Asset Store EULA", so it does not match the listing. `sourcing.md` does not mention §2.3.2.
   - §2.3.2 defines Extension Assets by category ("Editor Extension", "Scripting", "Services"), and the boar is in Characters/Animals. So whether the 2-computer single-seat limit binds is at least ambiguous. The PR body argues it away, but the durable docs never mention it.
   - The owner acts on this: every clone of this repository installs the asset, while CI and VMs are exempt.
   - Fix: record the listing's licence type in the provenance row. Record the §2.3.2 reading, and whether it binds, as an owner decision or an open question in `sourcing.md`, not as settled.
3. **blocking.** `CLAUDE.md:113-115` records the §2.2.1 reading under "**Decided, and not to be re-opened**".
   - That reading is the implementer's interpretation, dated 2026-09-24 and citing `docs/assets/sourcing.md`. It has no owner-decision mark, recommended default or reason, which `PRINCIPLES.md` (Owner decisions) requires. Nothing in the PR shows the owner decided it.
   - It freezes an overstated licence claim (finding 1) against future review.
   - Fix: move it out of the decided list, or record it as an owner decision in the required form after the owner confirms it.
4. **blocking.** `docs/assets/sourcing.md:23` cites the wrong source for Fab.
   - The link behind "[not only Unreal](https://forums.unrealengine.com/t/can-i-use-assets-from-fab-for-godot-engine/2451166)" goes to an unanswered user question, so it does not support the claim.
   - The claim itself is right for the Fab Standard License: fab.com/eula says "usage is not limited to Unreal Engine" and allows sharing through a private repository. But some Fab products remain under the legacy UE Marketplace License, noted on their listing.
   - Fix: cite `https://www.fab.com/eula`, and add "check the listing is under the Standard License, not the legacy UE Marketplace License".
5. **non-blocking.** `docs/assets/unity-to-godot.md:59-60` says "all 12 animations with the same lengths as below". That is not exact.
   - The direct FBX import gives StunOut 0.601 s, against the table's 0.63 s, and Idle 2.336 s, against 2.33 s.
   - It does not matter to the controller, which chains on `animation_finished`, but "same" should read "the same to within a frame, except StunOut (0.60 s)".
6. **non-blocking.** `docs/assets/unity-to-godot.md:110-112` says `_configure_animation_loops` "sets the loop mode on import".
   - It runs in `_ready()` (`scripts/boar_controller.gd:20`) and sets `loop_mode` at runtime. The `.import` settings are untouched.
   - A builder copying the pattern should know that the loop flags live in code, not in the Import dock.
7. **non-blocking.** `docs/assets/sourcing.md:22` offers "[3DRT's low-poly boar]" as the example right after "Filter by Downloadable and Animated".
   - That model is a paid Sketchfab Store item (US$19, Standard licence, `isDownloadable: false`), so that filter would not show it.
   - Say it is a Store purchase, or give a downloadable CC-BY example.
8. **non-blocking.** `docs/assets/unity-to-godot.md:17-23`: the package table omits folders that are there.
   - `Animations/` also holds three controllers (`Boar.controller`, `Boar 1.controller`, `Mesh.controller`), and `Scripts/`, `Demo/` and `Documentation/` exist.
   - A builder may take one of these controllers for the right one. The doc does name `BoarAnimator` at step 4, which helps.
9. **non-blocking.** `docs/assets/sourcing.md:31-32` says "If it is not CC0 or CC-BY, the repository stays private while it is tracked (decided in `CLAUDE.md`)".
   - `CLAUDE.md` decided this only for the Unity EULA boar.
   - Either make it a proposal, or add it to the owner decisions at `sourcing.md:52-58`.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
Blocking findings remain: 1, 2, 3 and 4.
