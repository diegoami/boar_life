# Review 002 — README encoding, implementation, round 02

- **Revision:** `3abdc6969b1f951c20d44227b4518816eabff065` (pull request #2,
  `fix-readme-encoding` → `main`).
  - `6782441` records the round-01 review.
  - `3abdc69` answers round-01 findings 1–4.
- **File list (4):** `CLAUDE.md`, `README.md`,
  `reviews/002-readme-encoding-impl-01.md`, `tools/gates.sh`.
- **How obtained:**
  - `gh pr view 2 --json headRefOid,files` gave head `3abdc69…` and the four
    files above.
  - After `git fetch`, `git rev-parse fix-readme-encoding`, `HEAD` and
    `origin/fix-readme-encoding` all gave `3abdc69…`.
  - `git diff --name-only $(git merge-base main fix-readme-encoding)..fix-readme-encoding`
    gave the same four files.

  Target proven. The working tree was clean and was not switched.
  `reviews/002-readme-encoding-impl-01.md` matches the file written in
  round 01.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session that had not seen the implementation. It continues the round-01
  reviewer session, as `PRINCIPLES.md` allows for a re-review, and it re-read
  the current revision.
- **Mode:** Claude.

## What was checked

- **Re-read.**
  - `git diff 1da3515..3abdc69 -- CLAUDE.md tools/gates.sh`.
  - All of `tools/gates.sh`.
  - The `CLAUDE.md` gates table and note (`CLAUDE.md:83`, `CLAUDE.md:88-95`).
- **The gate on the head.** `bash tools/gates.sh` printed
  `gates: PASS — import clean, 300 frames without errors (0 warning line(s))`,
  exit 0.
- **CI.** `gh pr checks 2` shows `smoke` passed. Run 35915214819 ran on head
  `3abdc69`, event `pull_request`, and its log shows the PASS line.
  - The canary's own FAIL line would have stopped the gate first, so the canary
    passed on `ubuntu-latest`. That shows `grep -P` and `iconv` exist there and
    detect both faults.
- **Linux, reproduced.** I used WSL Ubuntu 24.04.1 (bash 5.2.21, glibc iconv
  2.39, GNU grep 3.11), with a copy of the head and `GODOT=/bin/false`.

  | case | result |
  |---|---|
  | clean copy | passes the canary and the encoding check, then fails at the fake Godot (as expected) |
  | `main`'s UTF-16 README | `./README.md` / `gates: FAIL — text file(s) not UTF-8` |
  | a Latin-1 README | the same FAIL |

- **Breaks, reproduced.** I ran `PROJECT=<copy> bash tools/gates.sh` on a fresh
  copy of the head in the scratch directory (`review2_r2copy`).

  | case | result |
  |---|---|
  | control | PASS, exit 0 |
  | `main`'s UTF-16LE `README.md` | `./README.md` / `gates: FAIL — text file(s) not UTF-8`, exit 1 |
  | Latin-1 `README.md` (`ISO-8859 text`) | FAIL, and it names `./README.md`, exit 1 |
  | UTF-16LE `.gitignore` | FAIL, and it names `./.gitignore`, exit 1 |
  | UTF-16LE `icon.svg` | FAIL on the encoding check (no longer only via Godot), exit 1 |
  | UTF-16 with a BOM, `design/my notes.md` | FAIL, and it names the file with the space in its name, exit 1 |
  | Latin-1 `scripts/latin one.gd` | FAIL, and it names it, exit 1 |
  | NUL-bearing `.cfg` planted in `.godot/` | PASS (pruned), exit 0 |
  | shim `grep` that rejects `-P`, first on `PATH` (POSIX path), clean copy | `gates: FAIL — the encoding check cannot run here (it needs grep -P and iconv)`, exit 1 |
  | the same shim, UTF-16 README | the same canary FAIL, exit 1 |
  | shim `iconv` that accepts everything | the canary FAIL, exit 1 |
  | shim `iconv` that is missing (exit 127) | red, but by a different route (finding 6) |

- **The pull request body.** `gh pr view 2 --json body` now holds text about a
  different project: a "Nunavut" label, `data/scripts/spine.ts` and
  `npm run build-map-spines`. `userContentEdits` shows that the README-encoding
  body with the made-to-fail output was replaced at 2026-09-23T20:19:54Z
  (finding 5).

## Round-01 findings

