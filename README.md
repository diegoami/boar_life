# Boar Life

An exploration game in Godot 4 where you are a wild boar. Wander a low-poly wood about 110 m across and find its five named places. A fox lives there too: it goes about its business and keeps its distance. A sow lives at the Wallow: she lets the boar come nearer than the fox does, and runs if it runs at her or attacks near her. The boar has its full animation set (idle, walk, run, attacks, hits, deaths, stun).

## Requirements

- Godot **4.7** (standard or .NET build; the project uses GDScript only)
- Jolt physics and the D3D12 renderer on Windows are configured in `project.godot`

## Running

```bash
godot --path . --editor   # open in the editor
godot --path .            # run the game
```

The gates (encoding check, headless import, script parse, a 300-frame run, the discovery test, the fox test, the camera test and the sow test):

```bash
bash tools/gates.sh
```

## Controls

| Action | Keyboard / mouse | Gamepad |
| --- | --- | --- |
| Move | WASD | Left stick |
| Camera | Mouse | Right stick |
| Free look: turn the camera, keep walking the same way | Hold the right button | Hold the right stick pressed in |
| Zoom | Wheel | D-pad up / down |
| Run | 3 (toggle) | RT (hold) |
| Idle / Walk | 1 / 2 | A (reset) |
| Attack | 4 / Shift+4 | LT / RB |
| Hit reactions | 5 / 6 | X / Y |
| Deaths | 7 / 8 | D-pad left / right |
| Stun | 9 | LB |
| Release cursor | Esc | |

## Layout

```
scenes/main.tscn           main scene (environment, boar, sow, fox, places, camera, HUD)
scripts/main_world.gd      the wood, bank, landmarks, trail, grass; camera; discovery HUD
scripts/boar_controller.gd movement and animation state
scripts/place.gd           a named place the boar discovers
scripts/wary_animal.gd     what the fox and the sow share: calm activities, moving off, steering
scripts/fox.gd             the fox: its clips, when it moves off and gallops, where it walks
scripts/sow.gd             the sow: her coat, when she walks off and runs, her home at the Wallow
tools/gates.sh             the gates; tools/test_discovery.gd, test_fox.gd, test_camera.gd and test_sow.gd, the tests
assets/wild_boar/          boar model (GLB) and its extracted texture
assets/fox/                fox model (glTF), scaled to about 1 m long in the scene
docs/assets/               converting Unity assets; where to find more animals
```

## Assets

| asset | source | licence | notes |
| --- | --- | --- | --- |
| `assets/wild_boar/` | "Wild boar" by RedCambala, [Unity Asset Store 262076](https://assetstore.unity.com/packages/3d/characters/animals/mammals/wild-boar-262076) | Unity Asset Store EULA; the listing's licence type is **Extension Asset** | Converted Unity → FBX → Blender → GLB, 2026-09-20. Embedded in the game only; raw files may not be shared, so this repository is private. Open: whether the Extension Asset limit of 2 computers (EULA §2.3.2) applies, since the store category is 3D → Characters → Animals. CI build machines are exempt either way. See [sourcing.md](docs/assets/sourcing.md#the-unity-asset-store-eula). The sow is the same GLB instanced again in `scenes/main.tscn`, 0.85 of the boar's size and 0.78 wide, with a lighter, greyer coat from a shader material in the scene over the same extracted texture; no new asset, and the GLB is unchanged. |
| `assets/fox/Fox.gltf` | Fox from the [Ultimate Animated Animal Pack](https://quaternius.com/packs/ultimateanimatedanimals.html) by Quaternius; the pack's glTF folder on Google Drive, linked from that page, downloaded 2026-09-24 | CC0 1.0 (the pack's `License.txt`) | Unchanged, self-contained glTF (embedded buffer, flat-colour materials, no textures), about 1,850 triangles. Animations: `Attack`, `Death`, `Eating`, `Gallop`, `Gallop_Jump`, `Idle`, `Idle_2`, `Idle_2_HeadLow`, `Idle_HitReact1`, `Idle_HitReact2`, `Jump_ToIdle`, `Walk`. Imports about 5.9 m long and 2.7 m tall; the scene scales it by 0.17 to about 1 m long. The fox uses `Idle`, `Idle_2_HeadLow`, `Eating`, `Walk` and `Gallop`. |

- How the boar was converted, and how to convert the next Unity animal: [docs/assets/unity-to-godot.md](docs/assets/unity-to-godot.md). The Unity `.anim` clips must be baked with Unity's FBX Exporter; after that Godot can import the FBX directly.
- Where to find more animals, and the licence checks before adding one: [docs/assets/sourcing.md](docs/assets/sourcing.md).
- Animations `boar_controller.gd` expects: `Idle`, `Walk`, `Run`, `Attack1`, `Attack2`, `Hit1`, `Hit2`, `Death1`, `Death2`, `StunGet`, `Stun`, `StunOut`. The sow uses `Idle`, `Walk` and `Run`.
