---
type: Issue
title: M4 full verification — production suite over the migrated tree and fork-failure dispositions
description: Run the full production verification suite over the migrated tree and disposition the pre-existing fork-configuration failures with evidence.
owner: bernstein-workflow maintainers
status: open
labels: [m4, migration, verification]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M4 full verification — production suite over the migrated tree and fork-failure dispositions

Fifth milestone of
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md),
after [M3](0005-m3-environment-completion-native-binaries-and-fresh-clone-proof.md).
Production guarantee R2 at full strength: before cutover is even
requested, the migrated tree must pass the production suite, and the
three pre-existing fork-configuration failures (observed on PR 1,
unrelated to the harness changeset) must each be dispositioned so
"production green" is unambiguous.

### Scope

- Included: full CI suite on the migration branch (Python 3.12
  upstream tests at v4.1.3 plus harness-focused tests, docs-drift,
  workflow lint, zizmor, spelling, hygiene, pr-gate); recorded
  pass/fail/skip counts; disposition of the three fork failures:
  Dependency Review (dependency graph not enabled on this fork),
  Pre-merge autosync (BERNSTEIN_AUTOSYNC_TOKEN secret absent), PR
  Labeler startup_failure (workflow configuration).
- Explicitly kept out: the cutover merge itself (M5); new features;
  weakening any required check to reach green.

### Decision

- **Green means required checks + gate.** Non-required pre-existing
  failures block cutover only until dispositioned — fixed with proof,
  or recorded as accepted risk with an owner. Ambiguity blocks;
  documented risk does not.
- **Counts, not vibes (R4):** test totals and CI run IDs are recorded
  here; failures are triaged migration-caused vs pre-existing with
  evidence (same failure on the seed baseline = pre-existing).

### Acceptance

- A1 — pr-gate green on the migration branch. Proof: run ID recorded.
- A2 — Full suite results recorded: upstream + harness test counts
  (pass/fail/skip) and every failure triaged with evidence. Proof:
  CI run IDs and counts here.
- A3 — Docs-drift, workflow lint, zizmor and spelling green, or each
  waiver recorded with rationale. Proof: run IDs here.
- A4 — All three fork-config failures dispositioned: fixed (with
  green run proof) or accepted-risk entries with owner and revisit
  condition. Proof: settings/secret/workflow changes linked, or
  entries here.
- A5 — Tree-delta proof refreshed: migration tip vs target pin still
  contains only harness paths. Proof: name-status recorded here.

### Plan

Approach: full suite on the migration branch → triage counts →
disposition fork failures → refresh tree-delta proof → evidence
bundle in this issue.

S1: full CI suite + counts | files: none (verification) | after: A1,
A2, A3
S2: fork-failure dispositions | files: repo settings/secrets and
possibly .github/workflows/ (labeler diagnosis) | after: A4
S3: final tree-delta refresh | files: none (measurement) | after: A5

Open question: should the three fork fixes land before cutover
(preferred) or ride along with M6 cadence? Record the decision at A4.
