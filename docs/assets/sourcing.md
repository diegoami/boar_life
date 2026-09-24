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
| [Sketchfab](https://sketchfab.com/tags/wild-boar) | per model: CC0, CC-BY, CC-BY-NC, or the Sketchfab Store licence | glTF download | Free models: filter by Downloadable and Animated. Paid models are in the Sketchfab Store, e.g. [3DRT's low-poly boar](https://sketchfab.com/3d-models/wild-animals-boar-eba1ee49e1b44eb28e7650cb8be7ee3c) (about US$19; its description lists 18 animations, but Sketchfab shows a single take, so they may need splitting into clips in Godot). **CC-BY-NC rules out a commercial release.** |
| [Fab](https://www.fab.com) (Epic) | [Fab Standard License](https://www.fab.com/eula?lang=en), or the listing's own licence | FBX, glTF (varies) | The Standard License says "usage is not limited to Unreal Engine"; no standalone redistribution. **Check the licence on each listing:** not every product uses the Standard License. Same repository rule as the Unity Asset Store. |
| [Unity Asset Store](https://assetstore.unity.com) | [Asset Store EULA](https://unity.com/legal/as-terms) (below) | Unity package → FBX via [unity-to-godot.md](unity-to-godot.md) | The widest choice of animated animals. Read the EULA notes below first. Raw files may not be shared. |
| itch.io, OpenGameArt | per pack | varies | Read each pack's licence; quality and rigs vary a lot. |

## The Unity Asset Store EULA

This is the builder's reading of the [Asset Store terms](https://unity.com/legal/as-terms),
checked 2026-09-24. It is not legal advice, and it is not an owner decision.

- **§2.2.1(a)** grants a licence "to incorporate the Asset, together with
  substantial, original content not obtained through the Unity Asset Store,
  into an electronic application or digital media that has a purpose, features,
  and functions beyond the display, performance, distribution, or use of
  Assets … as an embedded component of that Licensed Product, such that the
  Asset does not comprise a substantial portion of the Licensed Product".
  So the game needs substantial content of its own, not bought on the Asset
  Store, and the asset must not be a substantial part of it. A game made
  mostly of Asset Store animals would be a risk.
- **Other engines:** §2.2.1 names no engine, and nothing in the EULA forbids
  using an asset outside Unity. That is an inference from silence, not a grant.
  It holds only for ordinary assets:
  - **§2.2.2, Restricted Assets:** an asset designated "Restricted" in its
    accompanying materials has its own terms, and those win. Before buying,
    read the listing's **License type**; after downloading, read the package
    for such a designation.
  - Unity's own packages may carry different licences again. Read what comes
    with each one.
- **§2.3.2, Extension Assets:** "a single seat license to install and use any
  Asset categorized in the Asset Store as an 'Editor Extension' 'Scripting', or
  'Services' … only on a maximum of 2 computers." The boar's listing shows
  **License type: Extension Asset**, although its store category is 3D →
  Characters → Animals. If the 2-computer limit applies to it, it counts the
  people's machines that install and use the repository, the owner's first.
  The same clause exempts CI: "build farm servers and virtual machine
  instances used only for running, testing, or building projects with
  Extension Assets do not require separate seat license(s) or constitute use
  on more than 2 different computers." Whether the limit applies is open and
  recorded in `README.md`'s Assets table.
- **§2.2.1.1(d)** forbids distributing an asset except as the EULA allows,
  that is, embedded in the product. Hence no raw files in a public repository.

## Before adding an asset

1. The licence allows embedding it in a game we might sell: no `-NC` if a
   release is possible.
2. If its licence forbids sharing the raw files (Unity Asset Store, Fab,
   Sketchfab Store), the repository must stay private while the asset is
   tracked. `CLAUDE.md` records this for the boar; apply the same rule to any
   new asset like it.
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
- **Buy on Fab or the Sketchfab Store** when a specific, better animal is worth
  paying for. Same repository rule as Unity.
- **Commission or make one**, later, if the game needs an animal nobody sells.
  Rigging a quadruped is the hard part.

**Owner decisions**, answered by the owner on 2026-09-24 when the animals
request was shaped (see F-2 in [`ROADMAP.md`](../../ROADMAP.md)): low-poly,
free assets only, and the repository stays private. The questions were:

- the art direction: stylised low-poly (fits what exists, most CC0) or
  realistic (mostly paid, heavier);
- a budget: free only, or paid assets allowed;
- whether the repository should ever become public, which rules out EULA
  assets unless they are kept outside git.
