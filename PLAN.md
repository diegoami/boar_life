# The iteration overlay (optional)

> Delete this file if the project does not slice work into iterations. It adds
> *when work is sliced* and the owner's part; it adds no review process — the
> modes and [`PRINCIPLES.md`](PRINCIPLES.md) own that.

## One iteration per session

Work comes from [`ROADMAP.md`](ROADMAP.md). An **iteration** is one shaped
request: one session, one branch (`iteration-N-<slug>`), one review, one merge.
Do not start the next iteration in the same session; do not grow an iteration
while it is in flight.

## The iteration's shape

Every iteration states, before it starts:

- **the request it lands** — the roadmap id, with the owner's original wording;
- **done when** — the runnable checks that make it complete (the gates it runs,
  and any assertion the change adds);
- **out of scope** — what is deliberately deferred, recorded so it is not lost;
- **the mode** — OpenCode or Claude, and for OpenCode the design record it
  starts from.

## The iteration table

Fill this table as the plan becomes clear; it is a plan, not a contract. Every
column is required: the request with the roadmap id and the owner's wording, the
done-when, what is out of scope, the mode, the design record the iteration
starts from, the effort, and the reviewer.

An iteration may be a **build-order step** with no roadmap request — a step the
project's own plan fixes (a scaffold, an engine, a check). Its request cell says
so; the exception is recorded, never improvised.

| iteration | request | done when | out of scope | mode | design record | effort | reviewer |
|---|---|---|---|---|---|---|---|
| 0 | adopt the harness (build order 0; not a roadmap request) | `ADOPT.md` §6 holds; `bash tools/gates.sh` green locally and the `check` workflow green on the pull request | the game itself; any change to `README.md` or the game's code | Claude | none (Claude mode) | medium | a fresh-context Claude session |
| 1 | F-1, "We want to create an exploration game for a boar" | the F-1 block in `ROADMAP.md`, once shaped | the requests after F-1 | Claude | none (Claude mode) | shaped with F-1 | a fresh-context Claude session |
| 2 | F-2, "I would like to add more animals in the world" | the F-2 block in `ROADMAP.md` | the requests after F-2; F-2's later slices | Claude | none (Claude mode) | shaped with F-2 | a fresh-context Claude session |
| 3 | F-3, "Think about adding a female boar, either finding another model or modifying our existing one, and they need to be a couple at some point" (first slice, the sow) | the F-3 block in `ROADMAP.md` | F-3's later slices, the courtship and the piglets; the requests after F-3 | Claude | none (Claude mode) | shaped with F-3 | a fresh-context Claude session |
| 4 | F-4, "Also I am not sure about the camera, you cannot move it fully freely, I cannot turn the camera so that I see the boar walking towards me" | the F-4 block in `ROADMAP.md` | camera collision; the requests after F-4 | Claude | none (Claude mode) | shaped with F-4 | a fresh-context Claude session |
| 5 | F-3, second slice, the courtship (the owner's words in the F-3 block) | the "F-3, second slice — The courtship" block in `ROADMAP.md` | F-3's third slice, the piglets; sounds; saving | Claude | none (Claude mode) | shaped with F-3's second slice | a fresh-context Claude session |
| 6 | F-3, third slice, the piglets (the owner's words in the F-3 block) | the "F-3, third slice — The piglets" block in `ROADMAP.md` | the piglets growing up; more litters; saving; sounds | Claude | none (Claude mode) | shaped with F-3's third slice | a fresh-context Claude session |
| 7 | a tidy-up of the reviews' open non-blocking findings (not a roadmap request; the owner's words, 2026-09-25: "do the tidy-up change") | each listed finding answered or corrected, every check added for it made to fail first, `bash tools/gates.sh` green, courtship seeds 1–10 pass | findings that need an owner decision or a design change: the nest's look and the piglets' coat colour, reading RT through an input action, F-2's missing recommended defaults, the intermittent Jolt warning; and the courtship's findings — seed 42 (review 013, round 04, finding 1), round 02's untested last fallback and opening line (review 009, round 02, findings 1 and 3), the step-1 advice at (−46, 0) (review 013, round 04, finding 4) and the courtship row's records (review 013, round 04, finding 2) — deferred to iteration 8, "The courtship made playable": the coordinating session deferred them on 2026-09-25, after the owner's redesign decisions recorded in that iteration's `ROADMAP.md` block, since the redesign rewrites the step rules, panel lines and test they touch | Claude | none (Claude mode) | small | a fresh-context Claude session |
| 8 | the courtship made playable (a defect from the owner's play of F-3's second slice; the owner's words in its block) | the "F-3, second slice, follow-up — The courtship made playable" block in `ROADMAP.md` | sounds; the nest's look and the piglets' coat; a practice mode; difficulty settings | Claude | none (Claude mode) | medium | a fresh-context Claude session |
| 9 | F-5, "Can we make a demo that runs also on the web and publish it on github pages" | the F-5 block in `ROADMAP.md` | touch controls; changes to the game | Claude | none (Claude mode) | small | a fresh-context Claude session |
| 10 | F-6, "build a demo, so that the game plays itself automatically" | the F-6 block in `ROADMAP.md` | the block's out of scope | Claude | none (Claude mode) | small | a fresh-context Claude session |

## The owner's part

- **Start each iteration** and stop the session at its end.
- **Answer owner decisions** when they are raised, with the recommended default
  in hand.
- **Play the result** after an iteration that changes what a person sees. The
  checks measure what they measure; only a player measures whether it is fun.
- **File what you find** — the defect path is in `PRINCIPLES.md`.

## Fork provenance

When this project forks from another, record it — a sibling is a moving
reference, not a fixed one, and anything forked is a snapshot with a date.

| forked | from | at | by |
|---|---|---|---|
| nothing — not a fork | | | |

**Harness provenance:** adopted from harness `r4` (`4cd8a74`) with the
post-`r4` text fixes on the harness's `main` at `d67c94b`, 2026-09-23.

## What outlives a session

- a **decision** → the design record that made it, or the project slot in
  `CLAUDE.md`;
- a **rule a builder must follow** → `PRINCIPLES.md`, `AGENTS.md` or
  `CLAUDE.md`, via the bootstrap;
- **everything a stranger needs** → the project's `README.md` and docs.

If a session ends with something only it knows, that is a defect in the
handoff.
