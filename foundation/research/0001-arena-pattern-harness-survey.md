---
type: Research
title: arena-pattern harness survey and sandbox install evidence
description: Survey of the arena-pattern template tree and the observed install outcomes in this workspace, including the Bernstein surface conflicts that forced the foundation adaptation.
status: Accepted
tags: [arena-pattern, gsd, installation, living-docs]
timestamp: 2027-01-01T00:00:00Z
---

# 0001. arena-pattern harness survey and sandbox install evidence

## Question

What exactly does `camillanapoles/arena-pattern` install (skills, pins,
scripts, hooks, workflows, bundle), which of its assumptions break
against this Bernstein workspace's existing surfaces, and what do the
pinned installs observably do inside this sandbox — so the adoption can
be configured for this environment with evidence instead of hope? This
note motivates
[ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md)
and
[ADR 0002](../adr/0002-composite-hooks-and-generated-agents-surfaces.md).

## Method

On 2027-01-01: read the template tree through the GitHub API and a
depth-1 clone (`gh repo clone camillanapoles/arena-pattern`); read its
`README.md`, `AGENTS.md`, constitution, ADRs 0001 to 0006, bootstrap and
verify scripts, hooks, and workflows; probed this workspace's
conflicting surfaces (`docs/index.md`, `.gitignore`, the agents-md
generator and its CI verify step, both tracked-`.sdd` CI assertions,
existing workflow action pins); ran both bootstraps for real in this
sandbox (Node v22.22.3, Python 3.11.2) and captured the verify matrix;
cloned the pinned Living Docs source at tag `v0.43.0` to read the exact
index and frontmatter canonicalisation the gate enforces. Sandbox
egress allows only `github.com`, `codeload.github.com`,
`api.github.com`, `registry.npmjs.org`, and `pypi.org`.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| The template is two pinned libraries in one clean pattern: Living Docs (pin `v0.43.0`, commit `07b214f410e73ba5ef33a15cf54c9e2637dcd42e`) with its corpus vendored under `.agents/skills/`, and five GSD tools pinned side by side — Core `v1.26.0`, Pi `v1.24.2`, Path `v1.7.1`, Atlas `v0.1.0-alpha.1`, Browser `v0.2.4`, each pin file stating tag, source commit, and npm package. | Template tree listing and pin files at the cloned revision | high |
| Upstream assumes the bundle root is `docs/`, but here `docs/index.md` is the MkDocs homepage and the product site owns the tree; `.gitignore` also reserves parts of it. Pointing `living-docs check` at `docs/` would scan the whole site as records. The bundle therefore sits at `foundation/` with `LIVING_DOCS_BUNDLE=foundation` threaded through scripts, hooks, and CI. | `docs/index.md` head; `.gitignore` docs entries; upstream constitution scope line | high |
| `AGENTS.md`, `CLAUDE.md`, and `CONVENTIONS.md` are generated surfaces: the generator reads curated overlays from `.sdd/agents-md/` and appends them as custom sections, and CI runs `bernstein agents-md verify`. Hand-edited harness rules would be overwritten and then failed by that verify step. `CLAUDE.md` is a regular generated file here, not upstream's symlink. | Generator source in `src/bernstein/core/knowledge/agents_md_generator.py`; verify step in `.github/workflows/ci.yml` | high |
| Arming `core.hooksPath=.githooks` (upstream behaviour, also done by the session hook) makes git ignore the pre-commit framework shim that `pre-commit install` puts in the git hooks directory (driven by `.pre-commit-config.yaml`). Upstream's hook verbatim would silently disable Bernstein's ruff/format gate — hence the composite hook. | `.pre-commit-config.yaml` header; upstream hook materialisation logic | high |
| This repo pins every GitHub Action by full commit SHA with a version comment, while the template references major-version tags. The adopted workflows reuse the SHAs already in use here for checkout, cache, setup-node, and github-script, with `persist-credentials: false` on checkout. | Existing workflows under `.github/workflows/` | high |
| The pinned `living-docs` binary cannot be installed in this sandbox: the release-asset download fails with a TLS reset to the asset host (curl exit 35), the npm package is a shim to the same asset, and no Rust toolchain exists here. The npm shim installs successfully but fails on its first run here (runtime fetch failed), so the adapted bootstrap probes `--version` after install and removes a non-running shim instead of letting it shadow the offline fallback. The vendored corpus, the advisory fallback checker, and the CI hard gate are the working path — the same degradation upstream recorded for the Arena sandbox. | Direct download attempt and bootstrap run, 2027-01-01; toolchain probe | high |
| GSD installs on Node v22.22.3 (below the declared Node 24 lines): Core installed and its payload version equals the pin; Pi's full install failed at its browser-binary postinstall (certificate verification against the asset host) and the script's `--ignore-scripts` fallback then verified `gsd --version` at the pin; Path installed and wrote its payload version to two locations, both at the pin; Atlas installed, reported the pin version, warned `EBADENGINE` for Node >= 24.16, and ran its `init`; Browser installed wrapper-only because its native-binary download hit the same blocked host. | `bash scripts/bootstrap-gsd.sh` output, 2027-01-01 (research 0001 method) | high |
| The verify matrix after installation reads: Core OK, Pi OK, Path OK, Atlas OK, Browser DEGRADED (native binary missing), Living Docs MISSING (not installed). No MISMATCH anywhere — every present artifact matches its pin. | `bash scripts/verify-gsd.sh` output | high |
| The gate's canonical shapes are mechanical and readable from the pinned source: index preambles survive above the first heading or listing row; ADRs partition Active/Superseded, issues Open/Closed (with the Open heading emitted even when empty), research is flat, views sort by `kind` rank then filename; frontmatter serialises in a fixed key order with sorted `tags` and quoting when a value contains a colon-space or a space-hash. This bundle's indexes and frontmatter were authored to those shapes byte-for-byte; the first binary-backed run can still normalise, and its diff is authoritative. | Pinned source cloned at `v0.43.0`: index rows, preamble, and canonical serialisation modules | medium |
| Committing an agents-md overlay is currently impossible without a CI carve-out: two steps in `.github/workflows/ci.yml` (an assert and an autofix purge) treat every tracked `.sdd` path as forbidden. Both now exclude exactly the overlay pattern via pathspec; all other runtime paths remain forbidden. | `.github/workflows/ci.yml`, tracked-`.sdd` steps | high |
| GSD Core's local installer writes machine-local settings to its own local settings file, not the tracked `.claude/settings.json`, so the harness wiring file carries only the Living Docs session hooks and generated trees stay ignored under the new `.claude/*` rule with the single settings exception. | Observed `.claude/` tree after bootstrap (names only; generated stays uncommitted) | high |

