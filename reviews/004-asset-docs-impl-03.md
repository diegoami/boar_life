# Review 004 — asset docs, implementation, round 03

- **Revision:** `0da06c32b0071d534f4e12f3b1136ff8e9d7a6ad`. This is the head of pull request #4 (`gh pr view 4 --json headRefOid`), and it equals local `git rev-parse HEAD` on `docs/asset-pipeline`.
- **Files checked:** `CLAUDE.md`, `README.md`, `ROADMAP.md`, `docs/assets/sourcing.md`, `docs/assets/unity-to-godot.md`, `reviews/004-asset-docs-impl-01.md`, `reviews/004-asset-docs-impl-02.md`. This is the pull request's file list (`gh pr view 4 --json files`), and it equals `git diff --name-only $(git merge-base main HEAD)..HEAD`. I read the fixes as `git diff a631613..0da06c3`.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This continues the fresh-context reviewer session from rounds 01–02, re-reading the current revision.
- **Mode:** Claude.

## What was re-checked

- **The §2.3.2 exception quote** at `docs/assets/sourcing.md:56-59` is word for word. It reads "build farm servers and virtual machine instances used only for running, testing, or building projects with Extension Assets do not require separate seat license(s) or constitute use on more than 2 different computers." I confirmed it against my round-01 copy of `unity.com/legal/as-terms` and a fresh curl of the page today (2026-09-24). Only the leading "As an exception," is dropped.
- **"The same clause exempts CI"** is supported. The smoke gate runs on a GitHub-hosted runner, a VM instance used only to build and test. `README.md:53` says "CI build machines are exempt either way", which states no more than the clause does.
- **Tone of the claims.** The Fab row ("or the listing's own licence") and the Sketchfab row ("may need splitting") are hedged to match their sources: the Sketchfab API gives `animationCount: 1` against a description listing 18. The Restricted-asset line only adds a place to look and claims nothing new.
- **Gates.**
  - `bash tools/gates.sh` on 0da06c3: `gates: PASS — import clean, scripts parse, 300 frames and the discovery test without errors (0 warning line(s))`.
  - `gh pr checks 4`: `smoke pass` (run 35932317753, head `0da06c3`, success), `GitGuardian Security Checks pass`.
- **Never-read-or-echo rule.** The changed lines have no absolute path.

## Open findings from round 02

10. **Resolved.** `sourcing.md:54-61` no longer counts CI. It quotes §2.3.2's build-farm and VM exception word for word. `README.md:53` adds that CI build machines are exempt either way. The question of whether the limit applies stays open, as it should.
11. **Resolved.** `sourcing.md:45-47`: "Before buying, read the listing's **License type**; after downloading, read the package for such a designation."
12. **Resolved.** `sourcing.md:22`: "its description lists 18 animations, but Sketchfab shows a single take, so they may need splitting into clips in Godot".
13. **Resolved.** `sourcing.md:23`: "most listings" is gone. The row now reads "Fab Standard License, or the listing's own licence".

Round-01 findings 1–9 were resolved in round 02, and the round-03 diff does not touch those lines.

## Note outside the file list

The PR body now matches the fixes:
- The `CLAUDE.md` row reads "a pointer to `sourcing.md` as the builder's licence reading, not a decision".
- The lengths claim reads "within 0.03 s (`StunOut` 0.60 s against 0.63 s)".
- The rendered frame is said to be in the implementer's scratch directory.

I did not reproduce that frame. The body now says so openly, and the doc's texture claim rests on the import, which I did reproduce. This is not a finding.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `23bf466` (merge of pull request #4 at `d1abda4`), merged
by the owner's instruction, 2026-09-24.

| aim of the change | evidence |
|---|---|
| the Unity-to-Godot conversion documented, checked against the machine | `docs/assets/unity-to-godot.md`; rounds 01–03 re-checked the versions, sizes, lengths and the direct FBX import |
| how to get more assets, with licence checks | `docs/assets/sourcing.md`; every licence quote checked word for word in rounds 02 and 03 |
| F-2 recorded in the owner's words | `ROADMAP.md`, `requested` |
| the gates are green | `bash tools/gates.sh` on `main` after the merge: `gates: PASS — import clean, scripts parse, 300 frames and the discovery test without errors (0 warning line(s))`; `smoke` passed on `d1abda4`: actions run 35932441342 |

— Claude Opus 5.5 (claude-opus-5-5), implementer
