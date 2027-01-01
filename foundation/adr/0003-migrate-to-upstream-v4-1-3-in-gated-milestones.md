---
type: ADR
title: Migrate to upstream v4.1.3 in gated milestones with production always green
description: Adopt upstream v4.1.3 as the migration target and land it through seven gated milestones, keeping origin/main green and deployable at every step and converging the harness on the synced tree, with deterministic evidence and rollback at each gate.
owner: bernstein-workflow maintainers
status: Accepted
tags: [governance, migration, upstream]
timestamp: 2027-01-01T00:00:00Z
---

# 0003. Migrate to upstream v4.1.3 in gated milestones with production always green

## Context

State at decision time (2027-01-01; evidence in
[research 0002](../research/0002-upstream-bernstein-comparison-across-milestones.md)
and
[research 0003](../research/0003-origin-main-vs-upstream-diff-catalogue.md)):

- **Production today is the frozen seed.** origin/main is upstream
  commit bcdc278607b5b9fe1a5da5d96c32d40d55813894 (v3.7.1, 2026-07-18;
  5,517 files). The harness foundation exists only on this branch
  (PR 1: harness install, research 0002, research 0003) and has not
  landed on main yet.
- **The target is the last stable release.** Upstream tag v4.1.3
  (72a7b17208bc626a5b601f79cdeaea8294f2be57, 2026-12-23; 8,084 files)
  is the most complete fully-Apache-2.0 point: the LICENSE file is
  byte-identical (md5 8939cf3b013e40b7e978e636678db9b1) at the seed, at
  v4.1.3, and at upstream main HEAD (62d1ad905…, 42 post-release
  commits later). The stability criterion picks the release tag over
  the moving HEAD.
- **The diff is additive, so a merge is deterministic.** Seed →
  upstream main (research 0003): net +2,644 paths, 199 base paths
  removed, 21 rename pairs, 2,394 paths edited in place, 2,924
  byte-identical. Against this workspace's 96 harness-touched files,
  upstream touched exactly 10 (9 edited on both sides, 1 add/add) —
  the enumerable conflict set. The seed is an ancestor of the target,
  so one merge subsumes any per-version ladder.
- **The environment is partially proven.** Locally: GSD Core/Pi/Path/
  Atlas at their pins, Browser wrapper-only, Living Docs binary
  CI-only (sandbox egress blocks release assets), and the sandbox
  Python is 3.11 while the product requires 3.12 — full agents-md sync
  and the full test suite are CI-authoritative (research 0001).
  "Complete environment" is therefore a milestone output, not an
  assumption.

## Decision

- **Target pin:** upstream v4.1.3 =
  72a7b17208bc626a5b601f79cdeaea8294f2be57. Upstream main HEAD is an
  input to the continuous cadence (M6), not this migration's target.
- **Seven gated milestones**, each one executable issue, each ending
  at a recorded rollback point with 100% of its acceptance criteria
  proven before the next begins:
  - M0 [issue 0002](../issues/0002-m0-baseline-freeze-land-harness-and-arm-guardrails.md)
    — land the harness on main, freeze the baseline, arm guardrails.
  - M1 [issue 0003](../issues/0003-m1-upstream-import-merge-v4-1-3-and-resolve-conflicts.md)
    — merge v4.1.3 on a migration branch; resolve conflicts by class.
  - M2 [issue 0004](../issues/0004-m2-harness-convergence-regenerate-surfaces-and-revalidate.md)
    — regenerate surfaces from the overlay; revalidate bundle and CI.
  - M3 [issue 0005](../issues/0005-m3-environment-completion-native-binaries-and-fresh-clone-proof.md)
    — complete the environment by construction, with fresh-clone proof.
  - M4 [issue 0006](../issues/0006-m4-full-verification-production-suite-and-fork-dispositions.md)
    — full production verification; disposition fork-config failures.
  - M5 [issue 0007](../issues/0007-m5-cutover-gated-merge-to-main-with-verified-rollback.md)
    — gated cutover merge to main; post-merge verification.
  - M6 [issue 0008](../issues/0008-m6-continuous-cadence-upstream-tracking-and-pin-policy.md)
    — continuous cadence: tracking, pin policy, catalogue refresh.
- **Production guarantee (invariant for every milestone):**
  - R1 — origin/main stays green and deployable at all times;
    migration work lands on main only through gated PRs (M0 and M5).
  - R2 — No milestone starts until the previous milestone's exit gate
    evidence is recorded in its issue (continuous mandate, 100%
    criteria, zero red required checks at merge).
  - R3 — Every milestone ends at a recorded rollback point (branch/tag
    SHA in its issue); rollback is a revert or reset to that SHA,
    rehearsed at M5 before cutover relies on it.
  - R4 — Evidence is deterministic: pinned SHAs, named commands and
    CI run IDs per gate; tree diffs are recomputed (research 0003
    method), never eyeballed.
  - R5 — The environment is complete by construction: each milestone
    proves its slice with the repo's own verify scripts; machine-local
    state stays gitignored and is reproduced by the bootstraps.
