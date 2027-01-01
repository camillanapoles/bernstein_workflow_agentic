---
type: Issue
title: Install the arena-pattern orchestration harness as workspace foundation
description: Install and configure Living Docs governance, the five pinned GSD tools, and the lego-block PR gate from arena-pattern in this Bernstein workspace, adapted to its generated surfaces, MkDocs site, and house CI style.
owner: bernstein-workflow maintainers
status: closed
labels: [arena-pattern, foundation, governance, harness]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## Install the arena-pattern orchestration harness as workspace foundation

Install the `arena-pattern` agentic harness — Living Docs governance,
the five pinned GSD tools, bootstrap and verify scripts, hooks, and the
lego-block PR gate — into this Bernstein workspace, configured for
Bernstein's existing surfaces instead of overwriting them. Implements
the [constitution](../constitution.md); the two expensive-to-reverse
choices are
[ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md)
(bundle placement and pin discipline) and
[ADR 0002](../adr/0002-composite-hooks-and-generated-agents-surfaces.md)
(composite hook and generated surfaces), fed by
[research 0001](../research/0001-arena-pattern-harness-survey.md).

### Scope

- Included: vendored skills under `.agents/skills/` at the Living Docs
  pin; one pin file per GSD tool under `.agents/`; the `foundation/`
  bundle (constitution, ADRs, this issue, research, views, glossary);
  `scripts/bootstrap-living-docs.sh`, `scripts/bootstrap-gsd.sh`,
  `scripts/verify-gsd.sh`, `scripts/check-bundle-fallback.py`; the
  composite `.githooks/pre-commit`, session hooks under
  `.living-docs/hooks/`, and `.claude/settings.json` wiring; the
  `.github/workflows/` lego gate (`pr-gate`, `living-docs`, `gsd-pins`
  and its two blocks); the tracked overlay
  `.sdd/agents-md/arena-pattern-harness.md` with the narrow CI carve-out
  in `.github/workflows/ci.yml`; `foundation/constitution.md` added to
  Bernstein's own context files.
- Explicitly kept out: Bernstein product code; migration of Bernstein's
  product records into the bundle; committing binaries, generated
  install trees, or GSD workflow state; a PRD (the constitution plus
  this issue pin the need).

### Decision

Choices made mid-work, recorded here the moment they were made (cheap to
reverse; the expensive ones are the two ADRs):

- **Bundle at `foundation/`, not upstream's `docs/`.** Here `docs/` is
  the MkDocs site; scanning it as a bundle would fail the real check and
  ignored paths would drop records. Every hook, script, and workflow
  takes the bundle from `LIVING_DOCS_BUNDLE=foundation`. → ADR 0001.
- **Composite pre-commit hook.** Arming `core.hooksPath` at `.githooks/`
  would shadow the pre-commit framework shim Bernstein developers rely
  on. The shipped hook delegates to that shim first, then runs the
  upstream living-docs gate body with the bundle default changed. →
  ADR 0002.
- **Harness rules enter generated surfaces through the overlay
  mechanism**, not hand edits: one tracked file under
  `.sdd/agents-md/`, materialised by `bernstein agents-md sync`, with
  both CI tracked-`.sdd` assertions carved out for exactly that path.
  → ADR 0002.
- **CI actions SHA-pinned in house style.** Upstream references action
  tags; this repo pins every action by commit SHA (see any existing
  workflow). The gate workflows reuse the exact SHAs already in use for
  checkout, cache, setup-node, and github-script.
- **Troubleshoot finding:** the pinned `living-docs` binary cannot be
  installed in this sandbox — the release-asset host resets the TLS
  connection, the npm shim downloads the same asset, and no Rust
  toolchain exists here. Same for the GSD Browser native binary. The
  harness degrades as upstream designs (vendored corpus, advisory
  checker, CI hard gate); evidence in research 0001, findings 6 and 7.
- **Troubleshoot finding:** the GSD Path installer writes its payload
  version to two locations (both at the pin), so the bootstrap, the
  verify matrix, and the CI block all read a location that exists.
  Observed directly, not assumed; see research 0001, finding 7.
- **Method note:** index files and frontmatter were authored to the
  pinned generator's exact output shapes (read from the pinned source),
  since no binary here can normalise them; the first CI run remains the
  authority and any diff it demands is formatting, fixed in place.
- **Anti-patterns named and banned by this install:** tracking upstream
  `main` instead of pins; committing binaries or generated trees;
  overwriting generated agent surfaces by hand; shadowing the
  pre-commit framework by arming a hooks path blindly; routine
  `--no-verify`; recording harness decisions only in chat.

### Acceptance

- A1 — Skills and pins present at their single homes:
  `.agents/skills/living-docs/SKILL.md` (and siblings) exist, each pin
  file under `.agents/` states tag, commit, and package, and the corpus
  is byte-identical to the cloned template tree.
  Proof: `diff -r` against a clone of `camillanapoles/arena-pattern`.
- A2 — Tools installed at the pins in this environment:
  `bash scripts/verify-gsd.sh` reports Core, Pi, Path, and Atlas OK;
  Browser DEGRADED and Living Docs MISSING only as the documented
  sandbox egress states (research 0001).
- A3 — The bundle is typed and indexed: every record carries OKF
  frontmatter, every file is reachable from `foundation/index.md`, no
  unfilled placeholders remain.
  Proof: `python3 scripts/check-bundle-fallback.py foundation` exits 0
  here; `living-docs check foundation` exits 0 in CI.
- A4 — Hooks armed without losing the existing gate:
  `.githooks/pre-commit` is executable, delegates to the framework shim
  when present, and exits 0 with the skip notice when no binary
  resolves. Proof: run the hook directly and check the exit code.
- A5 — Generated surfaces carry the harness section from a tracked
  source: `.sdd/agents-md/arena-pattern-harness.md` exists, the
  generated surfaces contain its section, and re-running sync is a
  no-op. Proof: `bernstein agents-md verify` exits 0.
- A6 — CI gates from the pins: the `pr-gate` workflow plans by changed
  inputs, runs the two blocks, posts one verdict comment, and merges
  only under the `automerge` label on same-repo non-draft PRs.

### Plan

Approach (unsliced): survey the template tree → vendor corpus, pins,
and scripts → adapt bundle placement and hooks to Bernstein surfaces →
install the pinned tools and record the verify matrix → author the
bundle → wire CI → regenerate agent surfaces from the overlay →
verify everything runnable here → commit.

S1: skills, pins, scripts, hooks | files: `.agents/`, `scripts/`,
`.living-docs/hooks/`, `.githooks/` | after: A1, A2, A4
S2: bundle records + indexes | files: `foundation/` | after: A3
S3: CI gate + overlay + CI carve-out + context wiring | files:
`.github/workflows/`, `.sdd/agents-md/`, `bernstein.yaml` | after: A5, A6

Open question: should the remaining outside-sandbox verifications
(native Browser binary, Living Docs binary, Atlas indexing on a modern
Node) become a tracked follow-up issue once a machine with release
access runs the bootstraps? Recorded in research 0001, Open Questions.
