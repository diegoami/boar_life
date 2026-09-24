# Review 008 — one Godot at a time, implementation, round 01

- **Revision:** `a2249bcd2fc67e125de94dd0f0d495f38388c350` (pull request #8,
  `process-one-godot` → `main`).
- **File list (1):** `CLAUDE.md`.
- **How obtained:**
  - `gh pr view 8 --json headRefOid,files` gave head `a2249bc…` and the one
    file above (9 additions, 0 deletions).
  - `git rev-parse HEAD` gave `a2249bc…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same
    file. The merge base is `ba28410`, and `git log main..HEAD` holds one
    commit, `a2249bc`.

  Target proven. The working tree was clean and was not switched.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer's coordinating session. It has not seen
  the session that wrote the change.
- **Mode:** Claude.
- **Why this takes a review:** `CLAUDE.md` is a harness file and the change
  alters what a builder must do, so the bootstrap rule applies
  (`PRINCIPLES.md:138-140`): one review in this mode.

## How Godot was run

- One Godot run at a time, headless, in the repository. No copies, no
  windowed runs.
- Before starting, `Get-CimInstance Win32_Process -Filter "Name like
  'Godot%'"` found two Godot processes I had not started: the console
  wrapper and the main executable it had spawned, launched through the
  `godot` shim with no arguments shown. I did not stop them. I waited until
  they exited, about nine minutes later, and then ran the gate. See
  findings 1 and 2.
- The gate's own temporary files (`mktemp`) went to my scratch directory
  through `TMPDIR`, not the shared temporary directory. Its `EXIT` trap
  removed them.
- At the end, the same query found no Godot process.

## What was checked

### The gate and CI

- `bash tools/gates.sh` on `a2249bc`, once: exit 0, 65 s, `gates: PASS —
  import clean, scripts parse, 300 frames, the discovery, fox, camera and sow
  tests without errors (0 warning line(s))`.
- `gh pr checks 8`: `smoke pass` and `GitGuardian Security Checks pass`. The
  run is `36057476381`, `headSha a2249bc…`, `event pull_request`,
  `conclusion success`.
- The change touches no code, test or gate, so no break was needed. The
  gate shows that the file is still clean UTF-8. `CLAUDE.md` has no CR, and
  the new lines are 19–78 characters wide.

### The form of the owner decision

- `PRINCIPLES.md:109-110` asks for a recommended default, the reason and an
  owner-decision mark. `CLAUDE.md:158-161` has all three:
  - `owner decision, 2026-09-24`;
  - `recommended default: one at a time`;
  - the reason: Godot's native error boxes on the owner's desktop even under
    `--headless`, and the alert boxes from parallel runs on scratch copies
    that were being rewritten.
- It follows the same pattern as the other owner decisions in the slot, for
  example the CI row (`CLAUDE.md:93`) and the `merge` entry.
- The owner's "yes" itself is attested by the PR body ("the owner said yes
  (2026-09-24)"). It follows the suggestion that closes
  `reviews/007-the-sow-impl-02.md`. I cannot check the owner's words beyond
  that. The implementer records that the owner decided, not a guess.

### The owner file

- The ownership map gives "the project rules: … conventions" to the
  `CLAUDE.md` project slot (`PRINCIPLES.md:18`). The paragraph sits in
  `conventions`, inside the slot, before the "Decided, and not to be
  re-opened" sentence. It is the right place.
