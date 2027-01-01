---
type: Architecture View
title: PR automation flow
description: How pull requests are planned, verified by reusable lego blocks cached by input hash, summarised in one gate comment, and merged automatically only under the automerge opt-in.
kind: component
timestamp: 2027-01-01T00:00:00Z
---

# PR automation flow

The merge path for every pull request touching the harness inputs.
Consult this when changing a pin, a bootstrap script, or a gate block.
Hand-maintained view: update it in the same change as any flow move.
Decision:
[ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md).

```mermaid
flowchart LR
    PR["Pull request<br/>(opened / updated / labelled)"]
    Plan["plan<br/>changed-only matrix<br/>from the diff"]
    LD["living-docs block<br/>advisory check + real gate<br/>on foundation/"]
    GSD["gsd-pins block<br/>pinned installs<br/>Core, Pi, Path, Atlas, Browser"]
    Gate["gate<br/>one verdict comment<br/>updated in place"]
    Auto["automerge<br/>opt-in label only<br/>merge commit"]
    Main["main<br/>green runs save blocks"]

    PR --> Plan
    Plan -->|"bundle or corpus changed"| LD
    Plan -->|"pins or bootstraps changed"| GSD
    Plan -->|"floor: never zero blocks"| LD
    LD --> Gate
    GSD --> Gate
    Gate -->|"green + automerge label<br/>same-repo, non-draft"| Auto
    LD -->|"success only"| Main
    GSD -->|"success only"| Main
    Main -->|"sha256-keyed cache blocks<br/>re-verified against pins"| LD
    Main -->|"sha256-keyed cache blocks<br/>re-verified against pins"| GSD
```

## Reading the flow

- **Plan first, changed-only:** the matrix reads the PR diff and runs a
  block only when its inputs changed (bundle, corpus, hooks, pin files,
  bootstrap scripts, or the workflows themselves). A cheap floor runs
  the living-docs block even when nothing matched, so a PR never
  verifies nothing.
- **Blocks are cached by input hash, saved only from green runs:** each
  block's key is the sha256 of its pin files and bootstrap script. A
  restored block is always re-verified against the pins before use —
  the cache accelerates, the pins remain the truth.
- **One verdict surface:** the gate job posts a single comment (updated
  in place) with per-block decisions, results, and lib tags, and fails
  the check on a red verdict.
- **Merging is opt-in per PR:** only the `automerge` label on a
  same-repo, non-draft PR merges automatically (merge commit), and only
  after a green gate.

Workflows: `.github/workflows/pr-gate.yml` (plan, gate, automerge),
`.github/workflows/block-living-docs.yml`,
`.github/workflows/block-gsd-pins.yml`, and the push-to-main callers
`.github/workflows/living-docs.yml` and `.github/workflows/gsd.yml`,
whose green runs on `main` are what build the reusable blocks.
