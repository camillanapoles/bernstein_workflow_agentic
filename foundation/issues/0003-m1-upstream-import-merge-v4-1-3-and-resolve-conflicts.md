---
type: Issue
title: M1 upstream import — merge v4.1.3 and resolve the deterministic conflict set
description: Merge upstream v4.1.3 into the migration branch, recompute the deterministic overlap against the harness, and resolve every conflict by the per-class policy in ADR 0003.
owner: bernstein-workflow maintainers
status: open
labels: [m1, migration, upstream]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M1 upstream import — merge v4.1.3 and resolve the deterministic conflict set

Second milestone of
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md),
after [M0](0002-m0-baseline-freeze-land-harness-and-arm-guardrails.md).
Imports the pinned target — upstream v4.1.3 =
72a7b17208bc626a5b601f79cdeaea8294f2be57 (2026-12-23, 8,084 files) —
into a dedicated migration branch by a single merge. Research 0003
measured the harness overlap against upstream main HEAD (exactly 10
paths); this milestone recomputes it against the actual pin as step
zero, because v4.1.3 sits 42 commits behind that HEAD.

### Scope

- Included: create branch migration/v4-1-3 from post-M0 main; fetch
  the upstream tag ref; recompute the deterministic overlap
  (seed..v4.1.3 name-status intersected with harness-changed paths);
  perform the merge; resolve every conflict by the class policy in
  ADR 0003; prove the resulting tree equals the target tree plus the
  harness delta, and nothing else.
- Explicitly kept out: surface regeneration (M2); environment
  completion (M3); any change to origin/main.

### Decision

- **Plain merge, no silent strategies.** No -X ours/theirs merge
  options; every conflicted path gets an explicit, recorded choice.
- **Resolution by class:** generated surfaces (AGENTS.md, CLAUDE.md,
  CONVENTIONS.md, .goosehints, docs/operations/ci-topology.md) take
  the upstream tree now and are regenerated from the overlay in M2 —
  never hand-merged. Shared config (.gitignore,
  .github/workflows/ci.yml, bernstein.yaml, README.md,
  .gitattributes) is hand-merged preserving both intents (upstream
  evolution plus harness entries: foundation context file, tracked-`.sdd`
  carve-outs, harness ignores, README harness section, union-merge
  attribute). Harness-owned files (foundation/, .agents/, harness
  scripts and workflows) are kept verbatim. Pure deletions upstream
  (dashboard package, docs/demo assets, docs/blog, scripts/archive,
  sonar/glitchtip/telegram files) are accepted as imported.
- **The recomputed overlap is law for this milestone.** Whatever the
  intersection computes at the pin (expected subset of research
  0003's 10) is the conflict list; surprises are recorded, not
  improvised.

### Acceptance

- A1 — Overlap recomputed and recorded: command and resulting path
  list pasted here. Proof: seed..v4.1.3 name-status intersected with
  the harness-changed path set.
- A2 — Merge complete on the migration branch with zero conflict
  markers. Proof: merge commit SHA recorded; marker grep empty.
- A3 — Tree-delta proof: name-status between the migration tip and
  the target pin contains only harness-owned or harness-modified
  paths (list attached). Proof: diff against
  72a7b17208bc626a5b601f79cdeaea8294f2be57.
- A4 — Harness-owned paths intact: every foundation/, .agents/,
  harness script and harness workflow path from PR 1 is present.
  Proof: checklist diff against the PR 1 file list is empty.
- A5 — Migration branch gate green before M2 starts. Proof: pr-gate
  run ID on the branch recorded here.

### Plan

Approach: recompute the overlap at the pin → branch and merge →
resolve config by hand, surfaces by upstream-take → prove tree delta
and harness intactness → gate.

S1: overlap recomputation | files: none (measurement) | after: A1
S2: merge + shared-config resolution | files: .gitignore,
.github/workflows/ci.yml, bernstein.yaml, README.md, .gitattributes |
after: A2
S3: surfaces upstream-take, tree-delta proof, harness checklist |
files: generated surfaces (temporary upstream versions, converged in
M2) | after: A3, A4, A5

Open question: if the recomputed overlap differs from research
0003's 10 paths, record which paths moved in or out and the commit
range responsible — expected, since the pin predates that HEAD.
