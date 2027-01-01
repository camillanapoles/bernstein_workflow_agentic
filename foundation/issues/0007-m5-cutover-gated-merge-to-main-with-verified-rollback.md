---
type: Issue
title: M5 cutover — gated merge to main with verified rollback
description: Cut over origin/main to the migrated tree through one gated merge, verify production on main after the merge, and keep the revert path ready.
owner: bernstein-workflow maintainers
status: open
labels: [cutover, m5, migration]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M5 cutover — gated merge to main with verified rollback

Sixth milestone of
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md),
after [M4](0006-m4-full-verification-production-suite-and-fork-dispositions.md).
Production switches exactly once, behind the gate (R1): one merge
commit carries the migration branch to main, post-merge production is
verified on main itself, and the revert path is proven ready before
it is needed (R3).

### Scope

- Included: cutover PR from the migration branch to main carrying
  the milestone evidence (overlap recomputation, tree-delta proof,
  convergence runs, environment matrix, full-suite counts); merge
  only when gate + required checks are green; post-merge main
  verification (pr-gate on main, gate comment, bundle + agents-md
  verify); rollback readiness (baseline tag reachable, revert of the
  merge commit rehearsed on a scratch clone); close-out record
  updates.
- Explicitly kept out: post-cutover cadence (M6); squashing the
  cutover (history keeps the deterministic merge evidence);
  enabling the automerge label (stays opt-in per ADR 0001).

### Decision

- **Single merge commit, never squash:** rollback is one revert, and
  the merge commit is the permanent pointer between baseline and
  migrated tip.
- **Rollback rehearsed, not theorised:** a dry-run revert on a
  scratch clone proves the path before the merge; the real revert
  executes only if post-merge verification fails.

### Acceptance

- A1 — Cutover landed: origin/main equals the migrated tip; the merge
  commit's parents are the M0 baseline and the migration tip. Proof:
  SHAs recorded here.
- A2 — Post-merge production green: pr-gate run on main completed
  success with gate-comment PASS. Proof: run ID recorded here.
- A3 — Production smoke on main recorded: bundle check OK and
  agents-md verify green on main runs. Proof: run IDs/outputs here.
- A4 — Rollback ready: baseline tag reachable from main history and
  dry-run revert recorded (scratch clone, no-commit revert clean).
  Proof: recorded here.
- A5 — Close-out done: milestone issues 0002–0007 closed with
  evidence; ADR 0003 verification status updated to match. Proof:
  index statuses reflect reality.

### Plan

Approach: assemble cutover PR with milestone evidence → gated merge
→ watch main → smoke production → confirm rollback → close out.

S1: cutover PR + gated merge | files: none (merge only) | after: A1
S2: post-merge main verification | files: none (observation) |
after: A2, A3
S3: rollback readiness + close-out records | files: foundation/
records (status updates) | after: A4, A5

Open question: how is the cutover announced — PR comment suffices,
or also a repo tag (for example v4.1.3+harness) on this repository?
Record the choice at A5.
