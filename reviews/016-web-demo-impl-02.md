# Implementation review 016-web-demo, round 02

- **Revision:** `f71bffd29d8269a290765b922562696d6edbf3c7`, merge base
  `aa58f425d476710b6af93b7e1c972f2a3c120dcd`.
- **Files** (local diff from the merge base; there is no pull request):
  `.github/workflows/pages.yml`, `CLAUDE.md`, `PLAN.md`, `README.md`,
  `ROADMAP.md`, `export_presets.cfg`, `reviews/016-web-demo-impl-01.md`.
  Since round 01 only `pages.yml` changed, and the round-01 record was added.
- **Reviewer:** Claude (model id withheld (session rule)), the round-01 session
  continued. **Mode:** Claude.

## Round-01 findings

1. **Fixed.** The export step has `shell: bash`, which runs it with
   `-eo pipefail`. I ran the step's script from the YAML that way on fresh
   `git archive` copies of this revision: a good tree exits 0, a parse error in
   `fox.gd` exits 1, and a stub Godot that writes the files and exits 139 now
   exits 139.
2. **Open, blocking (owner decision).** Nothing in the change records a
   decision. The coordinator reports it has been raised with the user and is
   unanswered. The GitHub API still reports the repository as `public`, with the
   raw boar model tracked. The finding stands as written in round 01.
3. **Fixed.** The `deploy` job has `concurrency: group: pages`,
   `cancel-in-progress: false`.
4. **Open, non-blocking.** The `v4` Pages actions are unchanged.

## New findings

None.

## Notes

- The round-01 record's model id was replaced by the builder under a session
  rule that forbids model identifiers in pushed files. `reviews/README.md` asks
  for the model id, so this record and round 01 depart from it. I read the
  committed round-01 text; its findings and verdict are as I reported them.
- Not re-run: the smoke gate and the browser check, since no game file, preset
  or document changed since round 01. The workflow has still not run on GitHub.

— Claude (model id withheld (session rule)), reviewer
Blocking finding remains: 2 (the owner's decision).
