---
type: Issue
title: M0 baseline freeze — land the harness on main and arm the production guardrails
description: Land the harness foundation on main, freeze the migration baseline with rollback points, and arm the production guardrails before any upstream import begins.
owner: bernstein-workflow maintainers
status: open
labels: [foundation, m0, migration]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M0 baseline freeze — land the harness on main and arm the production guardrails

First milestone of the migration defined in
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md).
Production today is the frozen v3.7.1 seed on origin/main; the harness
foundation (PR 1, branch tip
d4332372fba8933c9fb9b8653ef3516cdc113e0b) is proven in CI but not
landed. M0 makes the harness the production baseline and freezes
rollback points, so every later milestone starts from a green,
recorded state (invariant R1–R3 of ADR 0003). Evidence base:
[research 0002](../research/0002-upstream-bernstein-comparison-across-milestones.md)
and
[research 0003](../research/0003-origin-main-vs-upstream-diff-catalogue.md).

### Scope

- Included: merge PR 1 to main once its required checks are green;
  record the baseline (SHAs of origin/main before and after, tree
  file counts); create the rollback reference for pre-migration main;
  enable branch protection on main requiring the gate check (manual
  GitHub settings step — settings are not file-expressible — with
  evidence recorded here); confirm post-merge main CI green.
- Explicitly kept out: any upstream import (M1); product code
  changes; enabling the automerge label (the gate stays opt-in per
  ADR 0001).

### Decision

- **Land before importing.** The harness is the migration's constant:
  landing it first means M1 merges upstream into harness-carrying
  main, and the conflict set measured in research 0003 is the actual
  merge surface — not a second reconciliation later.
- **Rollback point is a recorded SHA plus a tag.** Tag
  `migration-baseline` at the pre-land main (the seed
  bcdc278607b5b9fe1a5da5d96c32d40d55813894) and record the branch tip
  SHA here; the seed stays reachable from the tag permanently.
- **Branch protection is a manual step, recorded as evidence:**
  require the pr-gate check named `gate` on main, no force-push to
  main. If protection cannot be enabled in this fork context, record
  the blocker here and treat R1 as procedural until M5.

### Acceptance

- A1 — Harness landed: origin/main contains the PR 1 tip
  (d4332372fba8933c9fb9b8653ef3516cdc113e0b or its merge-tree
  equivalent). Proof: ancestry check after fetch, SHAs recorded here.
- A2 — Production (main) green after landing: pr-gate run on main
  completed success. Proof: CI run ID recorded here.
- A3 — Guardrails armed: branch protection on main requires the gate
  check, or the blocker is recorded verbatim. Proof: settings
  evidence (API output or description) recorded here.
- A4 — Baseline frozen: rollback tag exists at the seed SHA; baseline
  record in this issue lists pre-land main SHA, post-land main SHA,
  branch tip SHA, and tree file counts for each. Proof: tag ref and
  record present here.

### Plan

Approach: final PR 1 verification → land → watch main → arm
protection → freeze baseline → record evidence. No code changes in
this milestone beyond the PR 1 merge itself.

S1: final PR 1 verification and merge | files: none (merge only) |
after: A1, A2
S2: branch protection + rollback tag + baseline record | files:
none (settings/refs) | after: A3, A4

Open question: does this fork allow requiring the gate check by
name in branch protection, or must protection wait for a ruleset
change? Record the answer at A3.