## Implications

- Adopt the template's pin, bootstrap, and gate machinery unchanged in
  substance, but place the bundle at `foundation/`, make the pre-commit
  hook composite, carry harness rules through the tracked overlay, and
  SHA-pin the workflows in house style →
  [ADR 0001](../adr/0001-adopt-arena-pattern-harness-at-foundation-bundle.md)
  and
  [ADR 0002](../adr/0002-composite-hooks-and-generated-agents-surfaces.md).
- Treat this sandbox's two uninstalled binaries (Living Docs, Browser
  native) as documented DEGRADED/MISSING states, not failures to hide:
  `scripts/verify-gsd.sh` stays the truthful matrix, and machines with
  release access run the same bootstraps to completion.
- Upstream's own ADRs and research remain the evidence base for the
  template-level choices; this workspace's trail cites them instead of
  restating them, consistent with one home per fact.

## Open Questions

- Outside-sandbox verifications, to run where release assets are
  reachable: install the Living Docs binary at the pin and confirm
  `living-docs check foundation` green (normalising indexes if the
  binary demands it); complete the Browser native-binary install; run
  Atlas indexing (`build`) under Node >= 24.16; exercise Pi's browser
  features past the `--ignore-scripts` fallback. Suggested follow-up
  issue, owner to be assigned by maintainers.
- Branch protection: requiring the `gate` check on `main` is a manual
  repository setting (as upstream notes for its own template); it is
  not applied by any file in this change.
- Should `lib/<name>@<version>` tags be cut for the two libraries on
  `main` at first merge, naming their pin composition? Deferred to the
  maintainers at merge time.

# References

[1] [arena-pattern — camillanapoles/arena-pattern](https://github.com/camillanapoles/arena-pattern). Available at: https://github.com/camillanapoles/arena-pattern. Accessed on: 2027-01-01.
[2] [Living Docs — ejklock/living-docs-skill](https://github.com/ejklock/living-docs-skill). Available at: https://github.com/ejklock/living-docs-skill. Accessed on: 2027-01-01.
[3] [GSD Core — open-gsd/gsd-core](https://github.com/open-gsd/gsd-core). Available at: https://github.com/open-gsd/gsd-core. Accessed on: 2027-01-01.
[4] [GSD Pi — open-gsd/gsd-pi](https://github.com/open-gsd/gsd-pi). Available at: https://github.com/open-gsd/gsd-pi. Accessed on: 2027-01-01.
[5] [GSD Path — open-gsd/gsd-path](https://github.com/open-gsd/gsd-path). Available at: https://github.com/open-gsd/gsd-path. Accessed on: 2027-01-01.
[6] [GSD Atlas — open-gsd/gsd-atlas](https://github.com/open-gsd/gsd-atlas). Available at: https://github.com/open-gsd/gsd-atlas. Accessed on: 2027-01-01.
[7] [GSD Browser — open-gsd/gsd-browser](https://github.com/open-gsd/gsd-browser). Available at: https://github.com/open-gsd/gsd-browser. Accessed on: 2027-01-01.
