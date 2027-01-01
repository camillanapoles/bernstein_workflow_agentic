---
type: Issue
title: M2 harness convergence — regenerate surfaces and revalidate the bundle on the synced tree
description: Regenerate the agent surfaces from the synced tree plus the tracked overlay and revalidate the bundle, hooks and CI carve-outs on the merged code.
owner: bernstein-workflow maintainers
status: open
labels: [harness, m2, migration]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M2 harness convergence — regenerate surfaces and revalidate the bundle on the synced tree

Third milestone of
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md),
after [M1](0003-m1-upstream-import-merge-v4-1-3-and-resolve-conflicts.md).
M1 left generated surfaces at their upstream versions; M2 converges
them through the tracked overlay (ADR 0002 mechanism) using the
synced tree's own generator, and revalidates everything the harness
owns on the merged code. The product requires Python 3.12: full sync
and verification are CI-authoritative here — a local 3.11 render is
known to produce false module-map drift and is forbidden as evidence
(research 0001).

### Scope

- Included: run `bernstein agents-md sync` under Python 3.12 (CI job
  or a 3.12 machine) so surfaces regenerate from the synced tree plus
  .sdd/agents-md/arena-pattern-harness.md; confirm the harness
  section lands in AGENTS.md, CLAUDE.md, CONVENTIONS.md, .goosehints
  and the cursor rules; revalidate the foundation bundle
  (check-bundle-fallback + living-docs check), the composite hook,
  and the tracked-`.sdd` CI carve-outs after the M1 hand-merge of
  ci.yml.
- Explicitly kept out: environment binary completion (M3); the full
  upstream test suite (M4); pin changes (none needed — harness pins
  are workspace-owned).

### Decision

- **Regenerate, never hand-merge surfaces** (ADR 0002): the v4.1.3
  generator is authoritative for structure; the overlay is the only
  harness input. If upstream changed overlay semantics, the overlay
  file is adapted and the change recorded here.
- **CI run IDs are the M2 evidence** where the sandbox cannot execute
  the 3.12 path; local proof is a bonus, never a substitute.

### Acceptance

- A1 — `bernstein agents-md verify` exits 0 on the synced tree.
  Proof: CI run ID (or 3.12 machine transcript) recorded here.
- A2 — Harness section present in AGENTS.md, CLAUDE.md,
  CONVENTIONS.md, .goosehints and .cursor/rules. Proof: marker grep
  counts recorded here.
- A3 — Bundle valid on the synced tree: fallback checker OK and
  living-docs check green. Proof: command output and CI run ID.
- A4 — CI carve-outs intact: both tracked-`.sdd` assertions in
  .github/workflows/ci.yml still exclude exactly
  .sdd/agents-md/*.md. Proof: pathspec lines recorded here.
- A5 — Composite hook still delegates: with a stand-in framework shim
  present, .githooks/pre-commit honours its verdict; without the
  living-docs binary it exits 0 with the skip notice. Proof: direct
  hook runs recorded here.

### Plan

Approach: sync under 3.12 → verify surfaces and section presence →
revalidate bundle, carve-outs and hook on the merged tree.

S1: agents-md sync + verify (3.12/CI) | files: AGENTS.md, CLAUDE.md,
CONVENTIONS.md, .goosehints, .cursor/rules/ | after: A1, A2
S2: bundle + CI carve-out + hook revalidation | files:
.github/workflows/ci.yml (read-verify), .githooks/pre-commit
(read-verify) | after: A3, A4, A5

Open question: did the upstream generator change overlay section
naming or ordering between the seed and v4.1.3? Record the observed
behaviour at A1.