- **AGENTS.md needs no change.** OpenCode mode already reads project rules
  from the slot (`AGENTS.md:66`: "Project rules and the gates table: the
  project slot in `CLAUDE.md`"). Restating the rule there would break the
  map's "a non-owning file links to an idea and does not restate it"
  (`PRINCIPLES.md:5-6`).
- `PRINCIPLES.md` needs no change: this is a rule of this project on this
  machine, not a shared principle.

### Contradictions

I looked for a contradiction and found none.
- **`tools/gates.sh`:** it starts Godot one process after another. `run`
  (`tools/gates.sh:68-76`) waits for each process to exit before the next
  starts. One gate run is therefore one Godot at a time, as the rule asks.
  `PROJECT` (`tools/gates.sh:12`) is how a gate runs on a copy, so the
  rule's copies and the gate fit together.
- **The frames gate** (`CLAUDE.md:96`): it lists several windowed commands,
  run one by one. The rule forbids none of them, and it does not forbid
  windowed runs.
- **The play gate** (`CLAUDE.md:97`): the owner's own `godot --path .`. The
  rule binds "a builder or reviewer", not the owner. But see finding 2.
- **CI** (`CLAUDE.md:93`): it runs on GitHub, outside "this machine".
- **`PRINCIPLES.md` and `AGENTS.md`:** they say nothing about how many
  processes may run, so there is nothing to contradict.

### Clarity for an agent

- The core rule is clear, and I could follow it here:
  - one Godot at a time, background agents included;
  - a fresh copy with its own name for each break;
  - check the copy for the project files before Godot starts;
  - delete a copy only after its Godot has exited.

  It would have prevented the F-3 incident described in the PR body and in
  `reviews/007-the-sow-impl-02.md` ("The process incident").
- Three places leave an agent to guess. They are findings 1–3.

## Findings

1. **non-blocking** — `CLAUDE.md:162`, "at most one Godot process at once":
   on this machine one `godot` launch is two processes.
   - The console build (`…_console.exe`) spawns the main executable as its
     child. I saw exactly that pair before running the gate: the second
     process's parent was the first.
   - The natural check is `Name like 'Godot%'`, the query I was given. It
     counts 2 for one run, so an agent that reads "process" literally could
     either think the rule is broken or stop a wrapper.
   - Suggest "at most one Godot run at once (one `godot` command and the
     processes it starts)".
2. **non-blocking** — `CLAUDE.md:162-163`, "on this machine, including
   agents working in the background": the rule does not say what a builder
   or reviewer does when a Godot it did not start is already running.
   - This review met that case. A Godot launched through the shim with no
     arguments, not mine, ran for about nine minutes. It may have been the
     owner's editor or another session. I waited and did not stop it.
   - "At most one … on this machine" suggests waiting. An agent could also
     read the rule as covering only its own processes and start anyway,
     which is the parallel run the rule exists to prevent.
   - Separately, the rule does not say whether the owner's open editor or
     a play session (`CLAUDE.md:97`) counts. That is the owner's call.
   - Suggest: "If a Godot you did not start is running, wait for it to exit,
     never stop it, and say so in your record."
3. **non-blocking** — `CLAUDE.md:163-166`, "Each gate run on a break uses
   its own fresh, uniquely named copy, which holds `project.godot` and
   `scenes/main.tscn` before Godot starts": this covers less than the risk
   it addresses, and it describes a state where it should ask for a check.
   - **Scope.** It covers gate runs on a break only. Scratch probes and
     frames runs on copies carry the same risk. F-3's round-02 review ran
     grid and stranding probes on break copies (`reviews/007-the-sow-impl-02.md`,
     "The two rules the gate cannot show"). "Each run on a copy — a break,
     a probe or frames" would cover them.
   - **Wording.** "which holds … before Godot starts" reads as a
     description. "Check that it holds …" makes it a step. That check was
     missing in the F-3 incident, and round 02 did it by hand.
   - Optional: say where the copy comes from, the revision under review
     (for example `git archive <revision>`), so a break copy cannot start
     from a stale tree (`PRINCIPLES.md:59-62`, "it ran on the revision under
     review").

None of the three is needed for the rule to do its job: in each case, the
cautious reading is the right one. They would make the rule harder to
misread, and they can be fixed in this change or later, as the builder
chooses. Findings 1 and 3 are wording. Finding 2 may need a word from the
owner, on whether the owner's own Godot counts.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `753cb20` (merge of pull request #8 at `31e2600`), merged
by the owner's instruction, 2026-09-24. The one aim of the change, the owner's
rule recorded in the `CLAUDE.md` project slot with its default and reason, is
in `CLAUDE.md`'s conventions; `smoke` passed on `31e2600` (actions run
36058819814).

Left open, for a later change: the three wording findings above (one `godot`
run shows as two processes; what to do when a Godot the agent did not start is
already running, which during this review was the owner's own play session;
the copy rule also covering probes and frames runs).

— Claude Opus 5.5 (claude-opus-5-5), implementer
