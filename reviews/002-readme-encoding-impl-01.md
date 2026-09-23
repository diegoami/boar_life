# Review 002 — README encoding, implementation, round 01

- **Revision:** `1da3515b8bb76555d30f8b6c1e9ab04b2d960522` (pull request #2,
  `fix-readme-encoding` → `main`). It is a defect-path change: the landed
  commit `9164608` said the README was rewritten as UTF-8, but it was not.
- **File list (3):** `CLAUDE.md`, `README.md`, `tools/gates.sh`.
- **How obtained:**
  - `gh pr view 2 --json headRefOid,files,baseRefName` gave head `1da3515…`,
    base `main`, and the three files above.
  - `git rev-parse fix-readme-encoding` and `HEAD` both gave `1da3515…`.
  - `git diff --name-only $(git merge-base main fix-readme-encoding)..fix-readme-encoding`
    gave the same three files.

  Target proven. The working tree was clean and was not switched.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session that had not seen the implementation.
- **Mode:** Claude.

## What was checked

- **The defect claim holds.**
  - The message of `9164608` says "Rewrite README as UTF-8 with run
    instructions and asset pipeline".
  - `git show 9164608:README.md | od -c` and the same command on `main` both
    start `#  \0      \0   B  \0   o  \0 …`. That is UTF-16LE with no BOM,
    3582 bytes. Git stores it as binary (`Bin 28 -> 3582 bytes`).
- **The fix holds.**
  - The branch `README.md` is 1795 bytes, `Unicode text, UTF-8 text`, with LF
    line endings (`i/lf w/lf`).
  - In Python, `main`'s blob decoded as `utf-16-le` and encoded as UTF-8 equals
    the branch blob byte for byte (`equal: True`), so the text is unchanged.
    That includes its non-ASCII characters, such as `→`.
  - The working-tree file equals the blob.
- **No other NUL-bearing text file.** `git ls-files -z | xargs -0 grep -laP '\x00'`
  lists only `assets/wild_boar/wild_boar.glb` and
  `assets/wild_boar/wild_boar_TextureBoar.png`, which are binary by
  `.gitattributes`.
- **The gate on the branch.** `bash tools/gates.sh` printed
  `gates: PASS — import clean, 300 frames without errors (0 warning line(s))`,
  exit 0.
- **CI.** `gh pr checks 2` shows `smoke` passed. Run 35914508237 ran on head
  `1da3515`, event `pull_request`, printed the same PASS line, and showed no
  grep error in its log.
- **The made-to-fail claim, reproduced.** I made a scratch copy outside the
  repository and ran `PROJECT=<copy> bash tools/gates.sh` on it.

  | case | result |
  |---|---|
  | copy as-is (control) | PASS, exit 0 |
  | `main`'s UTF-16LE `README.md` put back | `./README.md` / `gates: FAIL — text file(s) not UTF-8 (NUL bytes found)`, exit 1 |
  | UTF-16 with a BOM, in a subdirectory, with a space in the name (`design/my notes.md`) | FAIL, and it names `./design/my notes.md`, exit 1 |
  | UTF-16LE `scenes/main.tscn` | FAIL on the text check, exit 1 |
  | UTF-16BE `.github/workflows/check.yml` (a hidden directory) | FAIL on the text check, exit 1 |
  | new UTF-16 `assets/x.json` | FAIL on the text check, exit 1 |
  | NUL-bearing `.cfg` planted inside `.godot/` | PASS (pruned, as intended), exit 0 |
  | binary `.glb` / `.png` | not scanned, so no false positive |
  | UTF-16LE `icon.svg` | red only because Godot's import errors (`gates: FAIL — 2 error line(s)`); the text check missed it |
  | UTF-16LE `.gitignore` | PASS, exit 0: missed (finding 2) |
  | Latin-1 `README.md` (`ISO-8859 text`) | PASS, exit 0: missed (finding 1) |
  | UTF-16 README with a `grep` that rejects `-P` on `PATH` | PASS, exit 0: silently skipped (finding 3) |

