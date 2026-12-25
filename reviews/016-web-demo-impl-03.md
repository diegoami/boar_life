# Implementation review 016-web-demo, round 03

- **Revision:** `e5fca598a72ffcb8c69a99fa0d5d9f4ab6e4a514`, merge base
  `aa58f425d476710b6af93b7e1c972f2a3c120dcd`.
- **Files** (local diff from the merge base; there is no pull request):
  `.github/workflows/check.yml`, `.github/workflows/pages.yml`, `.gitignore`,
  `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `assets/wild_boar/wild_boar.glb` and `wild_boar_TextureBoar.png` (removed),
  `export_presets.cfg`, `reviews/016-web-demo-impl-01.md` and `-02.md`,
  `tools/fetch_assets.sh`, `tools/private_assets.sha256`.
- **Reviewer:** Claude (model id withheld (session rule)), a fresh-context
  session. **Mode:** Claude.

## Findings

1. **blocking (owner decision; round 01, finding 2, partly answered)**: the
   repository is still public (GitHub API, today), and `README.md` itself says
   "Commits from before the move still hold them". `main` tracks the files until
   this lands, and its history does after. `CLAUDE.md`'s "Decided" paragraph
   still says "the repository is private because the boar …", which is false,
   and `ROADMAP.md:133` and `docs/assets/sourcing.md:93` say it stays private.
   No decision is recorded on the history, the visibility, or publishing the
   demo. The only one recorded is "owner decision, 2026-12-24; rclone", with no
   recommended default or reason. To close: record the owner's decision (make
   the repository private, rewrite history, or accept the exposure) and correct
   that paragraph.

2. **non-blocking** — `CLAUDE.md` conventions ("Every run on a copy …
   `git archive <revision>`"): such a copy, or a new worktree, no longer holds
   the boar. Reproduced: on a `git archive` copy the main scene prints `ERROR:`
   lines and exits 1. The rule should say to run `tools/fetch_assets.sh` in the
   copy. The `CI` and `web` gate rows also omit that both now need the R2
   secrets.

3. **non-blocking** — `README.md`, "The boar files": it says "After a clone",
   but an existing clone needs the fetch too. Reproduced: a fast-forward from
   `aa58f42` deletes both files from the working tree (the `.import` files
   stay). Checking out an older commit and coming back deletes them again. With
   a warm `.godot/`, the game still ran without an error line right after the
   pull, so the loss can go unnoticed until the cache is rebuilt. Fetching
   restores a clean tree. Set up the `r2` remote, then run the script after
   pulling.

4. **non-blocking** — `tools/fetch_assets.sh:17-19`: any file that does not
   match the list is overwritten from the bucket, including a fresh local
   re-export not yet uploaded. Reproduced with a changed GLB. Also,
   `README.md` step 3 uploads over the same object names, so older revisions of
   the list can no longer be fetched, and `main`'s builds go red between the
   upload and the merge of the new hashes.

5. **non-blocking** — both workflows: a pull request from a fork, or from
   Dependabot, gets no secrets, so the fetch step fails and both checks are
   red. With empty keys rclone was still retrying after 100 s. Nothing leaks.
   A condition or a clear early message would say why.

## What was checked

Godot 4.7.2, one run at a time, on copies under the scratchpad.

- **Script:** with a local directory as `BOAR_REMOTE` (built from the base
  commit's blobs) it fetches and verifies; without an `r2` remote it exits 1
  with rclone's reason. The blobs' SHA-256 sums equal
  `tools/private_assets.sha256`. The real bucket was not reached.
- **Smoke gate:** `git archive` of the revision, fetch, `bash tools/gates.sh`:
  PASS, 0 warning lines.
- **Secrets (read, not run):** the triggers are `pull_request`, not
  `pull_request_target`; the keys are in the fetch step's `env` only, and no
  step prints them. Same-repository branches can read them, as for any Actions
  secret. The files are removed from no runner, but the only artifact is the
  web export, uploaded on non-pull-request runs; deploy is limited to `main`.
- **Not checked:** the workflows on GitHub, the three secrets, the bucket and
  its token scopes, and the deploy. The API reports `has_pages: false`.

This is the third round and it does not end clean, so by `PRINCIPLES.md` it
goes to the owner.

— Claude (model id withheld (session rule)), reviewer
Blocking finding remains: 1 (the owner's decision).
