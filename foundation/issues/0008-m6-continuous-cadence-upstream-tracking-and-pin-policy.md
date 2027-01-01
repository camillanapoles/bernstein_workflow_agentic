---
type: Issue
title: M6 continuous cadence — upstream tracking, pin policy and catalogue refresh
description: Keep the migration mandate continuous after cutover with a documented upstream-tracking cadence, pin policy, per-release absorption playbook and catalogue refresh.
owner: bernstein-workflow maintainers
status: open
labels: [cadence, m6, migration]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M6 continuous cadence — upstream tracking, pin policy and catalogue refresh

Seventh and final milestone of
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md),
after [M5](0007-m5-cutover-gated-merge-to-main-with-verified-rollback.md).
This milestone makes the migration mandate continuous: after cutover, main
equals upstream v4.1.3 plus the converged harness, while upstream
keeps moving (its main HEAD was already 42 commits past the pin at
plan time). M6 installs the standing loop — tracking, absorption
playbook, pin policy, catalogue refresh — so future releases land by
the same gated method at smaller scale, never by direct tracking.

### Scope

- Included: upstream remote and fetch policy (refs only); a concrete
  inspection cadence with an owner; the per-release absorption
  playbook (recompute overlap → merge → converge → verify → gated
  merge → rollback point, i.e. M1–M5 scaled); pin policy (bumps only
  via .agents/*.version plus the refresh path, per ADR 0001);
  catalogue-refresh duty (rerun the research 0003 method per
  absorption as a new research addendum); the trademark-posture
  decision for this workspace under the imported TRADEMARKS.md;
  documentation of the cadence in the bundle (architecture view
  foundation/architecture/pr-automation.md or a new view if the
  checker prefers).
- Explicitly kept out: absorbing any specific future release (each
  absorption is its own issue under this cadence); tracking upstream
  main into main directly (banned by this decision).

### Decision

- **Cadence over ad-hoc syncs:** every absorption reuses the gated
  playbook scaled to the delta; R1–R5 from ADR 0003 remain the
  invariant at every size.
- **Trademark posture is decided explicitly**, not inherited by
  accident with the sync: descriptive use ("built on Bernstein") vs
  a distinct workspace name, recorded here or in a follow-up ADR.

### Acceptance

- A1 — Tracking runbook recorded: remote, fetch commands/refs,
  cadence trigger and owner. Proof: recorded here and in the bundle
  view.
- A2 — Absorption playbook recorded as a checklist (overlap →
  merge → converge → verify → cutover → rollback), referencing ADR
  0003 rules R1–R5. Proof: present in this issue and the bundle view.
- A3 — Pin policy + catalogue-refresh duty documented in foundation;
  bundle check and living-docs check green. Proof: run outputs here.
- A4 — Trademark posture decided and recorded (close-out text here,
  or a filed follow-up ADR issue). Proof: recorded here.
- A5 — First cadence inspection executed: fetch plus diff-vs-current
  summary recorded, proving the loop runs end to end. Proof:
  recorded here.

### Plan

Approach: wire the remote and cadence → write playbook and pin
policy into the bundle → decide trademark posture → run the first
inspection cycle.

S1: remote + fetch cadence + runbook | files:
foundation/architecture/pr-automation.md | after: A1
S2: absorption playbook + pin policy + catalogue duty | files:
foundation/architecture/pr-automation.md | after: A2, A3
S3: trademark posture decision | files: none (decision record) |
after: A4
S4: first inspection cycle | files: none (measurement) | after: A5

Open question: cadence owner and trigger — upstream release watch,
calendar, or both? Name the owner and trigger at close-out.
