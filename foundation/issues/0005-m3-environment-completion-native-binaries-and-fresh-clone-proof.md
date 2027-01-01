---
type: Issue
title: M3 environment completion — native binaries, Browser, Atlas indexing and fresh-clone proof
description: Complete the local environment by construction so every pinned tool is installed natively and proven by the verify scripts, including a fresh-clone bootstrap reproduction.
owner: bernstein-workflow maintainers
status: open
labels: [environment, m3, migration]
blocked_by: []
timestamp: 2027-01-01T00:00:00Z
---

## M3 environment completion — native binaries, Browser, Atlas indexing and fresh-clone proof

Fourth milestone of
[ADR 0003](../adr/0003-migrate-to-upstream-v4-1-3-in-gated-milestones.md),
after [M2](0004-m2-harness-convergence-regenerate-surfaces-and-revalidate.md).
This is the "complete environment by construction" milestone (R5):
every pinned tool installed natively and proven by the repo's own
verify scripts, closing the documented sandbox gaps (Living Docs
binary unreachable, Browser wrapper-only, Atlas indexing needs
Node ≥24.16 — research 0001). Where this sandbox physically cannot
produce proof, the milestone evidence comes from the designated
machine or CI, recorded as such — degradations stay documented, never
silent.

### Scope

- Included: native Living Docs binary at pin v0.43.0; GSD Browser
  native binary at its pin (not the fallback wrapper); Atlas
  indexing smoke on Node ≥24.16; full verify-gsd matrix at pins;
  fresh-clone reproduction (clean clone → bootstraps → same matrix,
  hooks armed, bundle check green) with no manual fixes.
- Explicitly kept out: changing any pin; committing binaries or
  install trees (machine-local state stays gitignored, R5).

### Decision

- **Evidence over presence:** a tool counts complete only when its
  verify command reports the pin version or OK in recorded output.
- **Fresh-clone reproduction is the core proof:** the environment is
  "by construction" exactly when the bootstraps alone rebuild it.

### Acceptance

- A1 — Living Docs binary reports the pin version. Proof:
  `living-docs --version` output recorded (or CI block provenance
  recorded as the designated equivalent).
- A2 — Verify matrix all-OK on the designated machine: Core, Pi,
  Path, Atlas OK and Browser OK native (not wrapper-only). Proof:
  `bash scripts/verify-gsd.sh` output recorded.
- A3 — Atlas indexing smoke passes on Node ≥24.16. Proof: command
  and output recorded here.
- A4 — Fresh-clone reproduction: clean clone + bootstraps reproduce
  the A1–A3 states with core.hooksPath armed and bundle check green.
  Proof: transcript summary recorded here.

### Plan

Approach: native installs on the designated machine → verify matrix
→ fresh-clone reproduction → record the versions-vs-pins table.

S1: native Living Docs + Browser installs | files: none (machine
state) | after: A1, A2
S2: Atlas/Node indexing + full verify matrix | files: none (machine
state) | after: A3
S3: fresh-clone bootstrap reproduction | files: none (temp clone) |
after: A4

Open question: which machine or CI image is the designated
environment for M3+ evidence? Record its class (not secrets) here.
