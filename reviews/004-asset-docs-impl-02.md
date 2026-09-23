# Review 004 — asset docs, implementation, round 02

- **Revision:** `a6316131a07216d636b548832bbb6f8a22e6e856`. This is the head of pull request #4 (`gh pr view 4 --json headRefOid`), and it equals local `git rev-parse HEAD` on `docs/asset-pipeline`.
- **Files checked:** `CLAUDE.md`, `README.md`, `ROADMAP.md`, `docs/assets/sourcing.md`, `docs/assets/unity-to-godot.md`, `reviews/004-asset-docs-impl-01.md`. This is the pull request's file list (`gh pr view 4 --json files`), and it equals `git diff --name-only $(git merge-base main HEAD)..HEAD`. I read the fixes as `git diff 6ee1f79..a631613`.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This continues the round-01 fresh-context reviewer session (`PRINCIPLES.md`, Reviewer sessions), re-reading the current revision.
- **Mode:** Claude.

## What was re-checked

- **§2.2.1(a), §2.2.2, §2.3.2, §2.2.1.1(d).** I compared each against the text of `unity.com/legal/as-terms` fetched 2026-09-24.
  - The §2.2.1(a) quote at `sourcing.md:31-37` is verbatim. The only "…" stands for the `("Licensed Product")` definition.
  - The §2.3.2 quote at `sourcing.md:49-51` is verbatim, apart from an elided `(collectively, "Extension Asset")`.
  - §2.2.2 says "to the extent Restricted Asset Terms are different from this EULA, the Restricted Asset Terms will control", so "those win" is supported.
- **Fab.** I reached `https://www.fab.com/eula?lang=en` with curl on 2026-09-24. It contains "Use the assets with any compatible tools (usage is not limited to Unreal Engine)", "Share the asset (directly, via a private repository or in the Project) with your collaborators", and "You may not: Resell or redistribute the asset for free on a standalone basis". So the quote at `sourcing.md:23` is verbatim and on the linked page.
- **Sketchfab Store licence.** Its terms forbid making the material available "as a stand-alone file", which supports `sourcing.md:64` grouping it with the Unity Asset Store and Fab.
- **Package files.** `Animations/` holds `Boar.controller`, `Boar 1.controller` and `Mesh.controller`. `Scripts/` holds `AnimationScript.cs` (number keys fire Animator triggers), `CAMERACON.cs` and `RotateObject.cs`. `Documentation/` holds `Animations and Camera controller.pdf`. This matches `unity-to-godot.md:22,25`.
- **FBX lengths.** From my round-01 scratch import: the largest gap to the table is StunOut, 0.6006 s against 0.63 s. That is 0.03 s at the table's precision, so `unity-to-godot.md:62` holds.
- **Anchor.** `README.md`'s anchor `#the-unity-asset-store-eula` matches the heading `## The Unity Asset Store EULA`.
- **Gates.**
  - `bash tools/gates.sh` on a631613: `gates: PASS — import clean, scripts parse, 300 frames and the discovery test without errors (0 warning line(s))`.
  - `gh pr checks 4`: `smoke pass` (run 35932065638, head `a631613`, `check` success), `GitGuardian Security Checks pass`.
- **Never-read-or-echo rule.** The changed text has no absolute path.

## Round-01 findings

1. **Resolved.** `sourcing.md:31-47` quotes §2.2.1(a) in full, including both conditions. It calls use in other engines "an inference from silence, not a grant", and excludes §2.2.2 Restricted Assets and Unity's own packages.
2. **Resolved.** `README.md:53` records the listing's "License type: Extension Asset" and the §2.3.2 question as open. `sourcing.md:48-55` records it too. See new finding 10 for a misstatement inside that paragraph.
3. **Resolved.** `CLAUDE.md:113-116` now calls the licence reading "the builder's reading, not a decision" and points to `sourcing.md`. No licence reading is filed as decided.
4. **Resolved.** `sourcing.md:23` cites the Fab Standard License page, quotes it verbatim, and warns that not every product uses the Standard License.
5. **Resolved.** `unity-to-godot.md:62`: "within 0.03 s (`StunOut` is 0.60 s)".
6. **Resolved.** `unity-to-godot.md:114`: "sets the loop mode in `_ready()`, when the scene starts".
7. **Resolved.** `sourcing.md:22` now presents the 3DRT boar as a paid Sketchfab Store model at about US$19. See non-blocking finding 12.
8. **Resolved.** `unity-to-godot.md:22,25` list the extra controllers, scripts, demo and documentation.
9. **Resolved.** `sourcing.md:63-66` scopes the private-repository rule to licences that forbid sharing raw files. It says `CLAUDE.md` records the rule for the boar, and presents extending it as the builder's rule.

## New findings

10. **blocking.** `docs/assets/sourcing.md:53-55` misstates the clause it quotes.
    - The doc says: "If the 2-computer limit applies to it, it counts the owner's machine and every machine that installs the repository, including CI runners."
    - §2.3.2 continues right after the quoted sentence: "As an exception, build farm servers and virtual machine instances used only for running, testing, or building projects with Extension Assets do not require separate seat license(s) or constitute use on more than 2 different computers."
    - The GitHub Actions runner that runs the smoke gate is such a VM, so it does not count.
    - The owner decides this open question from this paragraph, and could turn off CI or buy seats because of it.
    - Fix: drop "including CI runners", and add that build and CI machines are exempt under §2.3.2.
11. **non-blocking.** `docs/assets/sourcing.md:44-46` gives only half of where to look for a Restricted designation.
    - The doc says: "an asset designated 'Restricted' in its accompanying materials … Read the package for such a designation." That follows §2.2.2's wording.
    - But the store also shows a listing's licence type, as it shows "Extension Asset" for the boar. The checklist should say to read the listing's **License type** before buying as well as the package, so a Restricted asset is caught before download.
12. **non-blocking.** `docs/assets/sourcing.md:22` counts the 3DRT boar's animations differently from Sketchfab's own data.
    - The doc says "18 animations". That count comes from the model's description.
    - Sketchfab's API reports `animationCount: 1` for it, so the 18 are probably frame ranges in one take, which would have to be split in Godot's import.
    - Checklist item 4 ("checked in Godot's import, not on the store page") already guards against this. Say "18 animations listed" or note the single take.
13. **non-blocking.** `docs/assets/sourcing.md:23` says "Fab Standard License on most listings". No source I read supports "most". Fab's documentation only says some products carry the legacy UE Marketplace License. "On Standard listings" would say only what is known.

## Notes outside the file list

The pull request body is a durable record (`PRINCIPLES.md`, habits), but it is not a file in the change, so this note is not a numbered finding.

- Its Files table still says `CLAUDE.md` has "the EULA's §2.2.1 under decided-not-to-reopen", which the fix for finding 3 removed.
- Its "What was checked" paragraph still says "the same lengths" (finding 5).
- Its claim that "A rendered frame shows the brown texture" was not reproduced here. The texture was extracted, and its mean colour is (170,155,147).

The builder should bring the body up to date with the fixes.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
One blocking finding remains: 10.
