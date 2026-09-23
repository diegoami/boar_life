# Review 002 — README encoding, implementation, round 03

- **Revision:** `2a44763f349ef7f0e0f647107c0eac4ba3dac7bc` (pull request #2,
  `fix-readme-encoding` → `main`).
  - `cb93ca9` records the round-02 review.
  - `2a44763` answers round-02 findings 5, 6 and 7.
- **File list (5):** `CLAUDE.md`, `README.md`,
  `reviews/002-readme-encoding-impl-01.md`,
  `reviews/002-readme-encoding-impl-02.md`, `tools/gates.sh`.
- **How obtained:**
  - `gh pr view 2 --json headRefOid,files,body` gave head `2a44763…`, the five
    files above, and the body.
  - After `git fetch`, `git rev-parse fix-readme-encoding`, `HEAD` and
    `origin/fix-readme-encoding` all gave `2a44763…`.
  - `git diff --name-only $(git merge-base main fix-readme-encoding)..fix-readme-encoding`
    gave the same five files.

  Target proven. The working tree was clean and was not switched.
  `reviews/002-readme-encoding-impl-02.md` at `cb93ca9` matches the file
  written in round 02.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session that had not seen the implementation. It continues the round-01/02
  reviewer session, as `PRINCIPLES.md` allows for a re-review, and it re-read
  the current revision.
- **Mode:** Claude.

## What was checked

- **Re-read.**
  - `git diff 3abdc69..2a44763 -- CLAUDE.md tools/gates.sh`.
  - `tools/gates.sh:1-64` in full.
  - The `CLAUDE.md` smoke row (`CLAUDE.md:83`) and the note
    (`CLAUDE.md:88-95`).
- **The gate on the head, in the checkout.** `bash tools/gates.sh` printed
  `gates: PASS — import clean, 300 frames without errors (0 warning line(s))`,
  exit 0.
- **CI.** `gh pr checks 2` shows `smoke` passed. Run 35915761959 ran on head
  `2a44763`, event `pull_request`, with conclusion `success`.
- **Linux, reproduced.** I used WSL Ubuntu 24.04.1: a `git clone` of the
  repository checked out at `2a44763`, with `GODOT=/bin/false`, so a clean
  encoding check ends at the fake Godot.

  | case | result |
  |---|---|
  | clean clone, which takes the git path at `tools/gates.sh:43-44` | passes the canary and the encoding check, then `godot --import exited 1` (expected) |
  | untracked UTF-16 `untracked_note.md` | `untracked_note.md` / `gates: FAIL — text file(s) not UTF-8` |
  | UTF-16 file in the ignored `/android/` | passes the encoding check, then fake Godot |
  | tracked `README.md` set back to UTF-16 | `README.md` / `gates: FAIL — text file(s) not UTF-8` |
  | `iconv` truly absent from `PATH` (a symlink dir with bash, grep, git, awk, … only) | `gates: FAIL — the encoding check cannot run here (it needs grep -P and iconv)` |
  | copy without `.git`, which takes the `find` fallback at `tools/gates.sh:46-47` | passes the encoding check, then fake Godot |
  | the same copy with `.gitattributes` emptied of `binary` lines | `./assets/wild_boar/wild_boar.glb` / `gates: FAIL — text file(s) not UTF-8`, so the binary patterns really come from `.gitattributes` (`tools/gates.sh:49`) |

  Together with the green CI run, this shows that the git file list and the
  `.gitattributes` parsing work on Ubuntu.
- **The real checkout (Windows, Git Bash).** I made each file, ran the gate,
  and removed the file straight away. `git status --short` was empty
  afterwards.

  | case | result |
  |---|---|
  | untracked UTF-16 `untracked_note.md` (`?? untracked_note.md`) | `untracked_note.md` / `gates: FAIL — text file(s) not UTF-8` |
  | UTF-16 `android/note.md` (`!! android/`, ignored), fake Godot | the encoding check passes; `gates: FAIL — godot --import exited 1` |
  | the same ignored file, real Godot | `gates: PASS — import clean, 300 frames without errors (0 warning line(s))` |

