# Review 017 — the self-playing demo (F-6), round 01

- **Revision:** `1abf83eddeb21233c23d1752f0b07118377ac557`, base
  `aa8b4519cc0b1e6fa5f430befd9c606e8b5fc31b` (`origin/main`; the local `main`
  ref is older).
- **Mode:** Claude mode, fresh-context review of the local diff
  (`git diff --name-only aa8b451..1abf83e`; no pull request).
- **Files:** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `scenes/main.tscn`, `scripts/autoplay.gd`, `scripts/autoplay.gd.uid`,
  `scripts/boar_controller.gd`, `scripts/instruction_panel.gd`,
  `tools/gates.sh`, `tools/test_courtship.gd`, `tools/test_demo.gd`,
  `tools/test_demo.gd.uid`.
- **Reviewer:** Claude Code, model id withheld (session rule).

## What was run

All runs on fresh copies of the revision with the boar files, Godot 4.7.2 on
Linux, one at a time.

- `bash tools/gates.sh`: PASS, 1 warning line.
- `test_demo` on seeds 1–24: all pass, piglets at 149–164 s.
- Demo started with P from 32 spots 20 and 40 m out: piglets born every time,
  147–178 s, the sow never wary.
- Demo started as a couple from 8 spots 38 m out, and after an attack that
  made the sow wary from 8 sides: piglets born in all 16.
- Web export, headless Chromium: `?demo` starts the demo with its banner, W
  gives the boar back, P starts it on the plain address. The only page error
  in both was the pointer-lock request without a user gesture.
- Breaks of `scripts/autoplay.gd`, against `tools/test_demo.gd`:

  | break | result |
  |---|---|
  | the demo never grunts | red (5 checks) |
  | `stop()` leaves the boar running (`auto_run = true`) and keeps the demo's view | **PASS** |
  | pad Start does not toggle | **PASS** |
  | `FAMILY_TIME` is 0: no walk with the family | **PASS** |
  | `-- --demo` / `?demo` never checked | **PASS** |

## Findings

1. **non-blocking** — `tools/test_demo.gd:80-83`: "another key gives the boar
   back" checks `playing`, the banner and `auto_direction` only. A `stop()`
   that leaves the player's boar running for good passes. Assert `auto_run` and
   `auto_rest` false and the view restored, or that the boar walks under
   `move_forward`.
2. **non-blocking** — `tools/test_demo.gd`: pad Start, P as a stop, a pad
   button as a stop, `-- --demo` / `?demo`, and the family walk before the
   restart are not checked (breaks above), though `ROADMAP.md` (F-6 scope) and
   `README.md` ("Demo") claim each. The gates-table row does not claim them.
3. **non-blocking** — `CLAUDE.md`, gates table: there is no record that the new
   demo test was made to fail (`PRINCIPLES.md`, discipline 3), as there is for
   the other tests, and the commit message has none either. This review's red
   break above can be cited; the builder should record their own.
4. **non-blocking** — `scripts/autoplay.gd:106-118`: only keys and pad buttons
   end the demo. Pushing the left stick, holding RT or clicking leaves it
   playing (stick and click reproduced), and `auto_direction` overrides the
   stick, while the banner says "Press any key to play". This matches "any
   other key or button" for sticks, but a pad player who pushes the stick is
   ignored; a mouse click is a button the text does not except.
5. **non-blocking** — `scripts/autoplay.gd:204-209`: a player who has their own
   piglets and presses P (or leaves the demo on) loses that game to the reload
   after 60 s. "then over again" covers the demo's own run; say so in the
   README or restart only a game the demo began.
6. **non-blocking** — `CLAUDE.md`, demo row: "seeds 1–8 pass, with the piglets
   at 152–165 s"; here seeds 1–8 gave 151–162 s.

No blocking finding remains.
