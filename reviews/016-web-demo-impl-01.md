# Implementation review 016-web-demo, round 01

- **Revision:** `834102b9fda26eb2cdc7e69900fc7ded918284ab`, merge base
  `aa58f425d476710b6af93b7e1c972f2a3c120dcd`.
- **Files** (local diff from the merge base; there is no pull request):
  `.github/workflows/pages.yml`, `CLAUDE.md`, `PLAN.md`, `README.md`,
  `ROADMAP.md`, `export_presets.cfg`.
- **Reviewer:** Claude (model id withheld by a session rule on pushed files), a fresh-context
  session. **Mode:** Claude.

## Findings

1. **blocking** — `.github/workflows/pages.yml:48-49`: a failed Godot run does
   not fail the step. A `run:` step with no `shell:` uses `bash -e {0}`, without
   `pipefail`, so `"$GODOT" … 2>&1 | tee export.log` exits with `tee`'s status.
   Reproduced with the step's script taken from the YAML and a stub `GODOT`
   that writes the three files and exits 139: `bash -e` exits **0**,
   `bash --noprofile --norc -eo pipefail` exits 139. A crash that prints no
   `ERROR:` line and leaves non-empty files would be published. The `web` row
   added to `CLAUDE.md` ("red on a non-zero exit") is therefore false. Fix: set
   `shell: bash` on the step, or `set -o pipefail`.

2. **blocking (owner decision needed)** — the change publishes the Unity Asset
   Store boar on a public site, and no decision about that is recorded. The F-5
   block in `ROADMAP.md` and the new `README.md` section do not mention the
   licence. The GitHub API also reports `diegoami/boar_life` as
   `"visibility":"public"` today, while `README.md`'s Assets row says "raw
   files may not be shared, so this repository is private", and `CLAUDE.md`
   says "do not make it public while EULA assets are tracked". `wild_boar.glb`
   and its texture are tracked, so the raw files are downloadable now. That
   exposure predates this change and needs the owner's attention whatever
   happens to the web demo.
   - A free Asset Store model is still under the Asset Store EULA, and
     converting it to Godot does not change that.
   - The web build itself holds the imported `.scn` and `.ctex` forms; a search
     of `index.pck` found no `glTF` or PNG signature. By
     `docs/assets/sourcing.md`'s reading of §2.2.1, embedding the asset in a
     product is what the licence allows. That is the builder's reading, not
     legal advice.
   - To record: whether to publish the demo, and how the repository's
     visibility is put right (make it private, which may rule out Pages on a
     free plan, or move the raw assets out, history included). Recommended
     default: make the repository private now, then decide on the demo.

3. **non-blocking** — `.github/workflows/pages.yml:3-16`: there is no
   `concurrency` group, so two quick pushes to `main` can run their deploys at
   once. GitHub's Pages starter uses `group: pages` with
   `cancel-in-progress: false`; put it on the `deploy` job so that pull-request
   builds do not queue.

4. **non-blocking** — newer major tags exist for `upload-pages-artifact` (`v5`)
   and `deploy-pages` (`v5`). The `v4` tags used here exist. I did not compare
   the majors.

## What was checked

All with Godot 4.7.2, one run at a time, on fresh `git archive` copies.

- **Preset:** with a fresh `HOME` holding only `web_nothreads_release.zip` and
  `version.txt`, `--import` and `--export-release Web` both exit 0 with no error
  or warning line, and write `index.html`, `index.wasm` (39.5 MB) and
  `index.pck` (3.4 MB). Nothing from `tools/`, `docs/` or `reviews/` showed in
  the pack's paths. The preset holds no credential.
- **Error detection:** the logs carry ANSI colour codes on progress lines, but
  the error lines start plain, so the anchored `grep` matched them. A parse
  error in `fox.gd` and a deleted boar GLB each made the step exit 1.
- **Read, not run:** the template directory name (`4.7.2.stable`), the
  checksum pipeline (a `grep` with no match makes `sha512sum -c -` fail),
  `permissions`, the event conditions and the `github-pages` environment. I
  found no further defect in them.
- **Browser:** headless Chrome with SwiftShader loaded the build over a local
  server in the Compatibility renderer. The game drew, and holding W walked the
  boar forward. Chrome logged one uncaught `WrongDocumentError` promise
  rejection, probably from the mouse capture in `main_world.gd`'s `_ready`
  without a click; I did not confirm the source. The sow and piglet coats,
  mouse capture by click, and a gamepad were not checked.
- **Smoke gate:** `bash tools/gates.sh` on a copy of the revision: PASS, 0
  warning lines.
- **Not checked:** the workflow on GitHub and the deploy (nothing is pushed).
  The API reports `has_pages: false`, so the first `main` deploy fails until
  Pages is turned on, as `README.md` says. The owner's play, part of F-5's
  done-when, is still open.

— Claude (model id withheld), reviewer
Blocking findings remain: 1 and 2.
