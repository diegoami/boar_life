# Boar Life

An exploration game in Godot 4 where you are a wild boar. Wander a low-poly wood about 110 m across and find its five named places. A fox lives there too: it goes about its business and keeps its distance. A sow lives at the Wallow: she lets the boar come nearer than the fox does, and runs if it runs at her or attacks near her. Walk up to her and you can court her, in four steps after the real ritual: walk after her as she leads you, grunt on the beat of her ear flicks as a rhythm bar on the panel shows it, nudge her flank from the ring on the ground beside her, and rest your head on her back. Rush her and she runs, but the courtship keeps the step you had reached: walk up to her again once she is calm and it goes on; whenever running or attacking frightens her, a boar set to run with 3 walks again; win her and she walks with you through the wood. Take her home to the Wallow and stand there with her, and she makes a nest, gathering while it grows; stay near while she rests on it, and four to six striped piglets are born, who follow her in a line as your family walks the wood. The panel at the bottom of the screen always says what to do next and which key does it: if you spook her, it says to stop running and stop following her until she calms down, and warns whenever you are running near her. The boar has its full animation set (idle, walk, run, attacks, hits, deaths, stun).

## Requirements

- Godot **4.7** (standard or .NET build; the project uses GDScript only)
- Jolt physics and the D3D12 renderer on Windows are configured in `project.godot`

## The boar files

The boar's licence forbids sharing its raw files, so they are not in git: they are in a private Cloudflare R2 bucket, `boar-life-assets`, fetched with [rclone](https://rclone.org). Without them the game does not run. Commits from before the move still hold them.

One-time setup:

1. In Cloudflare, **R2 → Manage API tokens**, create a token with **Object Read & Write** on `boar-life-assets` only.
2. Run `rclone config` and make a remote named `r2`: type `s3`, provider `Cloudflare`, the token's two keys, and the endpoint `https://<account id>.r2.cloudflarestorage.com`; then set `no_check_bucket = true` for it.
3. After re-exporting the boar, upload it, and update `tools/private_assets.sha256`:

```bash
rclone copy assets/wild_boar r2:boar-life-assets/wild_boar --include "*.glb" --include "*.png"
```

4. For CI, add the repository secrets `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` and `R2_ACCOUNT_ID` (**Settings → Secrets and variables → Actions**). A read-only token is enough there.

After a clone, `bash tools/fetch_assets.sh` puts the files in place. Run it too after pulling the change that stopped tracking them, or after returning from an older commit: git deletes them then.

## Running

```bash
godot --path . --editor   # open in the editor
godot --path .            # run the game
```

## Web demo

Once GitHub Pages is on (repository **Settings → Pages → Source: GitHub Actions**, one time), every push to `main` publishes the game at <https://diegoami.github.io/boar_life/> (`.github/workflows/pages.yml`). It needs a desktop browser with WebGL 2, a keyboard and a mouse or a gamepad; there are no touch controls. Click the game to capture the mouse. The web build uses Godot's Compatibility renderer, so it may look a little different from the desktop game.

To build it locally (needs the web export templates):

```bash
mkdir -p /tmp/web && godot --headless --path . --export-release Web /tmp/web/index.html
python3 -m http.server --directory /tmp/web
```

The gates (encoding check, headless import, script parse, a 300-frame run, the discovery test, the fox test, the camera test, the sow test, the courtship test, the piglets test and the demo test):

```bash
bash tools/gates.sh
```

## Demo

Press **P** (pad: **Start**) and the game plays itself: the boar tours the five places, courts the sow, takes her home, waits for the piglets, walks the wood with them and starts over. Any other key, pad button, stick or trigger gives the boar back. It starts by itself with `godot --path . -- --demo`, or with `?demo` in the web page's address: <https://diegoami.github.io/boar_life/?demo>.

## Controls

| Action | Keyboard / mouse | Gamepad |
| --- | --- | --- |
| Move | WASD | Left stick |
| Camera | Mouse | Right stick |
| Free look: turn the camera, keep walking the same way | Hold the right button | Hold the right stick pressed in |
| Zoom | Wheel | D-pad up / down |
| Run | 3 (stays on until Space, 1 or 2, or until running or attacking frightens the sow) | RT (hold) |
| Walk again, not run | Space (or 1 / 2) | let go of RT |
| Grunt (courtship step 2) | E | B |
| Nudge (courtship step 3); hold to rest your head (step 4) | F, held | Y, held |
| Debug animation keys on the panel | hold F1 | |
| Idle / Walk | 1 / 2 | A (reset) |
| Attack | 4 / Shift+4 | LT / RB |
| Hit reactions | 5 / 6 | X (Hit1; Hit2 only on 6) |
| Deaths | 7 / 8 | D-pad left / right |
| Stun | 9 | LB |
| Release cursor | Esc | |
| Start or stop the demo | P | Start |