- **Linux.** I used WSL Ubuntu 24.04.1 with GNU grep 3.11, the same grep as
  `ubuntu-latest`.
  - `grep -laP '\x00'` matched `main`'s UTF-16 README under `LC_ALL=C.UTF-8`,
    `C` and `en_US.UTF-8`, and also matched a file with a `\xff\xfe` BOM,
    which is invalid UTF-8.
  - `tools/gates.sh`, run under Linux bash with the UTF-16 README and
    `GODOT=/bin/false`, printed `./README.md` and the text-check FAIL, exit 1.
    With the UTF-8 README, it passed the text check and failed only at the
    fake Godot, as expected.
  - `.github/workflows/check.yml` runs `bash tools/gates.sh` unchanged, so CI
    runs the check.
- **The defect path (`PRINCIPLES.md`, "Defect path").**
  - The defect is recorded in the pull request body and in the `CLAUDE.md`
    note.
  - The fix lands with the assertion that would have caught it, and the
    assertion was made to fail first. I reproduced that above, on Windows and
    on Linux.
  - Claude mode has no design stage, so this review is the required review.
    `tools/**` and the harness file `CLAUDE.md` put the change above the
    conservative floor.
- **The `CLAUDE.md` edits.**
  - The note at `CLAUDE.md:91-93` is accurate: the check went red on the
    UTF-16 README, and the output is in the pull request body.
  - The smoke row at `CLAUDE.md:83` overstates what the check covers
    (finding 1).

## Findings

1. **non-blocking** — `CLAUDE.md:83`: the smoke row now says the gate covers
   "every text file is UTF-8 (a NUL byte fails it)". The check does neither.
   - It checks only the extensions listed at `tools/gates.sh:16-18`
     (finding 2).
   - It detects only NUL bytes. I reproduced a Latin-1 `README.md` passing
     the gate.
   - The pull request body says this honestly ("It doesn't catch other
     non-UTF-8 encodings without NUL bytes, such as Latin-1"). The gates
     table, however, is the durable declaration of what the gate covers, and
     a builder who reads it would believe that Latin-1 is caught.
   - **Fix, either of:**
     - Reword the row, for example: "no text file of the checked types
       contains a NUL byte (catches UTF-16/UTF-32; Latin-1 passes)".
     - Make the claim true. Keep the NUL check, since NUL is valid UTF-8 and
       `iconv` alone passes BOM-less ASCII UTF-16, and add a validity pass
       such as `iconv -f UTF-8 -t UTF-8 "$f" >/dev/null`.

   This is the one finding I would fix before merging.
2. **non-blocking** — `tools/gates.sh:15-18`: the extension allow-list misses
   tracked text files.
   - `git ls-files` shows that `.editorconfig`, `.gitattributes`,
     `.gitignore` and `icon.svg` are not covered.
   - A UTF-16 `.gitignore` passed the gate. A UTF-16 `icon.svg` went red only
     because Godot's import failed on it.
   - Any new text type is also missed until someone adds it, for example
     `.gdshader`, `.txt` or `.csv`.
   - **Fix:** invert the list. Scan every file except the binary types that
     `.gitattributes` already names (`*.glb`, `*.fbx`, `*.png`, `*.jpg`,
     `*.wav`, `*.ogg`), still pruning `.godot/` and `.git/`. New text files
     are then covered by default.
3. **non-blocking** — `tools/gates.sh:18`: `xargs -0 grep -laP '\x00' || true`
   swallows grep errors as well as "no match".
   - On a `grep` without `-P`, such as macOS's BSD grep, the check prints an
     error to stderr and then passes.
   - I reproduced this with a shim `grep` that rejects `-P`. With the UTF-16
     README it gave `gates: PASS …`, exit 0: a silent false green.
   - The owner's Windows Git Bash (GNU grep 3.0) and CI (GNU grep 3.11) are
     not affected today.
   - **Fix:** add a canary before the scan, e.g.
     `printf 'a\0b' | grep -qaP '\x00' || { echo "gates: FAIL — grep cannot detect NUL bytes"; exit 1; }`.
     Or use a detector that does not depend on `-P`.
4. **non-blocking** — `tools/gates.sh:2-4`: the header comment still describes
   the gate as import, parse, then run. It does not mention the new text check
   at lines 14-23, which now runs first.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