1. **Resolved.** `CLAUDE.md:83` now reads "every file but the binary types
   `.gitattributes` names is valid UTF-8 (`iconv`) with no NUL byte
   (`grep -P`)". `tools/gates.sh:22` adds `iconv -f UTF-8 -t UTF-8`, and I
   reproduced a Latin-1 README going red on Windows and on Linux. The row now
   matches the check, with one qualification in finding 7.
2. **Resolved.** `tools/gates.sh:37-40` scans every file except `*.glb`,
   `*.fbx`, `*.png`, `*.jpg`, `*.wav` and `*.ogg`, the six binary types that
   `.gitattributes` names today. I reproduced a UTF-16 `.gitignore` and a UTF-16
   `icon.svg` going red on the encoding check. The binary assets and `.godot/`
   do not give false positives.
3. **Resolved.** The canary at `tools/gates.sh:28-35` requires both a NUL file
   and a Latin-1 file to be flagged before a clean result counts. With a `grep`
   that rejects `-P` on `PATH`, the gate now fails loudly
   (`the encoding check cannot run here`) instead of passing. A lenient `iconv`
   is caught too. The missing-`iconv` case is red but for the wrong stated
   reason (finding 6).
4. **Resolved.** `tools/gates.sh:2-4` now says "check every text file is UTF-8"
   first, and adds "a bad encoding" to the failure causes.

## New findings

5. **blocking** — `CLAUDE.md:91-95` says the UTF-8 check "went red on the
   UTF-16 `README.md` …, on a Latin-1 `README.md` and on a UTF-16 `.gitignore`,
   and its canary went red under a `grep` without `-P` (… the output is in the
   README-encoding pull request)".
   - The pull request no longer holds that output. Its body was overwritten at
     20:19:54Z with an unrelated project's description, starting
     "**Bug (product owner, 2026-09-23):** "Nunavut for some reason does not
     appear"". It has no comments.
   - The round-01 made-to-fail output survives only in GitHub's edit history,
     and the new breaks this note claims were never recorded where it points.
   - Discipline 3 needs that evidence, and the note cites it as the evidence.
     A reader of the PR today sees a description of a different change.
   - I reproduced every claimed break myself (above), so the gate itself is
     sound. What fails is the record.
   - **Fix:** restore the README-encoding body with the round-01 and round-02
     made-to-fail output: UTF-16 README, Latin-1 README, UTF-16 `.gitignore`,
     and the canary under a `grep` without `-P`. Or record that output in a
     file in the change and point `CLAUDE.md:94-95` at it. Also check whether
     the Nunavut text was meant for another repository's PR and did not reach
     it.
6. **non-blocking** — `tools/gates.sh:22,32`: the canary has no clean control,
   so a missing `iconv` gets past it.
   - `! iconv …` is true when `iconv` is absent (exit 127), so every file is
     flagged. The canary sees 2 of 2 and passes.
   - The gate then lists every scanned file under "text file(s) not UTF-8". I
     reproduced this with a shim `iconv` that exits 127: `./tools/gates.sh`,
     `./verification/README.md`, … / `gates: FAIL — text file(s) not UTF-8`.
   - It stays red, not a false green, but the message sends the reader after
     the wrong fault.
   - **Fix:** add a clean UTF-8 file to the canary and require that it is not
     flagged, i.e. exactly the two bad files and not the good one.
7. **non-blocking** — `tools/gates.sh:37-40` and `CLAUDE.md:83` are two
   sources for one fact.
   - The row says the scan skips "the binary types `.gitattributes` names", but
     the script hard-codes a copy of that list. Adding, say, `*.ttf`, `*.res`
     or `*.jar` as binary in `.gitattributes` alone turns the gate red with a
     misleading "not UTF-8".
   - `find` also scans untracked and ignored files, not only tracked ones.
     `/android/` is ignored (`.gitignore:3`), and a local Android build
     template there would turn the local gate red while CI stays green.
   - **Fix, either of:**
     - Derive the set from git, e.g. `git ls-files -z` filtered by
       `git check-attr binary`, with the `find` fallback for a copy without
       `.git`.
     - Leave the script as it is and reword the row to "except `*.glb`,
       `*.fbx`, `*.png`, `*.jpg`, `*.wav`, `*.ogg` (keep in step with
       `.gitattributes`); `.godot/` and `.git/` are skipped".

— Claude Opus 5.5 (claude-opus-5-5), reviewer
One blocking finding remains (5: the pull request no longer holds the made-to-fail output that `CLAUDE.md:91-95` cites).
