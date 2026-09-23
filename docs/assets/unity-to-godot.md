# Unity asset → Godot

How an animated character from the Unity Asset Store becomes a Godot asset, as
done for the wild boar (RedCambala "Wild boar"), 2026-09-20. Check the licence
before starting: [sourcing.md](sourcing.md).

**The lesson:** a Unity package's `.fbx` often holds only the mesh and the rig.
The animations live in separate Unity `.anim` clips, which neither Godot nor
Blender can read. Unity's own FBX Exporter bakes them into an FBX, but only if
you export the object that owns the Animator, with **Model(s) + Animation**.

## What a Unity package holds

For the boar, under `Assets/RedCambala/Animals/WildBoar/` (note `Animals`,
plural):

| file | Godot can use it? |
|---|---|
| `Meshes/Boar.fbx` — skinned mesh and skeleton, **no animations** | yes, but without motion |
| `Textures/TextureBoar.png` — the albedo texture | yes |
| `Animations/*.anim` — the 12 clips | no: Unity-only |
| `Animations/Boar.controller`, `Boar 1.controller`, `Mesh.controller` | no: Unity-only |
| `Prefabs/BoarAnimator.controller`, `Prefabs/BoarPrefab.prefab` | no: Unity-only |
| `Materials/MaterialBoar.mat` | no: Unity-only; rebuild from the texture |
| `Scripts/*.cs` (animation keys, a demo camera), `Demo/` (a sample scene), `Documentation/` (a PDF of the keys) | no: not needed |

## 1. Bake the animations in Unity

We used a separate Unity project beside this one (`../boardemo`, Unity
6000.6.2f1, URP) with the official **FBX Exporter** package
(`com.unity.formats.fbx` 5.1.6). No third-party extractor is needed.

1. Import the package into the Unity project.
2. Drag the prefab into a scene and expand it in the Hierarchy.
3. Select the object that **owns the Animator**. For the boar that is the
   child `Boar`, not the top-level `BoarPrefab`, whose Animator is empty
   (`Controller: None`).
4. Check that its Animator uses the controller with the expected clips
   (`BoarAnimator`).
5. Right-click it → **Export To FBX**, with:
   - Include: **Model(s) + Animation**
   - Animated Skinned Mesh: **on**
   - Export Format: **Binary**
   - Object Position: **Local Pivot**
6. Export to a **new** file name (`Export/BoarPrefab2.fbx`), so a failed
   attempt can't be mistaken for the good one.

**Check the export before going on.** The size gives it away: the model-only
export `Export/Boar.fbx` is 134 KB, while `Export/BoarPrefab2.fbx`, with all 12
takes, is 6.3 MB. Blender reported 0 actions and 0 NLA tracks for the first
two attempts. They had exported the wrong object, or used "Model(s) Only".

Magenta materials in Unity mean the package's Built-in pipeline materials
don't render in a URP project. That doesn't affect the export.

## 2. Bring the FBX into Godot

### Direct: FBX into Godot (verified 2026-09-24)

Godot 4.7 imports the Unity-exported FBX itself (the built-in ufbx importer).
Dropped into a scratch project, `BoarPrefab2.fbx` gave all 12 animations with
the same lengths as below within 0.03 s (`StunOut` is 0.60 s), a 19-bone
skeleton, and a `MaterialBoar` material whose albedo texture comes embedded in
the FBX. The render showed the brown
texture. **Try this first**: it skips Blender.

### Through Blender (how the boar in this repository was made)

Blender 5.2 was the normalisation step:

1. File → Import → FBX: `BoarPrefab2.fbx`. The armature appears as `Base`.
2. Check the actions: select `Base`, open the **Dope Sheet → Action Editor**,
   pick each action and press Space. There should be 12, e.g. `Idle` at
   frames 1–71, `Walk` 1–33, `Run` 1–11.
3. If the model is white, first switch the viewport to **Material Preview**:
   Solid shading shows no textures. If it is still white, connect
   `TextureBoar.png`: Image Texture → Principled BSDF Base Color, Metallic 0,
   Roughness 1 (Unity's material had metallic 0 and smoothness 0).
4. File → Export → glTF 2.0, **glTF Binary (.glb)**, with all actions, sampled
   at 30 fps.
5. Put the `.glb` under `assets/<animal>/`. On import, Godot extracts the
   embedded texture beside it (`wild_boar_TextureBoar.png`).

```
Unity prefab + .anim clips
    → Unity FBX Exporter (Model(s) + Animation)
BoarPrefab2.fbx, 12 takes
    → Godot directly, or Blender → glTF binary
wild_boar.glb
    → Godot 4.7
```

## 3. Wire it up in Godot

- **Use the names Godot shows.** Read them from the imported scene's
  `AnimationPlayer`, not from Unity. The boar's, with Godot's lengths:

  | animation | length | loops |
  |---|---:|---|
  | `Idle` | 2.33 s | yes |
  | `Walk` | 1.07 s | yes |
  | `Run` | 0.33 s | yes |
  | `Attack1` | 1.00 s | no |
  | `Attack2` | 1.40 s | no |
  | `Hit1` | 0.67 s | no |
  | `Hit2` | 0.67 s | no |
  | `Death1` | 0.67 s | no |
  | `Death2` | 0.67 s | no |
  | `StunGet` | 0.63 s | no |
  | `Stun` | 1.00 s | no |
  | `StunOut` | 0.63 s | no |

- **Loop only locomotion.** `scripts/boar_controller.gd`
  (`_configure_animation_loops`) sets the loop mode in `_ready()`, when the
  scene starts, because the import does not carry Unity's loop flags.
  One-shots (attacks, hits, deaths) play once and hand back to locomotion. `StunGet → Stun → StunOut` is a
  queue driven by `animation_finished`.
- **Place the model** as a child of the body that moves it. The boar sits at
  `(0, 0.62, 0)`, rotated 180° about Y, inside the `CharacterBody3D`.
- **Record its provenance** in `README.md` (the Assets table) in the same
  change that adds it.

## Checklist for the next animal

1. The licence allows it ([sourcing.md](sourcing.md)); note the product id.
2. Import the package into the Unity project; find the prefab, the FBX, the
   textures, the Animator controller and the `.anim` clips.
3. Instantiate the prefab; select the object that owns the Animator; confirm
   its controller has the clips.
4. Export To FBX: Model(s) + Animation, Animated Skinned Mesh, new file name.
5. Check the takes are there (the file size; Godot's import or Blender's Action
   Editor).
6. Import into Godot directly; go through Blender only if the material, scale or
   actions need fixing.
7. Read the exact animation names in Godot; loop only locomotion.
8. Add physics, input and behaviour in Godot, and the provenance row in
   `README.md`.
