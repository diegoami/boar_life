# Getting more animals

Godot has fewer ready-made animal packs than Unity. Engine-neutral stores cover
the gap, and a Unity package can be converted ([unity-to-godot.md](unity-to-godot.md)).
Checked 2026-09-24; licences change, so re-read the terms before each download.

## What an animal needs

- a rigged, skinned mesh with at least **idle, walk and run**; eat, alert and
  flee make it feel alive;
- glTF (`.glb`) or FBX, or a Unity package we can convert;
- a look that sits with the low-poly boar and the primitive wood;
- a licence that allows embedding it in the game, and that tells us whether the
  repository can ever be public.

## Where to look

| source | licence | formats | notes |
|---|---|---|---|
| [Quaternius, Ultimate Animated Animal Pack](https://quaternius.com/packs/ultimateanimatedanimals.html) (also on [Poly Pizza](https://poly.pizza/bundle/Animated-Animal-Pack-ILAPXeUYiS)) | CC0 | glTF, FBX, OBJ, Blend | 12 low-poly animals, each with 12+ animations (walk, gallop, attack, death, …). Cow, Donkey, Deer, Alpaca, Bull, Fox, Shiba Inu, Stag, Husky, Wolf, White Horse, Horse. Deer, stag, fox and wolf belong in a wood. No boar. **The easiest start:** glTF straight into Godot, no conversion, no licence limits. |
| [Poly Pizza](https://poly.pizza) | per model, CC0 or CC-BY | glTF | Search for animals; CC-BY needs the author credited. |
| [Sketchfab](https://sketchfab.com/tags/wild-boar) | per model: CC0, CC-BY, CC-BY-NC, or the Store's licence | glTF download | Filter by Downloadable and Animated. Several animated boars exist, e.g. [3DRT's low-poly boar](https://sketchfab.com/3d-models/wild-animals-boar-eba1ee49e1b44eb28e7650cb8be7ee3c) (18 animations). **CC-BY-NC rules out a commercial release.** |
| [Fab](https://www.fab.com) (Epic) | Fab Standard License | FBX, glTF (varies) | Allows use with any engine, [not only Unreal](https://forums.unrealengine.com/t/can-i-use-assets-from-fab-for-godot-engine/2451166); no standalone redistribution. Same repository rule as the Unity Asset Store. |
| [Unity Asset Store](https://assetstore.unity.com) | Standard Unity Asset Store EULA | Unity package → FBX via [unity-to-godot.md](unity-to-godot.md) | The widest choice of animated animals. §2.2.1 lets us embed an asset in a product with "substantial, original content", in any engine. Raw files may not be shared, which keeps this repository private. |
| itch.io, OpenGameArt | per pack | varies | Read each pack's licence; quality and rigs vary a lot. |

## Before adding an asset

1. The licence allows embedding it in a game we might sell: no `-NC` if a
   release is possible.
2. If it is not CC0 or CC-BY, the repository stays private while it is tracked
   (decided in `CLAUDE.md`).
3. Credit is recorded: author, source URL, licence and product id go in the
   Assets table in `README.md` in the same change.
4. The rig has the animations the game needs, checked in Godot's import, not
   on the store page.
5. The look fits the boar and the wood; the frames gate shows it.

## Getting more of them: options

- **Start CC0 (Quaternius).** Deer, stag, fox and wolf could fill the wood
  with no conversion and nothing that ties the repository to private. Style:
  low-poly, like the boar.
- **Convert from Unity when an animal is missing.** For animals no CC0 pack
  covers (a badger, a hare, birds), look on the Asset Store. The conversion is
  now written down, and the direct FBX import can skip Blender.
- **Buy on Fab or Sketchfab Store** when a specific, better animal is worth
  paying for. Same repository rule as Unity.
- **Commission or make one**, later, if the game needs an animal nobody sells.
  Rigging a quadruped is the hard part.

**Owner decisions needed** before the animals request is shaped:

- the art direction: stylised low-poly (fits what exists, most CC0) or
  realistic (mostly paid, heavier);
- a budget: free only, or paid assets allowed;
- whether the repository should ever become public, which rules out EULA
  assets unless they are kept outside git.
