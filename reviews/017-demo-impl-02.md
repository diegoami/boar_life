# Review 017 — the self-playing demo (F-6), round 02

- **Revision:** `ad0959c733a98816eb8bf5842662859f1fd89bab`, base
  `aa8b4519cc0b1e6fa5f430befd9c606e8b5fc31b`.
- **Mode:** Claude mode; the round 01 reviewer session, continued. Local diff;
  no pull request.
- **Files:** the change's files of round 01 and
  `reviews/017-demo-impl-01.md` (`git diff --name-only aa8b451..ad0959c`). Since
  round 01: `CLAUDE.md`, `README.md`, `scripts/autoplay.gd`,
  `tools/test_demo.gd` and that record.
- **Reviewer:** Claude Code, model id withheld (session rule).

## What was run

On fresh copies with the boar files, one Godot at a time.

- `bash tools/gates.sh`: PASS, no warning line.
- `test_demo` on seeds 1–24: all pass, piglets at 152–163 s.
- Breaks, each red on the check for it: `stop()` not clearing `auto_run` and
  `auto_rest`; `stop()` not restoring the pitch; a stick that does not end the
  demo; a threshold of 0, so that a drifting stick ends it.
- Seed 1 five times: piglets at 161, 155, 165, 155 and 160 s.

## Round 01's findings

- **1, closed:** the test now checks `auto_run`, `auto_rest` and the view.
- **4, closed for sticks and triggers:** a joypad axis past 0.5 ends the demo,
  and `README.md` says so. The stick is tested; the trigger takes the same
  path and is not. Mouse clicks deliberately do not end the demo.
- **6, closed as to the range**; see finding 1 below.
- **3, closed:** the demo row records two breaks it was made to fail on.
- **2 and 5** (non-blocking) are not addressed; they stand.

## Findings

1. **non-blocking** — `CLAUDE.md`, demo row: "a fixed seed and `--fixed-fps 60`
   make it deterministic" is not so. The same seed gave 155–165 s over five
   runs. All runs passed, far inside the 330 s limit; reword the failure model
   (for example, "the timing varies by some 10 s from run to run; the limit is
   about twice the slowest seen").

No blocking finding remains.
