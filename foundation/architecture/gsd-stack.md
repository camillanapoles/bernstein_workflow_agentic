---
type: Architecture View
title: GSD stack sequential flow
description: How the five pinned GSD projects compose into one activity loop in this workspace — Atlas orients, Path governs, Bernstein orchestrates, Core executes GSD-shaped work, Pi runs standalone, Browser verifies — closed by the foundation bundle.
kind: component
timestamp: 2027-01-01T00:00:00Z
---

# GSD stack sequential flow

The five pinned tools plus this repo's own orchestrator as one loop.
Consult this when choosing which tool an activity needs next. Decision:
[ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md);
evidence:
[research 0001](../research/0001-arena-pattern-harness-survey.md).
Hand-maintained view: update it in the same change as any sequence move.

```mermaid
flowchart LR
    Atlas["1 · GSD Atlas<br/>orient — cited map<br/>(alpha, derived index)"]
    Path["2 · GSD Path<br/>govern — gated pipeline<br/>(resumable state)"]
    Bernstein["3 · Bernstein<br/>orchestrate — deterministic<br/>scheduler (this repo)"]
    Core["4 · GSD Core<br/>execute — phase loop<br/>(GSD-shaped work)"]
    Pi["5 · GSD Pi<br/>standalone sessions<br/>(local-first agent)"]
    Browser["6 · GSD Browser<br/>verify — CDP evidence<br/>(native binary)"]
    Bundle["Foundation bundle<br/>foundation/ — decisions + evidence<br/>(sole memory)"]
    Atlas -->|"where/what/impact<br/>before touching code"| Path
    Path -->|"approved milestone"| Bernstein
    Bernstein -->|"spawned tasks<br/>in worktrees"| Browser
    Bernstein -->|"GSD-shaped milestone"| Core
    Core -->|"session rounds"| Pi
    Pi -->|"UI-affecting change"| Browser
    Browser -->|"screenshots + flows<br/>as gate evidence"| Path
    Path -->|"close-out records"| Bundle
    Core -->|"decisions"| Bundle
    Bernstein -->|"run lineage + records"| Bundle
    Bundle -->|"rules for next activity"| Atlas
```

## Reading the loop

- **Atlas first, always available, never authoritative:** answers where
  things are and what depends on them, citing code and records. Its
  index is regenerable; the bundle it cites stays the memory.
- **Path only when milestone-shaped:** idea to ship gates. Trivial fixes
  may skip it — with the reason recorded in the issue.
- **Bernstein is this repo's orchestrator.** GSD Core is the default
  executor only for work already shaped as a GSD milestone; Pi is the
  alternative session runner. Never two authorities on one state
  directory; commit before switching tools.
- **Browser closes UI-affecting work with evidence**, which re-enters
  the gate instead of living in chat logs.

## Authority per stage

| Stage | Owns (state) | Never owns |
|---|---|---|
| Atlas | derived index in user dirs | decisions, tracked state |
| Path | pipeline scratch (gitignored) | durable decisions |
| Bernstein | run state under `.sdd/` (gitignored) | harness decisions (they land in the bundle) |
| Core | modeled markdown workflow state | the bundle's records |
| Pi | database state (gitignored) | the bundle's records |
| Browser | nothing (stateless binary) | state of any kind |
| Bundle (`foundation/`) | every durable decision and evidence link | — |

Pins and install truth live in the pin files under `.agents/` and in
`scripts/verify-gsd.sh`; the tracked tree carries only the replication
pattern — installs are on demand per machine.
