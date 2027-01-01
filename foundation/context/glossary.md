---
type: Context
title: Glossary
description: Terms of the harness foundation — including where memory, method, insight, troubleshooting, and anti-patterns are recorded.
tags: [context, glossary, vocabulary]
timestamp: 2027-01-01T00:00:00Z
---

# Glossary

Single home for every term the foundation bundle uses. Domain entities
of the harness itself get their own record under `foundation/context/`;
this file is the bundle's general vocabulary plus the
knowledge-recording map below. Bernstein product vocabulary stays in
Bernstein's own documentation homes; this glossary does not duplicate it.

## Where knowledge lives (the memory map)

The foundation's mandate: everything an agent learns about the harness
is **recorded in the repo, in the same change, in its designated home**
— never left only in chat. Each kind of knowledge has exactly one home:

| Knowledge | Home | Recorded as |
|---|---|---|
| **Memory** (what governs us now) | The whole `foundation/` bundle: constitution → PRD → ADR → issues → code, fed by research | The trail itself; read via `living-docs read records` (or the indexes) before deciding |
| **Method** (how something was done, reproducibly) | The active issue's Plan + research Method section | Steps against named versions/tools/dates, with proof commands |
| **Insight** (a choice and why) | Issue Decision section (cheap to reverse) or ADR Context/Decision (expensive) | The choice, the rejected option, and the reason — same session |
| **Troubleshoot** (a failure, diagnosed) | Research Findings row + link from the issue/ADR it unblocked | Symptom, evidence, cause, confidence — see research 0001 |
| **Anti-pattern** (a named way to fail) | ADR Rejected alternatives + constitution Non-negotiables | The banned move and the failure it caused |
| **Execution workflow** (plans/tasks state) | GSD and Bernstein run state (generated, gitignored) | Pinned tools drive it; never a second memory — decisions still land in this bundle |
| **Product knowledge** (Bernstein itself) | Bernstein's existing documentation homes outside this bundle | Unchanged by this foundation; cross-reference, never duplicate |

## Terms

| Term | Definition |
|---|---|
| Bundle | The `foundation/` tree of OKF records rooted at `foundation/index.md` (carrying `okf_version: "0.1"`). |
| Record | One markdown file with OKF frontmatter answering exactly one question (see the constitution's trail). |
| Home | The single file where a fact lives; everything else links to it. "One home per fact." |
| Pin | The exact upstream version fixed in one pin file under `.agents/` — the only place that tool's version is stated. |
| Vendored corpus | The derived copy of the pinned Living Docs skills under `.agents/skills/`; refreshed from the pin, never edited in place. |
| Generated surface | A file rendered by `bernstein agents-md sync` (the AGENTS/CLAUDE/CONVENTIONS family and cursor rules). Edited only via overlays plus sync, never by hand. |
| Overlay | A curated markdown file under `.sdd/agents-md/` that becomes one custom section of every generated surface. Tracked configuration — the sole tracked exception under `.sdd/`. |
| Slim stub | Upstream's on-disk `SKILL.md` router; the full rules/templates it points to travel inside the CLI binary normally, and on disk here. |
| Doc-gate | The living-docs half of `.githooks/pre-commit`, running `living-docs check` over the bundle; fail-open locally, hard in CI. |
| Composite hook | This repo's `.githooks/pre-commit`: delegates to the pre-commit framework shim first, then runs the doc-gate. Neither gate is lost when `core.hooksPath` is armed. |
| Fallback checker | `scripts/check-bundle-fallback.py` — advisory subset validation for binary-less environments; never the authority. |
| Fail-open | A gate that skips with a notice (exit 0) when its tool is absent, instead of blocking — enforcement moves to CI. |
| GSD Core | The spec-driven phase-loop framework installed into a host runtime by its own official installer (pinned in its pin file under `.agents/`); upstream forbids copying its source agents/commands raw. |
| GSD Pi | The standalone local-first coding agent binary (gsd) from the gsd-pi project; database-authoritative state with markdown projections. |
| GSD Path | The disk-backed gated pipeline installed per host by its official installer (pinned in its pin file under `.agents/`); its state here is gitignored execution scratch. |
| GSD Atlas | The alpha codebase-map tool (CLI + MCP + Skill) serving cited answers from a derived, regenerable index; indexing requires Node >= 24.16. |
| GSD Browser | The native single-binary browser automation CLI (CDP); its npm package is a wrapper whose postinstall fetches the sha256-verified binary. Wrapper-only installs are DEGRADED. |
| GSD stack | The five pinned GSD projects composed as one sequential loop with Bernstein as this repo's orchestrator — Atlas orients, Path governs, Bernstein orchestrates, Core executes GSD-shaped work, Pi runs standalone, Browser verifies — closed by the bundle. |
| Authority (state) | Which artifact wins when representations disagree: modeled markdown for GSD Core alone, the database for GSD Pi, `.sdd/` runtime files for Bernstein runs. One authority per state directory; commit before switching tools. |
| Generated install tree | The per-runtime files an installer writes from a pin (large, derived) — gitignored and regenerated by the bootstrap, never committed. |
| On-demand install | Installing a pinned tool only when needed, via `scripts/bootstrap-gsd.sh` from the pin files under `.agents/`, then confirming with `scripts/verify-gsd.sh`. |
| Lego block | A reusable CI unit (reusable workflow): the living-docs check or the gsd-pins smoke, independently green/red, composed by callers. |
| Gate (PR) | The single verdict surface of `pr-gate`: changed-only plan, block results, one updated-in-place comment; green/red decides mergeability. |
| Cache lock | The rule that reusable blocks enter the pool only from green runs on `main`, keyed by sha256 of inputs and re-verified against pins on restore. |
| Automerge opt-in | Per-PR consent via the `automerge` label: merge automatically (merge commit) after a green gate, same-repo non-draft PRs only. |
| Lib tag | Annotated git tag `lib/<name>@<version>` on `main` naming a library block composition (its Living Docs or GSD pin state). |