- **Canary, in the checkout (Windows).**

  | case | result |
  |---|---|
  | shim `iconv` exiting 127, first on `PATH` (POSIX path) | `gates: FAIL — the encoding check cannot run here (it needs grep -P and iconv)`, exit 1 |
  | shim `grep` rejecting `-P` | the same canary FAIL, exit 1 |

  One attempt on Windows used a `PATH` of copied binaries with no `iconv`. It
  failed for unrelated reasons: the MSYS DLLs are not on that `PATH`. I
  discarded it and took the "truly absent" case on Linux instead (above).

## Open findings from round 02

5. **Resolved.** `gh pr view 2 --json body` (updated 2026-09-23T20:24:49Z) is
   the README-encoding description again.
   - Its made-to-fail table lists every break from rounds 01 and 02, and adds
     the missing-`iconv` canary and the ignored-vs-untracked checkout cases
     that `CLAUDE.md:91-95` now cites.
   - A closing note records the overwrite and its cause.
   - `git grep -il nunavut 2a44763` finds only
     `reviews/002-readme-encoding-impl-02.md`, which quotes one sentence of the
     overwritten body as evidence for finding 5. The other project's text
     itself is in no tracked file.
6. **Resolved.** The canary now also requires that a clean UTF-8 file is
   *not* flagged: `tools/gates.sh:34-35` compares the output to exactly the
   NUL and Latin-1 files.
   - A missing `iconv` now fails with the canary's own message, which I
     reproduced with an exit-127 shim on Windows and with `iconv` truly off
     `PATH` on Linux. It no longer lists every file.
   - The comment at `tools/gates.sh:29-31` says this correctly.
7. **Resolved.** The file list comes from git
   (`git ls-files -z --cached --others --exclude-standard`,
   `tools/gates.sh:44`) and the binary patterns from `.gitattributes`
   (`tools/gates.sh:49`), so the script no longer keeps its own copy.
   - An ignored `/android/` file no longer fails the local gate, while an
     untracked, non-ignored file still does. I reproduced both in the real
     checkout and on Linux.
   - Outside a checkout it falls back to `find`, and `CLAUDE.md:83` states
     both paths.

## New findings

8. **non-blocking** — `tools/gates.sh:49,55` reads `.gitattributes` more
   narrowly than git does:
   - only the top-level `.gitattributes`;
   - only lines whose *first* attribute is `binary` (`$2 == "binary"`), so
     `*.bin -diff binary` or an LFS line such as
     `*.psd filter=lfs diff=lfs merge=lfs -text` is not honoured;
   - patterns are matched against the basename, so a pattern with a path,
     such as `assets/raw/** binary`, never matches.

   All six current lines are `*.<ext> binary`, so nothing is wrong today, and
   a miss fails loudly (red), never silently. This point comes from reading
   the code, not from a run. If that ever bites, use git's own answer in the
   git branch, e.g.
   `git -C "$PROJECT" check-attr -z --stdin binary` over the `ls-files`
   output, keeping the awk reading for the no-git fallback. The `CLAUDE.md:83`
   phrase "the patterns `.gitattributes` marks `binary`" is accurate for the
   file as it stands.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `d842f86` (merge of pull request #2 at `7067420`), merged
by the owner's instruction, 2026-09-23.

| done-when (the defect path, `PRINCIPLES.md`) | evidence |
|---|---|
| the defect is fixed | `README.md` on `main` is UTF-8, text unchanged (confirmed byte for byte in round 01) |
| the assertion that would have caught it lands in the same change | `tools/gates.sh`'s encoding check, made to fail first on the UTF-16 `README.md`; the failure table is in the pull request description |
| the gates are green | `bash tools/gates.sh` on `main` after the merge: `gates: PASS — import clean, 300 frames without errors (0 warning line(s))`; `smoke` passed on `7067420`: actions run 35916059864 |
| no blocking finding remains | round 03, above |

— Claude Opus 5.5 (claude-opus-5-5), implementer