Running and attacking near the sow frighten her. The grunt, the nudge and the rest are small head movements over whatever clip plays, never the attack clips.

## Layout

```
scenes/main.tscn           main scene (environment, boar, sow, fox, places, nest, piglets, camera, HUD)
scripts/main_world.gd      the wood, bank, landmarks, trail, grass; camera; discovery HUD
scripts/boar_controller.gd movement and animation state; the grunt and the nudge
scripts/head_gesture.gd    a small head movement laid over the clips (the boar's grunt, nudge and rest, her ear flick)
scripts/instruction_panel.gd the contextual panel at the bottom: what to do now and which key does it
scripts/place.gd           a named place the boar discovers
scripts/autoplay.gd        the demo: the game playing itself
scripts/wary_animal.gd     what the fox, the sow and the piglets share: calm activities, moving off, steering
scripts/fox.gd             the fox: its clips, when it moves off and gallops, where it walks
scripts/sow.gd             the sow: her coat, when she walks off and runs, her home at the Wallow, the courtship, the couple, the nest and the wait
scripts/nest.gd            her nest at the Wallow, built from primitives in four stages
scripts/litter.gd          her piglets: born at the nest, each the boar's model at 0.3 in a striped coat; their places in a line behind her
scripts/piglet.gd          a piglet: keeps its place, trots and runs, steps out of the boar's way
tools/gates.sh             the gates; tools/test_discovery.gd, test_fox.gd, test_camera.gd, test_sow.gd, test_courtship.gd and test_piglets.gd, the tests
assets/wild_boar/          boar model (GLB) and its extracted texture
assets/fox/                fox model (glTF), scaled to about 1 m long in the scene
docs/assets/               converting Unity assets; where to find more animals
```

## Assets

| asset | source | licence | notes |
| --- | --- | --- | --- |
| `assets/wild_boar/` | "Wild boar" by RedCambala, [Unity Asset Store 262076](https://assetstore.unity.com/packages/3d/characters/animals/mammals/wild-boar-262076) | Unity Asset Store EULA; the listing's licence type is **Extension Asset** | Converted Unity → FBX → Blender → GLB, 2026-09-20. Embedded in the game only; raw files may not be shared, so they are not tracked (see [The boar files](#the-boar-files)); older commits still hold them. Open: whether the Extension Asset limit of 2 computers (EULA §2.3.2) applies, since the store category is 3D → Characters → Animals. CI build machines are exempt either way. See [sourcing.md](docs/assets/sourcing.md#the-unity-asset-store-eula). The sow is the same GLB instanced again in `scenes/main.tscn`, 0.85 of the boar's size and 0.78 wide, with a lighter, greyer coat from a shader material in the scene over the same extracted texture; no new asset, and the GLB is unchanged. The piglets are the same GLB again, made in `scripts/litter.gd` at 0.3 of the boar's size, with a striped coat from a second shader material in the scene over the same texture: pale bands along the body over a warmer brown. |
| `assets/splash/` | rendered from the game by `tools/make_splash.gd` | our own screenshots, showing the boar and fox models above | the splash screen and the icon. |
| `assets/fox/Fox.gltf` | Fox from the [Ultimate Animated Animal Pack](https://quaternius.com/packs/ultimateanimatedanimals.html) by Quaternius; the pack's glTF folder on Google Drive, linked from that page, downloaded 2026-09-24 | CC0 1.0 (the pack's `License.txt`) | Unchanged, self-contained glTF (embedded buffer, flat-colour materials, no textures), about 1,850 triangles. Animations: `Attack`, `Death`, `Eating`, `Gallop`, `Gallop_Jump`, `Idle`, `Idle_2`, `Idle_2_HeadLow`, `Idle_HitReact1`, `Idle_HitReact2`, `Jump_ToIdle`, `Walk`. Imports about 5.9 m long and 2.7 m tall; the scene scales it by 0.17 to about 1 m long. The fox uses `Idle`, `Idle_2_HeadLow`, `Eating`, `Walk` and `Gallop`. |

- How the boar was converted, and how to convert the next Unity animal: [docs/assets/unity-to-godot.md](docs/assets/unity-to-godot.md). The Unity `.anim` clips must be baked with Unity's FBX Exporter; after that Godot can import the FBX directly.
- Where to find more animals, and the licence checks before adding one: [docs/assets/sourcing.md](docs/assets/sourcing.md).
- Animations `boar_controller.gd` expects: `Idle`, `Walk`, `Run`, `Attack1`, `Attack2`, `Hit1`, `Hit2`, `Death1`, `Death2`, `StunGet`, `Stun`, `StunOut`. The sow uses `Idle`, `Walk` and `Run`; so do the piglets, played faster for their size.
