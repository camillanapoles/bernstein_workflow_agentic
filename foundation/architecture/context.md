---
type: Architecture View
title: System context
description: How Bernstein, the harness foundation bundle, vendored skills, composite hooks, bootstraps, GSD tools, and the CI gate fit together in this workspace.
kind: context
timestamp: 2027-01-01T00:00:00Z
---

# System context

What talks to what in this workspace's development environment. Consult
this when adding a harness, a hook, a script, an agent surface, or a CI
step. Hand-maintained view: update it in the same change as any
structural move. Decisions:
[ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md)
and
[ADR 0002](../adr/0002-composite-hooks-and-generated-agents-surfaces.md);
evidence:
[research 0001](../research/0001-arena-pattern-harness-survey.md).

```mermaid
flowchart LR
    subgraph Session["Authoring session"]
        Agent["Agent harness<br/>(Arena, Claude Code, Codex, …)"]
        Surfaces["Generated agent surfaces<br/>AGENTS.md and siblings"]
        Overlay["Tracked overlay<br/>.sdd/agents-md/"]
        Skills[".agents/skills/<br/>(living-docs corpus, vendored)"]
        Bundle["foundation/ bundle<br/>records + indexes"]
        Hook[".githooks/pre-commit<br/>composite: framework + doc-gate"]
        Framework["pre-commit framework<br/>(Bernstein lint/format)"]
    end
    Bernstein["Bernstein orchestrator<br/>(bernstein.yaml)"]
    BootstrapLD["scripts/bootstrap-living-docs.sh<br/>(pin: .agents/living-docs.version)"]
    BootstrapGSD["scripts/bootstrap-gsd.sh<br/>(pins: .agents/gsd-*.version)"]
    CLI["living-docs CLI<br/>(pinned binary, not committed)"]
    GSD["GSD tools<br/>(generated local trees, gitignored)"]
    CI["GitHub Actions<br/>(pr-gate lego blocks)"]

    Overlay -->|"bernstein agents-md sync"| Surfaces
    Surfaces --> Agent
    Skills --> Bundle
    Agent --> Bundle
    Hook --> Framework
    Hook -->|"living-docs check foundation"| CLI
    Bernstein -->|"reads constitution as context"| Bundle
    BootstrapLD -->|"installs pinned"| CLI
    BootstrapLD -->|"re-vendors + arms"| Skills
    BootstrapLD -->|"arms"| Hook
    BootstrapGSD -->|"official installers, local"| GSD
    GSD -->|"execution evidence"| Bundle
    CLI -->|"validates"| Bundle
    CI -->|"installs pin + checks"| CLI
    CI -->|"smoke-verifies pins"| BootstrapGSD
```

The agent reads its rules from the generated surfaces (whose harness
section is authored in the tracked overlay), loads the discipline from
the vendored skills, and records work in the bundle. Bernstein reads
the constitution as task context. The CLI validates the bundle; the
bootstraps install the pinned tools and arm the hooks; CI repeats the
installs as the hard gate. Placement and enforcement rationale:
[ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md).