- **Merge and convergence policy:** one merge of the target pin into
  the migration branch. Generated surfaces take the upstream tree and
  are regenerated from the tracked overlay in M2 (never hand-merged);
  shared config (.gitignore, ci.yml, bernstein.yaml, README.md,
  .gitattributes) is hand-merged preserving both intents; harness-owned
  files (foundation/, .agents/, harness scripts and workflows) are
  kept. Details and per-file proof live in the M1/M2 issues.

**Rejected alternatives:**

- *Big-bang straight onto main* — breaks R1/R3: production would carry
  unresolved conflicts and no intermediate rollback points.
- *Per-version ladder (merge every minor from v3.8.0 to v4.1.3)* —
  the seed is the target's ancestor, so one merge computes the same
  end state deterministically; intermediate landings are not
  production targets and would multiply conflict resolutions.
- *Target upstream main HEAD (62d1ad905…) instead of v4.1.3* — 42
  post-release commits with no release gate; the stability criterion
  (most stable complete open-source point) selects the tag. HEAD
  remains the M6 cadence input.
- *Fork-and-replace (fresh import, cherry-pick the harness)* —
  discards the deterministic merge evidence of research 0003 and
  turns a 10-path conflict set into an unmeasured reapplication.

## Consequences

**Easier / gained:**

- Production never stops being deployable: the seed stays live on main
  until the single gated cutover, and every step has a recorded way back.
- The merge surface is known before it is touched (10 paths at main
  HEAD; M1 recomputes against v4.1.3), and the end state is provable
  as "upstream tree + harness delta" by tree diff.
- The harness survives contact with three upstream quarters because
  convergence (M2) regenerates surfaces instead of patching them.

**Harder / accepted trade-offs:**

- One large merge commit is hard to review line-by-line; review shifts
  to the deterministic artifacts (overlap recomputation, tree-delta
  proof, per-milestone gates) instead of the raw diff.
- Python 3.12 sync/test proofs and native Browser/Living-Docs binaries
  depend on CI or an off-sandbox machine; M2–M4 evidence may cite CI
  run IDs where this sandbox cannot produce local proof.
- A sync imports NOTICE and TRADEMARKS.md (both added upstream after
  the seed): fork naming posture becomes a real decision (M6), even
  though the code licence is unchanged.
- Three pre-existing fork-configuration failures on PRs (dependency
  graph disabled, autosync secret, PR-labeler startup) are not
  migration-caused; M4 must disposition each (fix or accepted risk)
  so "production green" is unambiguous.

**Follow-ups:**

- M6 turns this one-off migration into the standing cadence; absorbing
  later releases reuses M1–M5 scaled per release, under a future ADR
  if the target policy changes.

## Verification

**Implementation impact:** this record, issues 0002–0008 in
foundation/issues/, the migration branch created in M1, the guardrails
in M0 (branch protection on main), the converged tree at cutover (M5),
and machine-local environment state completed in M3. Product code
changes only by importing the pinned upstream tree in M1.

**Verification criteria:**

- Each milestone closes only when every acceptance criterion in its
  issue is proven with the named command or CI run recorded there.
- R1 holds at every check: the origin/main pr-gate run is green before
  and after every landing (M0, M5) and the migration branch gate is
  green before cutover is requested (M4→M5).
- This ADR is fully verified when M5 records main at the migrated tip
  with a green post-merge gate run; until then it stands as the
  accepted plan and execution evidence accumulates in the issues.

# References

[1] [Bernstein upstream — sipyourdrink-ltd/bernstein](https://github.com/sipyourdrink-ltd/bernstein). Available at: https://github.com/sipyourdrink-ltd/bernstein. Accessed on: 2027-01-01.
[2] [Upstream v4.1.3 release](https://github.com/sipyourdrink-ltd/bernstein/releases/tag/v4.1.3). Available at: https://github.com/sipyourdrink-ltd/bernstein/releases/tag/v4.1.3. Accessed on: 2027-01-01.
[3] [Research 0002 — Upstream Bernstein comparison across milestones](../research/0002-upstream-bernstein-comparison-across-milestones.md). Repository-local research record.
[4] [Research 0003 — Origin-main to upstream diff catalogue](../research/0003-origin-main-vs-upstream-diff-catalogue.md). Repository-local research record.
