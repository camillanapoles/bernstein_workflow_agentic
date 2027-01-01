---
type: ADR
title: Adopt the arena-pattern harness with the bundle at foundation/
description: Install Living Docs, the five pinned GSD tools, and the lego-block PR gate from arena-pattern into this Bernstein workspace, with the living bundle at foundation/ because docs/ is the MkDocs site.
owner: bernstein-workflow maintainers
status: Accepted
tags: [agents, foundation, governance, harness, living-docs]
timestamp: 2027-01-01T00:00:00Z
---

# 0001. Adopt the arena-pattern harness with the bundle at foundation/

## Context

This workspace is the Bernstein repository, which orchestrates CLI coding
agents deterministically. Agent work inside it needs a governed harness:
one discipline for recording decisions, pinned auxiliary tools installed
reproducibly, and a CI gate that refuses drift. The harness pattern
already exists as a reusable template,
[arena-pattern](https://github.com/camillanapoles/arena-pattern): Living
Docs governance vendored under `.agents/skills/` at a single pin, five
GSD tools pinned the same way, bootstrap and verify scripts, session and
pre-commit hooks, and a lego-block PR gate (its ADRs 0001 to 0006).
Evidence for every adopted piece, surveyed in this repo on 2027-01-01:
[research 0001](../research/0001-arena-pattern-harness-survey.md).

Forces that shape the adoption here, none of which the template faced:

- In this repo `docs/` is the MkDocs site (`docs/index.md` is its
  homepage), and `.gitignore` already reserves parts of it. The upstream
  bundle root cannot be `docs/` without breaking the site and scanning
  hundreds of product pages as records.
- `AGENTS.md` and its sibling surfaces are **generated** by
  `bernstein agents-md sync`; hand-authored rule files would be
  overwritten and would fail the CI verify step.
- The sandbox egress allows `github.com` and the npm registry but not
  release-asset hosts, so the pinned `living-docs` binary and the GSD
  Browser native binary cannot be downloaded here (research 0001,
  findings 6 and 7). Upstream already designs for exactly this: vendored
  skills on disk, a fail-open local gate, a hard gate in CI.

## Decision

We will adopt the arena-pattern harness as the foundation of this
workspace, configured for Bernstein's surfaces:

- **Bundle root: `foundation/`** (`LIVING_DOCS_BUNDLE=foundation`
  everywhere: hooks, bootstraps, CI). Constitution, ADRs, issues,
  research, architecture views, and context live there and nowhere else.
  Bernstein's `docs/` remains the MkDocs site untouched.
- **Skills and pins, single-home as upstream:** the full vendored corpus
  of the four Living Docs skills under `.agents/skills/` (plural) at the
  pin in `.agents/living-docs.version`, and one pin file per GSD tool —
  `.agents/gsd-core.version`, `.agents/gsd-pi.version`,
  `.agents/gsd-path.version`, `.agents/gsd-atlas.version`, and
  `.agents/gsd-browser.version` — each stating tag, source commit, and
  package. Nothing restates a version anywhere else.
- **Install on demand, from the pins:** `scripts/bootstrap-living-docs.sh`
  (binary via verified release asset, npm shim, or Cargo; corpus refresh
  with `--refresh-skills`) and `scripts/bootstrap-gsd.sh` (official
  installers and pinned npm prefixes for the five tools), with
  `scripts/verify-gsd.sh` as the pin-vs-installed matrix. Generated
  install trees and GSD workflow state are gitignored, never committed.
- **Gate in CI, fail-open locally:** the lego blocks
  `.github/workflows/block-living-docs.yml` and
  `.github/workflows/block-gsd-pins.yml` run under
  `.github/workflows/pr-gate.yml` (changed-only plan, one verdict
  comment, opt-in `automerge` label), with Actions pinned by commit SHA
  in this repo's house style. Locally the doc-gate skips with a notice
  when no binary resolves; `scripts/check-bundle-fallback.py` gives an
  advisory signal for the same facts.
- **The bundle is the sole decision memory.** GSD tools own execution
  workflow state only (generated, gitignored); durable decisions and
  evidence land in `foundation/` in the same change. In this repo
  Bernstein remains the orchestrator; the GSD stack is auxiliary.

**Rejected alternatives:**

- *Bundle at `docs/` as upstream* — collides with the MkDocs site: the
  real check would scan the whole site, the homepage lacks the bundle
  marker, and ignored research paths would silently drop records.
- *Copying upstream's bundle records as our own history* — the upstream
  ADRs decide the template repo's history, not this workspace's. We cite
  them as external evidence and author this repo's own trail.
- *Committing installed trees or binaries for convenience* — they are
  platform-specific, large, and regenerated from the pins; committing
  them forks the pin truth.
- *Installing unpinned tools per developer habit* — replication stops
  being mechanical and the verify matrix becomes meaningless.

## Consequences

**Easier / gained:**

- Any agent in this repo loads the same discipline from
  `.agents/skills/` on disk — no binary, network, or per-harness setup.
- Replication is mechanical: copy the pins, scripts, and hooks, run the
  bootstraps, verify against the matrix.
- Decisions about the harness itself (including this one) are recorded
  where future agents will look, with the gate refusing drift in indexes
  and pins.

**Harder / accepted trade-offs:**

- Our bundle root differs from upstream's `docs/`. Anyone comparing with
  the template must apply the `LIVING_DOCS_BUNDLE=foundation` mapping;
  it is stated in the constitution, this ADR, and every script header.
- In egress-restricted environments two binaries stay uninstalled
  (the Living Docs binary and the Browser native binary) until run on a
  machine with release access; the harness degrades as designed and CI
  still gates.

**Follow-ups:**

- On any pin bump: re-vendor or re-bootstrap at the new pin, run
  `living-docs manage index` and `living-docs manage fmt` where the
  binary exists, and confirm `living-docs check foundation` green — as a
  new issue, never by rewriting history.

## Verification

**Implementation impact:** `foundation/`, `.agents/`, `.living-docs/hooks/`,
`.githooks/pre-commit`, `.claude/settings.json`, `.gitattributes`,
`scripts/bootstrap-living-docs.sh`, `scripts/bootstrap-gsd.sh`,
`scripts/verify-gsd.sh`, `scripts/check-bundle-fallback.py`,
`.github/workflows/block-living-docs.yml`,
`.github/workflows/block-gsd-pins.yml`, `.github/workflows/living-docs.yml`,
`.github/workflows/gsd.yml`, `.github/workflows/pr-gate.yml`.

**Verification criteria:**

- `scripts/verify-gsd.sh` reports every present install at its pin
  (OK, or the documented DEGRADED/MISSING sandbox states only).
- `python3 scripts/check-bundle-fallback.py foundation` exits 0 here;
  `living-docs check foundation` exits 0 in CI.
- `scripts/bootstrap-living-docs.sh --dry-run` prints the foundation
  plan and changes nothing.

# References

[1] [arena-pattern — camillanapoles/arena-pattern](https://github.com/camillanapoles/arena-pattern). Available at: https://github.com/camillanapoles/arena-pattern. Accessed on: 2027-01-01.
[2] [Living Docs — ejklock/living-docs-skill](https://github.com/ejklock/living-docs-skill). Available at: https://github.com/ejklock/living-docs-skill. Accessed on: 2027-01-01.
