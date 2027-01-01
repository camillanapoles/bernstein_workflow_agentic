---
type: Constitution
title: bernstein-workflow Foundation Constitution
description: Foundational scope, record model, and non-negotiables for the arena-pattern harness foundation in this Bernstein workspace.
owner: bernstein-workflow maintainers
status: Ratified
timestamp: 2027-01-01T00:00:00Z
---

# bernstein-workflow Foundation Constitution

<!-- Singular file — no NNNN prefix, not listed as a concept in any index.md.
     It is the bundle's root of trace. Ratified by issue 0001. -->

## Product

This repository is **Bernstein**, a deterministic orchestrator for CLI
coding agents. This bundle is the **harness foundation** for work inside
this workspace: the agentic orchestration harness adopted from
`arena-pattern` — Living Docs governance, the five pinned GSD tools, and
the lego-block PR gate — installed here and configured for Bernstein's
existing surfaces (generated agent files, MkDocs site, pre-commit
framework, experiment-grade CI). Bernstein's own product documentation
stays where it already lives; this bundle is the decision memory for how
agents in this repo are governed, equipped, and gated. Adopted by
[ADR 0001](adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md);
the composite-hook and generated-surfaces adaptation is
[ADR 0002](adr/0002-composite-hooks-and-generated-agents-surfaces.md).

## Scope Boundaries

**In scope:**

- Project-local agent skills, installed at `.agents/skills/` (plural) from
  a pinned upstream release — see
  [ADR 0001](adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md).
- The five GSD tools pinned single-home under `.agents/` and installed on
  demand by `scripts/bootstrap-gsd.sh`, verified by `scripts/verify-gsd.sh`.
- The `foundation/` living-docs bundle: constitution, ADRs, issues,
  research, architecture views, and context — the harness foundation's
  memory. Bernstein's `docs/` tree is the MkDocs site and is **not** a
  living-docs bundle (ADR 0001).
- Governance hooks: the composite `.githooks/pre-commit` (pre-commit
  framework delegation plus the fail-open Living Docs gate), the session
  hooks under `.living-docs/hooks/`, and the wiring in
  `.claude/settings.json` — see
  [ADR 0002](adr/0002-composite-hooks-and-generated-agents-surfaces.md).
- Reproducible bootstrap and refresh for both libraries (Living Docs and
  GSD), driven by the single-home pins under `.agents/`.
- The lego-block PR gate in `.github/workflows/pr-gate.yml` and its
  reusable blocks, gated on this bundle and the pins.
- The harness section of the generated agent surfaces, authored once as
  the overlay `.sdd/agents-md/arena-pattern-harness.md` and materialised
  by `bernstein agents-md sync` (ADR 0002).

**Explicitly out of scope:**

- Bernstein application code under `src/bernstein/`. This foundation is
  the harness and governance layer only; it changes no product behaviour.
- Migrating Bernstein's existing product records (for example
  `docs/decisions/` and the architecture tree) into this bundle. Those
  remain the product's homes; this bundle governs the harness foundation,
  and the two never duplicate one fact.
- Committing any pinned binary, generated install tree, or GSD workflow
  state. Installations are regenerated from the pins, on demand.
- Replacing Bernstein's orchestrator with any GSD tool. GSD tools are
  auxiliary execution aids beside Bernstein, never its successor here.

**Phase boundaries:**

- Phase 1: this adoption — skills, pins, hooks, bundle, bootstraps, CI
  gate, agent-surfaces overlay — recorded by
  [issue 0001](issues/0001-install-arena-pattern-orchestration-harness.md).
- Phase 2: the first real harness work executed under these rules fills
  the bundle with product-era records; template-era survey records stay
  as the adoption evidence.

## Data Model / Schema Foundation

The persisted entities of this foundation are the record types of the doc
trail and the repository files that carry them. Every record is a markdown
file with OKF frontmatter (`type`, `title`, `description`, `status`,
`timestamp`), lives in exactly one directory, and is reachable from that
directory's `index.md`.

```mermaid
erDiagram
    CONSTITUTION ||--o{ ADR : "grounds"
    CONSTITUTION ||--o{ PRD : "grounds (optional)"
    ADR ||--o{ ISSUE : "spawns"
    RESEARCH ||--o{ ADR : "evidence for"
    ISSUE ||--o{ CODE : "implemented by"
    VIEW ||--o{ CODE : "describes"
    CONTEXT ||--o{ ADR : "vocabulary for"
```

The trail is `constitution → PRD (optional) → ADR → issues → code`, fed by
dated research notes and kept honest by living architecture views. Each
pin file under `.agents/` is the single home of one tool's upstream
version; the vendored skill corpus under `.agents/skills/` is a derived
copy of the Living Docs pin and is refreshed from it, never edited in
place.

## Non-negotiables

- **One home per fact, and that home is indexed.** Every concept,
  decision, or requirement lives in exactly one file, reachable from an
  `index.md`. No orphans, no duplicated prose — cross-reference instead.
  (`foundation/index.md` is the bundle root and carries
  `okf_version: "0.1"`; type indexes carry none.)
- **A material decision ships with its record.** Write an ADR when a
  future reader would pay to rediscover *why* this was chosen over the
  alternatives. Otherwise the choice goes in the active issue's Decision
  section, in the same session it is made. When in doubt, it is an issue.
- **Memory is recorded where it belongs, in the same change.** Method,
  insight, troubleshooting findings, and anti-patterns have designated
  homes — see the mapping in [context/glossary.md](context/glossary.md).
  Knowledge that lives only in chat history does not exist.
- **Edit in place, retire with `Deprecated`, never delete.** Version
  control keeps the history. A record that sets `Superseded`/`Deprecated`
  stays readable; no record file is ever removed.
- **No structural change without its doc.** New module, moved files,
  schema change, new data flow → update the relevant record *and its
  diagram* in the same change. No "document it later."
- **Pin every external tool and skill.** Versions change here only
  through the pin files under `.agents/`; never track an upstream `main`
  branch. No platform binary and no generated install tree is committed
  to this repository.
- **Docs-first.** Author the body in this repo before publishing to any
  tracker or wiki. The repo file is the source of truth; external copies
  are mirrors.
- **One authority per state directory.** GSD workflow state belongs to
  exactly one tool at a time (modeled markdown under GSD Core, the
  database under GSD Pi); commit before switching tools. This bundle is
  always the decision memory; tool state is generated scratch.
- **Bernstein surfaces keep their owners.** `docs/` stays the MkDocs
  site. The generated agent files (`AGENTS.md`, `CLAUDE.md`,
  `CONVENTIONS.md`) are edited only through the overlays under
  `.sdd/agents-md/` plus `bernstein agents-md sync`. Runtime state under
  `.sdd/` is never committed — the agents-md overlays are the sole
  exception, carved out in CI.
- **Artifacts in English.** Code, documentation, and commit messages are
  in English; conversation follows the user's language.

## Amendment Log

Amendments are appended here as `## Amendment N — YYYY-MM-DD: summary`; the sections above are not edited once ratified.

## Amendment 1 — 2027-01-01: initial ratification

Ratified by
[issue 0001](issues/0001-install-arena-pattern-orchestration-harness.md),
which also records the installation method and the decisions taken along
the way. Evidence:
[research 0001](research/0001-arena-pattern-harness-survey.md).
