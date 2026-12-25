# Review 018 — splash screen and icon, round 01

- **Revision:** `9ce9667e45383b0dcaffb3c1d6e89230de518119`
- **Base:** `e48ff5bc6d6d80d93ba5de201402ce1a5b0ea86b`
- **Files** (local diff from the base; no pull request): `README.md`,
  `assets/splash/icon.png`, `assets/splash/icon.png.import` (renamed from
  `icon.svg.import`), `assets/splash/splash.png`,
  `assets/splash/splash.png.import`, `icon.svg` (deleted), `project.godot`,
  `tools/make_splash.gd`, `tools/make_splash.gd.uid`
- **Reviewer:** Claude, fresh context; model id withheld (session rule)
- **Mode:** Claude Code

## What was checked

- **Smoke gate** on a fresh `git archive` copy of the revision, the boar files
  copied from the working tree, Godot 4.7.2 on Linux, one Godot at a time:
  `gates: PASS` (1 warning line).
- **Web export** of the same copy: exit 0, no error or warning line.
  `index.html` is titled `Boar Life`, loads `index.png` (the splash, the same
  size in bytes) over `#846d54`; the icon is exported as `index.icon.png`.
  `make_splash` does not appear in `index.pck`.
- **`tools/make_splash.gd`** re-run under `xvfb-run` on the copy: both PNGs
  were rewritten and are byte-identical to the committed ones.
- **The two PNGs, looked at.** `splash.png` (1280×720): the title and subtitle
  are legible, the boar and the sow face the viewer on the trail, the fox is at
  the left, no interface panel shows. `boot_splash/bg_color` matches its sky.
  `icon.png` (256×256): the boar, clearly.
- **No raw boar asset added:** the tree holds only the two `.import` files
  under `assets/wild_boar/`, as before; the new PNGs are renders.
- **The rename:** nothing reads or writes `user://`, so the changed user data
  folder loses nothing; no file refers to `icon.svg` outside older review
  records.

Not checked: the splash as shown on a desktop start or in a browser, and
Windows.

## Findings

1. **non-blocking** — `project.godot:31` still says
   `project/assembly_name="AnimalGOD"`. It is in the `[dotnet]` section, which
   `CLAUDE.md` records as inert, so nothing a person sees changes.
2. **non-blocking** — `README.md`, "Layout": the list of `tools/` does not name
   `tools/make_splash.gd`; only the Assets row does, and the command to re-run
   it is only in the script's header.
3. **non-blocking** — `tools/make_splash.gd`: the comment `# The icon: the
   boar's head, no text.` does not match `icon.png`, which shows the whole boar
   with the wood behind. At tab-icon size the boar will be small; whether that
   is good enough is the owner's eye.

— Claude (model id withheld (session rule)), reviewer

No blocking finding remains.
