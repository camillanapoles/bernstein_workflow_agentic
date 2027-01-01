---
type: Research
title: Origin-main to upstream diff catalogue
description: Deterministic complete inventory of the diff from origin main (v3.7.1 seed) to upstream main, clustered by code map, reconciling removed, replaced, new and edited paths by blob hash.
status: Accepted
tags: [bernstein, diff, inventory, upstream]
timestamp: 2027-01-01T00:00:00Z
---

# 0003. Origin-main to upstream diff catalogue

## Question

Mandate (2027-01-01): deterministically validate and completely itemise
the diff from this repository's origin/main to upstream
[sipyourdrink-ltd/bernstein](https://github.com/sipyourdrink-ltd/bernstein)
`main`, catalogued by code-map area: what was removed, what was replaced
by what, what is new (grouped in clusters), what was edited, and how the
changes correlate — including the impact on each seed subsystem. This
note is the evidence record for any future sync decision; it makes none.

## Method

Single source of truth (SSOT): pinned git trees and blob objects — no
artifact named for an SSOT/evidence plugin exists in either tree
(searched both trees for the string; the upstream org's repository list
contains no such repository either; the in-tree evidence machinery is
itself part of the diff, see Findings). Every number below is computed
from the two pinned trees and is reproducible with the commands here
(git 2.39.5):

- Base (this repo origin/main): bcdc278607b5b9fe1a5da5d96c32d40d55813894 — v3.7.1, 2026-07-18; 5,517 files.
- Target (upstream `main`, fetched 2027-01-01): 62d1ad905b908337cbe96d5a04ab78cc66679708 — 2026-12-29; 8,161 files.

```text
git diff --name-status -M40% <base> <target>     # similarity renames at 40%
git diff --numstat -M40% -z <base> <target>      # per-file line churn
git ls-tree -r -z <base> ; git ls-tree -r -z <target>   # path -> blob hash
```

Two independent classifications were cross-validated: (1) git
name-status with rename detection at 40% similarity (-M40%); (2) a
blob-hash classification over both trees — same path and same hash means
unchanged; same path, different hash means edited in place; base-only
path whose blob survives at a target-only path means an exact-content
move; base-only path whose blob appears nowhere at target means removed
content; target-only path whose blob exists nowhere at base means new
content. Code-map clustering is a deterministic path rule: under
src/bernstein the cluster is the package (three segments, four for
core subpackages); under docs, tests, .github and .bernstein it is the
second segment; elsewhere the first two segments; top-level files form
the root cluster. Reconciliation identities checked and passing:
target-only paths = additions + renames (2,843 = 2,822 + 21);
base-only paths = deletions + renames (199 = 178 + 21); common paths =
modified + type-changed + unchanged (5,318 = 2,394 + 0 + 2,924); both
blob classifications sum exactly to their path sets; exact-content
moves agree between the two methods (4 of 4).

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| The diff is overwhelmingly additive: 5,517 → 8,161 files (net +2,644, +47.9%). Of 2,843 target-only paths, 2,825 carry brand-new content (99.4%), 14 are copies of surviving content and 4 are exact moves. Of 5,318 carried paths, 2,394 were edited in place (45.0%) and 2,924 are byte-identical (55.0%). Line churn totals +913,112 / −98,379 (9.3 to 1), with 60 binary-diff entries. Name-status entries: A 2,822, D 178, M 2,394, R 21, T 0 (5,415 total); all reconciliation identities pass (Method). | Tree listings, name-status and blob classification | high |
| Removed is small and specific: only 199 base paths (3.6% of the seed tree) are absent at target, and 195 of them have content nowhere at target. Whole depth-2 areas removed: docs/blog, docs/demo, plans/templates, scripts/archive, tests/observability, tests/plugins, tests/security. Whole depth-3 areas removed: docs/_internal/ci, docs/_internal/mcp, docs/_internal/operations, packages/vscode/webview-ui, src/bernstein/dashboard, tests/fixtures/glitchtip, tests/unit/sweep. Named removals: the served dashboard package (src/bernstein/dashboard, 4 files incl. vendored Alpine/Tailwind), the simulated demo assets under docs/demo (4 files, incl. the 2.0 MB demo.gif), the six docs/blog posts, the five scripts/archive maintenance scripts, and the sonar/glitchtip/telegram observability stack (7 workflows, 2 scripts, 5 docs — the v3.8.4 dip of research 0002). Full list in Appendix B. | Deleted-path classification; directory-set difference at depths 2 and 3 | high |
| File-level replacement is rare: only 21 rename pairs at 40% similarity, of which 4 are exact-content (R100), cross-validated by blob hash (the other 3 R100 pairs are empty-file coincidences among duplicate blobs — flagged ambiguous). The one true relocation is plans/templates → templates/plans (5 YAML plans, R098–R099). Remaining pairs are workflow cadence renames (cifuzz-pr → cifuzz-weekly, eval-nightly → eval-weekly, soc2-evidence-nightly → soc2-evidence-weekly), tests/ root files moving into tests/unit (including one exact move), two src moves (tui/output_styles.py → core/config/output_styles.py; core/security/agent_identity.py → core/identity/agent_card.py), and tests/contract renames. Full table below; exact moves in Appendix C. | Rename pairs, both methods | high |
| Role-level replacement without file rename happened twice, both corroborated by the commits that removed the old paths: the simulated front-page demo (docs/demo assets, removed 2026-08-06 in commit 3e5664b4f, PR #3438) was replaced by the recorded real run under docs/assets/demo-run (new depth-3 area, signed receipt shipped in-tree); and the removed dashboard package has no successor path — its neighbouring surfaces expanded instead (web/src 78 → 107 files, src/bernstein/gui 8 → 17). The sonar/glitchtip/telegram removal likewise has no file successor; the observability package persists and grew (48 → 59) around generic APM export. | Removal commits; cluster table | medium |
| New material forms 40 new depth-2 areas (listed below), led by new code packages inside core — govern (32 files), volunteer (22), datasources (9), payments (10), checks (4) — plus src/bernstein/experiment (6), the verify_cli split into bernstein_verify_envelope and bernstein_verify_receipt (5 files each), tests/conformance (20, incl. auditor fixtures), docs/i18n (23 locale READMEs), docs/agent (10, incl. the 11,578-line machine facts file), docs/sdd (33 new), docker/demo-ui (7), new schemas (agent-plugins, openlineage, trace-spec) and seven new example areas. Largest addition clusters: tests/unit (+1,291 new paths), tests/fixtures (+101), docs/operations (+82), docs/release-notes (+77), src/bernstein/eval (+74; the eval package nearly tripled, 35 → 109). | Directory-set difference; cluster table | high |
| Editing is broad but shallow outside a few hot files, and churn is dominated by tests and generated artifacts: tests/unit alone contributes +411,474 inserted lines (45.1% of all insertions) across 715 edited files; the largest single edited files are generated (docs/reference/openapi.json +18,847/−4,300, docs/agent/.machine/facts.json +11,578, two package-lock files and uv.lock). Hottest hand-written code: core/agents/spawner_core.py (+4,195/−829), core/security/audit_chain.py (+3,784/−97), core/tasks/task_lifecycle.py (+2,656/−257), core/orchestration/orchestrator.py (+2,210/−416), cli/commands/audit_cmd.py (+2,440/−171), mcp/server.py (+1,909/−470). | Numstat totals and top-churn ranking | high |
| Two areas were turned over completely: not one of the 77 seed workflows is untouched at target (52 edited in place, 25 deleted, 31 new; net 83), and 187 of 272 seed CLI files were edited in place (68.8%). Conversely 41 code-map clusters are frozen with zero events — including src/bernstein/core/chat, core/daemon and core/tournament, the templates trees (except the new plans/engagements), tests/benchmarks, pentest, perf, protocol, scripts and stress, the legacy examples areas and proto/bernstein. | Cluster table | high |
| Impact by code-map area: tests absorbed the growth (tests/unit 1,969 → 3,212 files; 1,206 seed unit files byte-identical); core grew new governed subsystems (govern, volunteer, datasources, payments) while security (+40 net) and orchestration/agents/tasks churned hardest; cli evolved in place (+29 net, heavy edits); adapters grew 82 → 121; docs expanded (operations 97 → 175, release-notes 32 → 109) with blog and demo areas deleted; the frontend split persists (web/src 78 → 107 plus new web/test, gui package 8 → 17 with 9 binary bundle entries, dashboard deleted); eval became a major subsystem (35 → 109). Every seed depth-2 area survives except the seven removed listed above — the seed code map is still recognisable at target. | Cluster table | high |
| The evidence machinery itself expanded upstream (the meta-correlation for this mandate): paths containing "evidence" grew 22 → 50 (+29 added, 1 removed — the soc2 nightly workflow renamed to weekly). New: src/bernstein/core/evidence/output_diff.py and render_receipt.py, src/bernstein/core/security/evidence_envelope.py and native_toolcall_evidence.py, schemas/evidence-envelope-v1.json, docs on evidence bundles / hardware-key evidence / the evidence envelope, templates copies of the regulator-audit-evidence-pack scenario and workflow, tests/conformance auditor fixtures (incl. an Article 12 evidence zip) and evidence-envelope test vectors. No SSOT/evidence plugin artifact exists in either tree; evidence SSOT here is the pinned git trees above. | Path classification over both trees | high |
| Correlation with this workspace (sync surface): this branch changes 96 files against the seed (87 of them added by the harness foundation); upstream modified or collision-added exactly 10 of those paths — the deterministic conflict set for any future sync: .gitattributes (added on both sides), .github/workflows/ci.yml, .gitignore, .goosehints, AGENTS.md, CLAUDE.md, CONVENTIONS.md, README.md, bernstein.yaml and docs/operations/ci-topology.md (all edited upstream). The other 86 harness files (the whole foundation bundle, skills, pins, scripts and new workflows) are untouched upstream. | Path intersection of the two change sets | high |

### Removed areas (depth 2)

docs/blog, docs/demo, plans/templates, scripts/archive, tests/observability, tests/plugins, tests/security

### Removed areas (depth 3)

docs/_internal/ci, docs/_internal/mcp, docs/_internal/operations, packages/vscode/webview-ui, src/bernstein/dashboard, tests/fixtures/glitchtip, tests/unit/sweep

### New areas (depth 2)

.github/adapter-clis, .github/requirements, assets/brand, community/outreach, community/recognition, docker/demo-ui, docker/volunteer-hub, docker/volunteer-rig, docs/agent, docs/community, docs/design, docs/governance, docs/i18n, docs/plans, docs/stylesheets, docs/superpowers, docs/tutorials, docs/use-cases, docs/volunteer, eval/cases, examples/intent-calibration, examples/mcp-task-wire, examples/orcarouter, examples/quality-gate-seed, examples/render-pairs, examples/snapshot-worktree, examples/workflow-stop, packaging/acp-registry, schemas/agent-plugins, schemas/openlineage, schemas/trace-spec, scripts/release_cuts, templates/engagements, templates/plans, tests/conformance, tests/eval, verify_cli/bernstein_verify_envelope, verify_cli/bernstein_verify_receipt, web/public, web/test

### New areas (depth 3, 63)

.bernstein/scenarios/ai-governance, .bernstein/scenarios/data, .bernstein/scenarios/finops, .bernstein/scenarios/ops, .github/actions/pip-audit-retry, .github/codeql/models, assets/brand/recommendations, community/recognition/translations, docker/volunteer-rig/fixtures, docs/agent/.machine, docs/agent/90-notes, docs/assets/brand, docs/assets/demo-run, docs/assets/illustrations, docs/release-notes/fragments, docs/sdd/plans, docs/superpowers/plans, docs/superpowers/specs, docs/volunteer/reference, eval/cases/collusion, examples/plugins/custom-vault-token-store, examples/plugins/file-heading-gate, packaging/acp-registry/bernstein, schemas/agent-plugins/1.0.0, schemas/openlineage/1-0-5, schemas/trace-spec/0.2, src/bernstein/experiment, templates/bernstein-cloud/src, tests/conformance/auditor, tests/eval/cases, tests/fixtures/agent-card-utf16-vector, tests/fixtures/agent_manifest, tests/fixtures/authority-envelope-vectors, tests/fixtures/ci, tests/fixtures/cluster, tests/fixtures/duplicate_registry_package, tests/fixtures/evidence-envelope-vectors, tests/fixtures/govern, tests/fixtures/otlp, tests/fixtures/probe, tests/fixtures/receipt-vectors, tests/fixtures/runs, tests/fixtures/sarif, tests/fixtures/scanners, tests/fixtures/showback, tests/fixtures/toolcall, tests/fixtures/trust-record-vectors, tests/fixtures/utf16-ordering-vector, tests/fixtures/volunteer, tests/integration/conformance, tests/integration/endpoints, tests/integration/trackers, tests/integration/volunteer, tests/unit/checks, tests/unit/datasources, tests/unit/examples, tests/unit/odata, tests/unit/plugins, tests/unit/tenant_scope, tests/unit/volunteer, web/src/fonts, web/src/styles, web/test/components

### Rename pairs (replaced by, file level)

| Score | Removed path (base) | Successor path (target) |
|---|---|---|
| R072 | .github/workflows/cifuzz-pr.yml | .github/workflows/cifuzz-weekly.yml |
| R077 | .github/workflows/eval-nightly.yml | .github/workflows/eval-weekly.yml |
| R044 | .github/workflows/soc2-evidence-nightly.yml | .github/workflows/soc2-evidence-weekly.yml |
| R100 | tests/observability/__init__.py | docs/release-notes/fragments/.gitkeep |
| R093 | src/bernstein/tui/output_styles.py | src/bernstein/core/config/output_styles.py |
| R078 | src/bernstein/core/security/agent_identity.py | src/bernstein/core/identity/agent_card.py |
| R100 | tests/security/__init__.py | src/bernstein/core/payments/__init__.py |
| R100 | tests/unit/sweep/__init__.py | src/bernstein/eval/cases/gate_evasion/empty_file_deletion/empty_module.py |
| R098 | plans/templates/cli-tool.yaml | templates/plans/cli-tool.yaml |
| R099 | plans/templates/fullstack.yaml | templates/plans/fullstack.yaml |
| R098 | plans/templates/library.yaml | templates/plans/library.yaml |
| R098 | plans/templates/refactor.yaml | templates/plans/refactor.yaml |
| R098 | plans/templates/rest-api.yaml | templates/plans/rest-api.yaml |
| R087 | tests/contract/contracts/crush.yaml | tests/contract/contracts/charm.yaml |
| R070 | tests/contract/contracts/continue_dev.yaml | tests/contract/contracts/continue.yaml |
| R090 | tests/unit/lineage/test_recorder.py | tests/unit/lineage/test_signed_write.py |
| R081 | tests/security/test_lineage_adversarial.py | tests/unit/security/test_lineage_adversarial.py |
| R100 | tests/test_evolution_e2e.py | tests/unit/test_evolution_e2e.py |
| R071 | tests/unit/test_mcp_task_handle_tool.py | tests/unit/test_mcp_run_status_tool.py |
| R095 | tests/test_server.py | tests/unit/test_server_completion_signals.py |
| R076 | tests/test_worktree.py | tests/unit/test_worktree_lifecycle.py |

Exact-content moves by blob hash (4, of which 3 ambiguous over duplicate
blobs — empty placeholder files) are listed in Appendix C; the
similarity method's R100 set is identical.

### Top edited files by churn

| File | Lines added | Lines deleted |
|---|---:|---:|
| docs/reference/openapi.json | 18847 | 4300 |
| docs/agent/.machine/facts.json | 11578 | 0 |
| packages/vscode/package-lock.json | 2192 | 3475 |
| src/bernstein/core/agents/spawner_core.py | 4195 | 829 |
| uv.lock | 3335 | 1642 |
| src/bernstein/core/security/audit_chain.py | 3784 | 97 |
| scripts/archive/gen_tickets_030426.py | 0 | 3224 |
| src/bernstein/core/tasks/task_lifecycle.py | 2656 | 257 |
| src/bernstein/core/orchestration/orchestrator.py | 2210 | 416 |
| src/bernstein/cli/commands/audit_cmd.py | 2440 | 171 |
| web/package-lock.json | 1939 | 648 |
| src/bernstein/core/security/audit.py | 2402 | 97 |

### Evidence-path delta (22 → 50)

Added:

- .github/workflows/soc2-evidence-weekly.yml
- docs/operations/evidence-bundles.md
- docs/operations/hardware-key-evidence.md
- docs/sdd/hardware-key-evidence.md
- docs/sdd/plans/2026-10-24-hardware-key-evidence.md
- docs/security/evidence-envelope.md
- schemas/evidence-envelope-v1.json
- src/bernstein/core/evidence/output_diff.py
- src/bernstein/core/evidence/render_receipt.py
- src/bernstein/core/security/evidence_envelope.py
- src/bernstein/core/security/native_toolcall_evidence.py
- templates/scenarios/regulator-audit-evidence-pack.yaml
- templates/workflows/audit-evidence-pack.yaml
- tests/conformance/auditor/fixture/bundle/article12-evidence.zip
- tests/fixtures/evidence-envelope-vectors/README.md
- tests/fixtures/evidence-envelope-vectors/_build_evidence_envelope_vectors.py
- tests/fixtures/evidence-envelope-vectors/evidence-envelope-vectors-key.pem
- tests/fixtures/evidence-envelope-vectors/partial-coverage-envelope.json
- tests/fixtures/evidence-envelope-vectors/partial-coverage-envelope.sha256
- tests/unit/eval/test_collusion_edge_evidence.py
- tests/unit/evidence/test_output_diff.py
- tests/unit/evidence/test_render_receipt.py
- tests/unit/security/test_evidenced_posture.py
- tests/unit/security/test_native_toolcall_evidence.py
- tests/unit/storage/test_soc2_evidence_export.py
- tests/unit/test_acceptance_evidence.py
- tests/unit/test_cleanup_keeps_evidence.py
- tests/unit/test_evidence_envelope_format_vectors.py
- tests/unit/test_soc2_evidence_weekly_workflow_yaml.py

Removed:

- .github/workflows/soc2-evidence-nightly.yml (renamed to soc2-evidence-weekly.yml, see rename pairs)

### Frozen clusters (zero events, 41)

Formula (files), agents (files), benchmarks/tasks, config (files), deploy/otel-collector, deploy/prometheus, docs/examples, docs/skills, eval/metrics, eval/scenarios, examples/cli-tool, examples/credential-policies, examples/local-fleet, examples/model_policy, examples/todo-app, hooks (files), integrations (files), integrations/jira_webhook, integrations/neovim, proto/bernstein, scripts/git-hooks, src/bernstein/_default_templates, src/bernstein/core/chat, src/bernstein/core/daemon, src/bernstein/core/tournament, templates (files), templates/adapters, templates/benchmarks, templates/blast-radius, templates/ci-parsers, templates/cloudflare-agent, templates/criterion_profiles, templates/migrations, templates/mode_profiles, templates/recipes, tests/benchmarks, tests/pentest, tests/perf, tests/protocol, tests/scripts, tests/stress

### Harness overlap with upstream edits (10 files)

- .gitattributes — upstream status A
- .github/workflows/ci.yml — upstream status M
- .gitignore — upstream status M
- .goosehints — upstream status M
- AGENTS.md — upstream status M
- CLAUDE.md — upstream status M
- CONVENTIONS.md — upstream status M
- README.md — upstream status M
- bernstein.yaml — upstream status M
- docs/operations/ci-topology.md — upstream status M

### Cluster catalogue (code map, complete)

| Cluster (code-map area) | Base | Target | Δ | New | Deleted | Edited in place | Unchanged | Moves in/out | Lines + | Lines − |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| tests/unit | 1969 | 3212 | +1243 | 1291 | 48 | 715 | 1206 | 1/1 | 411474 | 17826 |
| src/bernstein/cli | 272 | 301 | +29 | 34 | 5 | 187 | 80 | 0/0 | 33867 | 5430 |
| src/bernstein/core/security | 125 | 165 | +40 | 42 | 2 | 75 | 48 | 0/0 | 31545 | 2583 |
| docs/reference | 14 | 28 | +14 | 14 | 0 | 13 | 1 | 0/0 | 23047 | 4831 |
| scripts (files) | 61 | 107 | +46 | 52 | 6 | 26 | 29 | 0/0 | 19394 | 4700 |
| docs/operations | 97 | 175 | +78 | 82 | 4 | 81 | 12 | 0/0 | 18777 | 1769 |
| src/bernstein/adapters | 82 | 121 | +39 | 40 | 1 | 51 | 30 | 0/0 | 18419 | 1348 |
| src/bernstein/core/protocols | 80 | 105 | +25 | 25 | 0 | 39 | 41 | 0/0 | 14990 | 1361 |
| src/bernstein/core/orchestration | 93 | 106 | +13 | 16 | 3 | 52 | 38 | 0/0 | 13153 | 2227 |
| src/bernstein/eval | 35 | 109 | +74 | 74 | 0 | 9 | 26 | 1/0 | 14340 | 290 |
| .github/workflows | 77 | 83 | +6 | 31 | 25 | 52 | 0 | 0/0 | 9224 | 5159 |
| tests/integration | 164 | 207 | +43 | 43 | 0 | 37 | 127 | 0/0 | 13557 | 380 |
| src/bernstein/core/agents | 59 | 68 | +9 | 12 | 3 | 30 | 26 | 0/0 | 10586 | 2475 |
| docs/agent | 0 | 10 | +10 | 10 | 0 | 0 | 0 | 0/0 | 12424 | 0 |
| src/bernstein/core/quality | 53 | 70 | +17 | 17 | 0 | 37 | 16 | 0/0 | 11303 | 888 |
| src/bernstein/core/govern | 0 | 32 | +32 | 32 | 0 | 0 | 0 | 0/0 | 12142 | 0 |
| (root files) | 45 | 62 | +17 | 22 | 5 | 28 | 12 | 0/0 | 6496 | 5205 |
| src/bernstein/core/persistence | 45 | 59 | +14 | 14 | 0 | 24 | 21 | 0/0 | 10780 | 372 |
| src/bernstein/core/volunteer | 0 | 22 | +22 | 22 | 0 | 0 | 0 | 0/0 | 10942 | 0 |
| src/bernstein/core/tasks | 31 | 45 | +14 | 14 | 0 | 19 | 12 | 0/0 | 10168 | 460 |
| src/bernstein/core/replay | 9 | 24 | +15 | 15 | 0 | 9 | 0 | 0/0 | 9479 | 181 |
| src/bernstein/core/observability | 48 | 59 | +11 | 13 | 2 | 26 | 20 | 0/0 | 7021 | 1214 |
| tests/fixtures | 70 | 164 | +94 | 101 | 7 | 9 | 54 | 0/0 | 7668 | 146 |
| src/bernstein/core/routes | 66 | 75 | +9 | 9 | 0 | 45 | 21 | 0/0 | 6449 | 904 |
| docs/i18n | 0 | 23 | +23 | 23 | 0 | 0 | 0 | 0/0 | 7291 | 0 |
| packages/vscode | 33 | 30 | -3 | 0 | 3 | 8 | 22 | 0/0 | 2222 | 4901 |
| src/bernstein/core/identity | 12 | 24 | +12 | 12 | 0 | 6 | 6 | 0/0 | 6961 | 103 |
| src/bernstein/core/lineage | 14 | 31 | +17 | 17 | 0 | 12 | 2 | 0/0 | 6666 | 321 |
| src/bernstein/core/git | 20 | 29 | +9 | 9 | 0 | 13 | 7 | 0/0 | 6210 | 640 |
| web/src | 78 | 107 | +29 | 29 | 0 | 47 | 31 | 0/0 | 4510 | 1360 |
| src/bernstein/core/sandbox | 25 | 37 | +12 | 12 | 0 | 10 | 15 | 0/0 | 5851 | 36 |
| src/bernstein/mcp | 30 | 44 | +14 | 14 | 0 | 27 | 3 | 0/0 | 4933 | 790 |
| src/bernstein/core/cost | 51 | 51 | +0 | 4 | 4 | 17 | 30 | 0/0 | 3218 | 2019 |
| scripts/archive | 5 | 0 | -5 | 0 | 5 | 0 | 0 | 0/0 | 0 | 4617 |
| docs/release-notes | 32 | 109 | +77 | 77 | 0 | 9 | 23 | 1/0 | 4466 | 31 |
| src/bernstein/evolution | 25 | 26 | +1 | 3 | 2 | 17 | 6 | 0/0 | 2013 | 1853 |
| docs/architecture | 21 | 31 | +10 | 10 | 0 | 18 | 3 | 0/0 | 3246 | 506 |
| src/bernstein/core/config | 21 | 25 | +4 | 4 | 0 | 10 | 11 | 0/0 | 3527 | 150 |
| src/bernstein/core/knowledge | 19 | 23 | +4 | 4 | 0 | 11 | 8 | 0/0 | 3294 | 162 |
| src/bernstein/core (files) | 7 | 18 | +11 | 11 | 0 | 5 | 2 | 0/0 | 3206 | 44 |
| docs/security | 17 | 24 | +7 | 8 | 1 | 15 | 1 | 0/0 | 2603 | 553 |
| docs (files) | 21 | 26 | +5 | 5 | 0 | 17 | 4 | 0/0 | 1517 | 1622 |
| src/bernstein/core/trigger_sources | 11 | 13 | +2 | 5 | 3 | 3 | 5 | 0/0 | 2795 | 283 |
| src/bernstein/core/approval | 8 | 10 | +2 | 2 | 0 | 8 | 0 | 0/0 | 2681 | 346 |
| src/bernstein/core/workflows | 6 | 6 | +0 | 0 | 0 | 5 | 1 | 0/0 | 2732 | 216 |
| src/bernstein/core/routing | 22 | 25 | +3 | 4 | 1 | 9 | 12 | 0/0 | 2564 | 349 |
| src/bernstein/compliance | 5 | 12 | +7 | 7 | 0 | 5 | 0 | 0/0 | 2840 | 41 |
| src/bernstein/core/datasources | 0 | 9 | +9 | 9 | 0 | 0 | 0 | 0/0 | 2871 | 0 |
| web (files) | 12 | 12 | +0 | 0 | 0 | 6 | 6 | 0/0 | 2054 | 676 |
| tests/property | 52 | 57 | +5 | 5 | 0 | 13 | 39 | 0/0 | 1931 | 684 |
| .github/adapter-clis | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 2365 | 0 |
| src/bernstein/core/planning | 24 | 27 | +3 | 3 | 0 | 17 | 7 | 0/0 | 1964 | 353 |
| tests/conformance | 0 | 20 | +20 | 20 | 0 | 0 | 0 | 0/0 | 2301 | 0 |
| src/bernstein/core/skills | 34 | 36 | +2 | 2 | 0 | 20 | 14 | 0/0 | 1893 | 401 |
| web/test | 0 | 18 | +18 | 18 | 0 | 0 | 0 | 0/0 | 2227 | 0 |
| docs/adapters | 17 | 25 | +8 | 8 | 0 | 12 | 5 | 0/0 | 1719 | 324 |
| docs/sdd | 1 | 34 | +33 | 33 | 0 | 0 | 1 | 0/0 | 2025 | 0 |
| src/bernstein/core/server | 23 | 25 | +2 | 2 | 0 | 15 | 8 | 0/0 | 1744 | 204 |
| src/bernstein/core/tokens | 35 | 32 | -3 | 0 | 3 | 13 | 19 | 0/0 | 136 | 1721 |
| docs/observability | 15 | 21 | +6 | 8 | 2 | 8 | 5 | 0/0 | 1459 | 335 |
| docs/assets | 27 | 50 | +23 | 37 | 14 | 12 | 1 | 0/0 | 1150 | 575 |
| docs/eval | 4 | 8 | +4 | 4 | 0 | 3 | 1 | 0/0 | 1704 | 30 |
| src/bernstein/core/grpc_gen | 1 | 7 | +6 | 6 | 0 | 1 | 0 | 0/0 | 1733 | 0 |
| src/bernstein/core/plugins_core | 14 | 12 | -2 | 1 | 3 | 4 | 7 | 0/0 | 895 | 833 |
| docs/integrations | 10 | 15 | +5 | 5 | 0 | 6 | 4 | 0/0 | 1563 | 153 |
| src/bernstein/core/integrations | 7 | 7 | +0 | 0 | 0 | 5 | 2 | 0/0 | 1539 | 161 |
| src/bernstein/core/trackers | 14 | 18 | +4 | 4 | 0 | 3 | 11 | 0/0 | 1640 | 47 |
| docs/concepts | 20 | 22 | +2 | 2 | 0 | 20 | 0 | 0/0 | 1206 | 373 |
| src/bernstein/core/distribution | 6 | 7 | +1 | 1 | 0 | 2 | 4 | 0/0 | 1561 | 12 |
| src/bernstein/dashboard | 4 | 0 | -4 | 0 | 4 | 0 | 0 | 0/0 | 0 | 1557 |
| src/bernstein/tui | 51 | 48 | -3 | 1 | 4 | 16 | 31 | 0/0 | 823 | 713 |
| src/bernstein/core/evidence | 4 | 6 | +2 | 2 | 0 | 3 | 1 | 0/0 | 1499 | 52 |
| src/bernstein/core/communication | 10 | 11 | +1 | 1 | 0 | 7 | 3 | 0/0 | 1410 | 120 |
| src/bernstein/core/payments | 0 | 10 | +10 | 10 | 0 | 0 | 0 | 1/0 | 1504 | 0 |
| verify_cli/bernstein_verify_receipt | 0 | 5 | +5 | 5 | 0 | 0 | 0 | 0/0 | 1464 | 0 |
| docs/stylesheets | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 1422 | 0 |
| tests/contract | 21 | 45 | +24 | 26 | 2 | 18 | 1 | 0/0 | 1309 | 49 |
| docs/volunteer | 0 | 11 | +11 | 11 | 0 | 0 | 0 | 0/0 | 1369 | 0 |
| src/bernstein/core/compliance | 8 | 11 | +3 | 3 | 0 | 4 | 4 | 0/0 | 1349 | 7 |
| verify_cli/bernstein_verify_envelope | 0 | 5 | +5 | 5 | 0 | 0 | 0 | 0/0 | 1200 | 0 |
| community/recognition | 0 | 13 | +13 | 13 | 0 | 0 | 0 | 0/0 | 1173 | 0 |
| docs/decisions | 8 | 19 | +11 | 11 | 0 | 5 | 3 | 0/0 | 1125 | 21 |
| docs/cloudflare | 9 | 10 | +1 | 1 | 0 | 9 | 0 | 0/0 | 586 | 550 |
| examples/plugins | 28 | 37 | +9 | 9 | 0 | 4 | 24 | 0/0 | 1061 | 66 |
| docs/compliance | 6 | 10 | +4 | 4 | 0 | 6 | 0 | 0/0 | 891 | 154 |
| src/bernstein/bridges | 10 | 10 | +0 | 1 | 1 | 7 | 2 | 0/0 | 520 | 520 |
| verify_cli/tests | 7 | 10 | +3 | 3 | 0 | 4 | 3 | 0/0 | 1025 | 17 |
| docs/contributing | 5 | 9 | +4 | 4 | 0 | 5 | 0 | 0/0 | 895 | 138 |
| src/bernstein/gui | 8 | 17 | +9 | 12 | 3 | 4 | 1 | 0/0 | 488 | 526 |
| src/bernstein/agents | 5 | 6 | +1 | 1 | 0 | 4 | 1 | 0/0 | 963 | 36 |
| tools (files) | 2 | 3 | +1 | 1 | 0 | 2 | 0 | 0/0 | 966 | 20 |
| docker/demo-ui | 0 | 7 | +7 | 7 | 0 | 0 | 0 | 0/0 | 966 | 0 |
| src/bernstein/experiment | 0 | 6 | +6 | 6 | 0 | 0 | 0 | 0/0 | 962 | 0 |
| templates/scenarios | 8 | 24 | +16 | 16 | 0 | 0 | 8 | 0/0 | 941 | 0 |
| src/bernstein/core/checks | 0 | 4 | +4 | 4 | 0 | 0 | 0 | 0/0 | 937 | 0 |
| docs/orchestration | 9 | 13 | +4 | 4 | 0 | 7 | 2 | 0/0 | 838 | 38 |
| docs/design | 0 | 7 | +7 | 7 | 0 | 0 | 0 | 0/0 | 870 | 0 |
| docs/blog | 6 | 0 | -6 | 0 | 6 | 0 | 0 | 0/0 | 0 | 835 |
| docs/_internal | 13 | 10 | -3 | 0 | 3 | 0 | 10 | 0/0 | 0 | 814 |
| src/bernstein/core/worktrees | 2 | 4 | +2 | 2 | 0 | 1 | 1 | 0/0 | 752 | 59 |
| schemas/trace-spec | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 807 | 0 |
| .bernstein/scenarios | 18 | 38 | +20 | 20 | 0 | 0 | 18 | 0/0 | 784 | 0 |
| src/bernstein/core/review | 3 | 4 | +1 | 1 | 0 | 1 | 2 | 0/0 | 755 | 29 |
| docs/mcp | 3 | 4 | +1 | 1 | 0 | 3 | 0 | 0/0 | 723 | 30 |
| src/bernstein/core/memory | 14 | 15 | +1 | 1 | 0 | 12 | 2 | 0/0 | 665 | 78 |
| .bernstein/workflows | 4 | 16 | +12 | 12 | 0 | 0 | 4 | 0/0 | 721 | 0 |
| src/bernstein/core/interop | 5 | 6 | +1 | 1 | 0 | 3 | 2 | 0/0 | 637 | 57 |
| tests/support | 3 | 7 | +4 | 4 | 0 | 0 | 3 | 0/0 | 690 | 0 |
| docs/getting-started | 6 | 7 | +1 | 1 | 0 | 6 | 0 | 0/0 | 495 | 187 |
| src/bernstein/plugins | 7 | 8 | +1 | 1 | 0 | 4 | 3 | 0/0 | 655 | 27 |
| assets/brand | 0 | 12 | +12 | 12 | 0 | 0 | 0 | 0/0 | 672 | 0 |
| schemas (files) | 5 | 7 | +2 | 2 | 0 | 5 | 0 | 0/0 | 620 | 5 |
| docs/use-cases | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 512 | 0 |
| src/bernstein/core/preview | 7 | 7 | +0 | 0 | 0 | 3 | 4 | 0/0 | 414 | 94 |
| src/bernstein/core/tunnels | 9 | 10 | +1 | 1 | 0 | 2 | 7 | 0/0 | 473 | 19 |
| verify_cli/bernstein_verify | 3 | 3 | +0 | 0 | 0 | 1 | 2 | 0/0 | 472 | 7 |
| docs/tutorials | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 476 | 0 |
| src/bernstein/core/receipts | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 470 | 0 |
| .github (files) | 7 | 10 | +3 | 4 | 1 | 4 | 2 | 0/0 | 394 | 68 |
| .cursor/rules | 8 | 10 | +2 | 2 | 0 | 4 | 4 | 0/0 | 70 | 394 |
| src/bernstein/core/admission | 10 | 10 | +0 | 0 | 0 | 6 | 4 | 0/0 | 284 | 129 |
| src/bernstein/core/events | 8 | 8 | +0 | 0 | 0 | 5 | 3 | 0/0 | 311 | 79 |
| tests (files) | 7 | 5 | -2 | 1 | 3 | 1 | 3 | 0/1 | 368 | 13 |
| templates/quality_gate_plugin | 3 | 4 | +1 | 1 | 0 | 2 | 1 | 0/0 | 225 | 157 |
| src/bernstein/core/run_service | 8 | 8 | +0 | 0 | 0 | 3 | 5 | 0/0 | 301 | 74 |
| schemas/openlineage | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 341 | 0 |
| docs/governance | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 335 | 0 |
| docs/cluster | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 306 | 23 |
| scripts/observability | 3 | 3 | +0 | 0 | 0 | 3 | 0 | 0/0 | 258 | 69 |
| src/bernstein/core/autoheal | 14 | 11 | -3 | 0 | 3 | 1 | 10 | 0/0 | 0 | 323 |
| templates/teams | 2 | 8 | +6 | 6 | 0 | 0 | 2 | 0/0 | 320 | 0 |
| docs/maintainers | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 86 | 237 |
| templates/adapter_plugin | 3 | 3 | +0 | 0 | 0 | 2 | 1 | 0/0 | 162 | 155 |
| .github/ISSUE_TEMPLATE | 6 | 7 | +1 | 2 | 1 | 3 | 2 | 0/0 | 230 | 77 |
| docs/playbooks | 2 | 3 | +1 | 1 | 0 | 2 | 0 | 0/0 | 287 | 18 |
| docker/volunteer-hub | 0 | 5 | +5 | 5 | 0 | 0 | 0 | 0/0 | 300 | 0 |
| .semgrep (files) | 1 | 0 | -1 | 0 | 1 | 0 | 0 | 0/0 | 0 | 302 |
| docs/demo | 4 | 0 | -4 | 0 | 4 | 0 | 0 | 0/0 | 0 | 282 |
| templates/workflows | 6 | 15 | +9 | 9 | 0 | 0 | 6 | 0/0 | 276 | 0 |
| tests/observability | 2 | 0 | -2 | 0 | 2 | 0 | 0 | 0/1 | 0 | 282 |
| docs/lineage | 2 | 3 | +1 | 1 | 0 | 0 | 2 | 0/0 | 281 | 0 |
| benchmarks/swe_bench | 7 | 7 | +0 | 0 | 0 | 2 | 5 | 0/0 | 261 | 16 |
| src/bernstein/github_app | 10 | 10 | +0 | 0 | 0 | 4 | 6 | 0/0 | 238 | 37 |
| .devin (files) | 0 | 1 | +1 | 1 | 0 | 0 | 0 | 0/0 | 271 | 0 |
| docker/volunteer-rig | 0 | 7 | +7 | 7 | 0 | 0 | 0 | 0/0 | 246 | 0 |
| docs/gui | 7 | 7 | +0 | 0 | 0 | 7 | 0 | 0/0 | 201 | 40 |
| src/bernstein/core/endpoints | 3 | 5 | +2 | 2 | 0 | 1 | 2 | 0/0 | 231 | 2 |
| docs/interop | 2 | 3 | +1 | 1 | 0 | 1 | 1 | 0/0 | 211 | 12 |
| schemas/agent-plugins | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 203 | 0 |
| docs/api | 1 | 4 | +3 | 3 | 0 | 1 | 0 | 0/0 | 196 | 4 |
| eval/cases | 0 | 10 | +10 | 10 | 0 | 0 | 0 | 0/0 | 186 | 0 |
| tests/eval | 0 | 10 | +10 | 10 | 0 | 0 | 0 | 0/0 | 185 | 0 |
| packaging/rpm | 1 | 2 | +1 | 1 | 0 | 1 | 0 | 0/0 | 170 | 19 |
| tests/chaos | 13 | 14 | +1 | 1 | 0 | 4 | 9 | 0/0 | 104 | 75 |
| templates/engagements | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 176 | 0 |
| docs/superpowers | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 174 | 0 |
| src/bernstein/core/storage | 13 | 14 | +1 | 1 | 0 | 4 | 9 | 0/0 | 156 | 3 |
| src/bernstein/core/fleet | 14 | 15 | +1 | 1 | 0 | 7 | 7 | 0/0 | 136 | 15 |
| .github/actions | 1 | 2 | +1 | 1 | 0 | 1 | 0 | 0/0 | 147 | 5 |
| src/bernstein/core/review_responder | 11 | 11 | +0 | 0 | 0 | 5 | 6 | 0/0 | 136 | 13 |
| src/bernstein/core/lifecycle | 7 | 7 | +0 | 0 | 0 | 3 | 4 | 0/0 | 138 | 10 |
| docs/trackers | 9 | 9 | +0 | 0 | 0 | 9 | 0 | 0/0 | 120 | 11 |
| tests/golden | 10 | 16 | +6 | 6 | 0 | 4 | 6 | 0/0 | 126 | 4 |
| examples/mcp-task-wire | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 133 | 0 |
| skills/bernstein-run | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 99 | 32 |
| deploy/grafana | 4 | 4 | +0 | 0 | 0 | 1 | 3 | 0/0 | 18 | 111 |
| docs/cost | 1 | 3 | +2 | 2 | 0 | 0 | 1 | 0/0 | 121 | 0 |
| templates/roles | 55 | 55 | +0 | 0 | 0 | 16 | 39 | 0/0 | 63 | 44 |
| src/bernstein/benchmark | 6 | 6 | +0 | 0 | 0 | 4 | 2 | 0/0 | 62 | 56 |
| src/bernstein/sdd | 10 | 10 | +0 | 0 | 0 | 2 | 8 | 0/0 | 110 | 10 |
| src/bernstein/core/autofix | 12 | 12 | +0 | 0 | 0 | 4 | 8 | 0/0 | 23 | 86 |
| docs/community | 0 | 1 | +1 | 1 | 0 | 0 | 0 | 0/0 | 112 | 0 |
| src/bernstein/core/sessions | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 74 | 33 |
| templates/bernstein-cloud | 1 | 2 | +1 | 1 | 0 | 1 | 0 | 0/0 | 69 | 37 |
| docs/substrate | 7 | 7 | +0 | 0 | 0 | 7 | 0 | 0/0 | 60 | 33 |
| docs/diagrams | 2 | 3 | +1 | 1 | 0 | 1 | 1 | 0/0 | 93 | 2 |
| examples/quality-gate-seed | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 89 | 0 |
| examples/snapshot-worktree | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 90 | 0 |
| .clusterfuzzlite (files) | 5 | 5 | +0 | 0 | 0 | 2 | 3 | 0/0 | 77 | 9 |
| src/bernstein/core/notifications | 13 | 13 | +0 | 0 | 0 | 2 | 11 | 0/0 | 75 | 8 |
| docs/quality | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 62 | 20 |
| tests/plugins | 1 | 0 | -1 | 0 | 1 | 0 | 0 | 0/0 | 0 | 81 |
| community/outreach | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 79 | 0 |
| docs/ci | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 52 | 28 |
| examples/workflow-stop | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 75 | 0 |
| src/bernstein/gitlab_app | 8 | 8 | +0 | 0 | 0 | 3 | 5 | 0/0 | 53 | 19 |
| src/bernstein/core/tools | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 72 | 0 |
| src/bernstein (files) | 2 | 3 | +1 | 1 | 0 | 1 | 1 | 0/0 | 63 | 7 |
| sdk/python | 24 | 24 | +0 | 0 | 0 | 4 | 20 | 0/0 | 52 | 13 |
| packaging/acp-registry | 0 | 3 | +3 | 3 | 0 | 0 | 0 | 0/0 | 66 | 0 |
| .bernstein (files) | 1 | 3 | +2 | 2 | 0 | 1 | 0 | 0/0 | 64 | 0 |
| examples/plans | 24 | 24 | +0 | 0 | 0 | 7 | 17 | 0/0 | 30 | 30 |
| templates/review | 8 | 9 | +1 | 1 | 0 | 8 | 0 | 0/0 | 43 | 14 |
| src/bernstein/core/verifier | 0 | 1 | +1 | 1 | 0 | 0 | 0 | 0/0 | 65 | 0 |
| templates/provenance | 1 | 2 | +1 | 1 | 0 | 0 | 1 | 0/0 | 64 | 0 |
| examples/render-pairs | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 63 | 0 |
| examples/cluster | 6 | 6 | +0 | 0 | 0 | 3 | 3 | 0/0 | 36 | 24 |
| packaging/docker-mcp | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 48 | 13 |
| examples/intent-calibration | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 60 | 0 |
| docker/sandbox | 3 | 3 | +0 | 0 | 0 | 2 | 1 | 0/0 | 21 | 38 |
| docs/protocols | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 39 | 17 |
| docs/git | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 52 | 4 |
| templates/skills | 49 | 49 | +0 | 0 | 0 | 4 | 45 | 0/0 | 42 | 10 |
| benchmarks (files) | 7 | 7 | +0 | 0 | 0 | 3 | 4 | 0/0 | 40 | 11 |
| src/bernstein/templates | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 44 | 5 |
| .github/codeql | 1 | 3 | +2 | 2 | 0 | 1 | 0 | 0/0 | 39 | 0 |
| docs/benchmarks | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 29 | 8 |
| packages/cursor-plugin | 19 | 19 | +0 | 0 | 0 | 6 | 13 | 0/0 | 18 | 13 |
| .github/requirements | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 35 | 0 |
| community (files) | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 30 | 5 |
| docs/devops | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 19 | 15 |
| docs/workflows | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 16 | 18 |
| packaging/homebrew | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 31 | 2 |
| .devcontainer (files) | 1 | 2 | +1 | 1 | 0 | 1 | 0 | 0/0 | 25 | 6 |
| src/bernstein/core/errors | 4 | 4 | +0 | 0 | 0 | 3 | 1 | 0/0 | 22 | 5 |
| docker (files) | 0 | 2 | +2 | 2 | 0 | 0 | 0 | 0/0 | 27 | 0 |
| examples/orcarouter | 0 | 1 | +1 | 1 | 0 | 0 | 0 | 0/0 | 28 | 0 |
| docker/demo | 4 | 4 | +0 | 0 | 0 | 4 | 0 | 0/0 | 13 | 11 |
| docs/events | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 21 | 6 |
| docs/installation | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 19 | 8 |
| src/bernstein/core/teams | 5 | 5 | +0 | 0 | 0 | 1 | 4 | 0/0 | 21 | 6 |
| templates/prompts | 6 | 6 | +0 | 0 | 0 | 3 | 3 | 0/0 | 15 | 10 |
| docs/autofix | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 13 | 11 |
| docs/memory | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 19 | 5 |
| docs/fleet | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 24 | 0 |
| docs/overrides | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 17 | 7 |
| templates/cloudflare-mcp-server | 3 | 4 | +1 | 1 | 0 | 1 | 2 | 0/0 | 21 | 2 |
| src/bernstein/core/substrate | 3 | 3 | +0 | 0 | 0 | 2 | 1 | 0/0 | 18 | 4 |
| packaging/npm | 5 | 4 | -1 | 0 | 1 | 2 | 2 | 0/0 | 15 | 5 |
| sdk/typescript | 12 | 12 | +0 | 0 | 0 | 2 | 10 | 0/0 | 9 | 9 |
| docs/plans | 0 | 1 | +1 | 1 | 0 | 0 | 0 | 0/0 | 18 | 0 |
| deploy/helm | 23 | 23 | +0 | 0 | 0 | 2 | 21 | 0/0 | 9 | 7 |
| .well-known (files) | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 6 | 10 |
| packaging/deb | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 8 | 8 |
| src/bernstein/testing | 5 | 5 | +0 | 0 | 0 | 2 | 3 | 0/0 | 6 | 8 |
| tests/snapshot | 9 | 9 | +0 | 0 | 0 | 2 | 7 | 0/0 | 6 | 7 |
| templates/plans | 0 | 5 | +5 | 5 | 0 | 0 | 0 | 0/0 | 5 | 5 |
| scripts/release_cuts | 0 | 1 | +1 | 1 | 0 | 0 | 0 | 0/0 | 12 | 0 |
| action (files) | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 9 | 2 |
| examples (files) | 5 | 5 | +0 | 0 | 0 | 1 | 4 | 0/0 | 11 | 0 |
| src/bernstein/core/devops | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 6 | 5 |
| src/bernstein/evals | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 5 | 6 |
| templates/capabilities | 3 | 3 | +0 | 0 | 0 | 2 | 1 | 0/0 | 8 | 2 |
| docs/sandbox | 5 | 5 | +0 | 0 | 0 | 1 | 4 | 0/0 | 5 | 3 |
| examples/multi-model | 2 | 2 | +0 | 0 | 0 | 2 | 0 | 0/0 | 3 | 3 |
| web/public | 0 | 7 | +7 | 7 | 0 | 0 | 0 | 0/0 | 1 | 0 |
| examples/quickstart | 3 | 3 | +0 | 0 | 0 | 1 | 2 | 0/0 | 5 | 0 |
| templates/demo | 7 | 7 | +0 | 0 | 0 | 1 | 6 | 0/0 | 5 | 0 |
| .plugin (files) | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 2 | 2 |
| docs/guides | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 2 | 2 |
| examples/lineage | 122 | 122 | +0 | 0 | 0 | 1 | 121 | 0/0 | 2 | 2 |
| plans/templates | 5 | 0 | -5 | 0 | 5 | 0 | 0 | 0/0 | 0 | 0 |
| src/bernstein/core/simulate | 4 | 4 | +0 | 0 | 0 | 1 | 3 | 0/0 | 3 | 1 |
| verify_cli (files) | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 2 | 2 |
| src/bernstein/core/handoff | 3 | 3 | +0 | 0 | 0 | 1 | 2 | 0/0 | 2 | 1 |
| commands (files) | 3 | 3 | +0 | 0 | 0 | 1 | 2 | 0/0 | 1 | 1 |
| deploy/github-app | 2 | 2 | +0 | 0 | 0 | 1 | 1 | 0/0 | 1 | 1 |
| docs/planning | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 2 | 0 |
| docs/testing | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 1 | 1 |
| rules (files) | 1 | 1 | +0 | 0 | 0 | 1 | 0 | 0/0 | 1 | 1 |
| src/bernstein/core/telemetry | 8 | 8 | +0 | 0 | 0 | 1 | 7 | 0/0 | 1 | 1 |
| tests/security | 2 | 0 | -2 | 0 | 2 | 0 | 0 | 0/1 | 0 | 0 |
| Formula (files) | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| agents (files) | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| benchmarks/tasks | 10 | 10 | +0 | 0 | 0 | 0 | 10 | 0/0 | 0 | 0 |
| config (files) | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| deploy/otel-collector | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| deploy/prometheus | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| docs/examples | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| docs/skills | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| eval/metrics | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| eval/scenarios | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| examples/cli-tool | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| examples/credential-policies | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| examples/local-fleet | 2 | 2 | +0 | 0 | 0 | 0 | 2 | 0/0 | 0 | 0 |
| examples/model_policy | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| examples/todo-app | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| hooks (files) | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| integrations (files) | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| integrations/jira_webhook | 3 | 3 | +0 | 0 | 0 | 0 | 3 | 0/0 | 0 | 0 |
| integrations/neovim | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| proto/bernstein | 2 | 2 | +0 | 0 | 0 | 0 | 2 | 0/0 | 0 | 0 |
| scripts/git-hooks | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| src/bernstein/_default_templates | 2 | 2 | +0 | 0 | 0 | 0 | 2 | 0/0 | 0 | 0 |
| src/bernstein/core/chat | 9 | 9 | +0 | 0 | 0 | 0 | 9 | 0/0 | 0 | 0 |
| src/bernstein/core/daemon | 9 | 9 | +0 | 0 | 0 | 0 | 9 | 0/0 | 0 | 0 |
| src/bernstein/core/tournament | 6 | 6 | +0 | 0 | 0 | 0 | 6 | 0/0 | 0 | 0 |
| templates/adapters | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| templates/benchmarks | 10 | 10 | +0 | 0 | 0 | 0 | 10 | 0/0 | 0 | 0 |
| templates (files) | 6 | 6 | +0 | 0 | 0 | 0 | 6 | 0/0 | 0 | 0 |
| templates/blast-radius | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| templates/ci-parsers | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| templates/cloudflare-agent | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| templates/criterion_profiles | 4 | 4 | +0 | 0 | 0 | 0 | 4 | 0/0 | 0 | 0 |
| templates/migrations | 2 | 2 | +0 | 0 | 0 | 0 | 2 | 0/0 | 0 | 0 |
| templates/mode_profiles | 3 | 3 | +0 | 0 | 0 | 0 | 3 | 0/0 | 0 | 0 |
| templates/recipes | 5 | 5 | +0 | 0 | 0 | 0 | 5 | 0/0 | 0 | 0 |
| tests/benchmarks | 20 | 20 | +0 | 0 | 0 | 0 | 20 | 0/0 | 0 | 0 |
| tests/pentest | 6 | 6 | +0 | 0 | 0 | 0 | 6 | 0/0 | 0 | 0 |
| tests/perf | 3 | 3 | +0 | 0 | 0 | 0 | 3 | 0/0 | 0 | 0 |
| tests/protocol | 5 | 5 | +0 | 0 | 0 | 0 | 5 | 0/0 | 0 | 0 |
| tests/scripts | 1 | 1 | +0 | 0 | 0 | 0 | 1 | 0/0 | 0 | 0 |
| tests/stress | 8 | 8 | +0 | 0 | 0 | 0 | 8 | 0/0 | 0 | 0 |

## Implications

- The upstream evolution from seed to current main is additive expansion,
  not a rewrite: 2,924 carried paths are byte-identical, only 199 base
  paths are gone, and every seed depth-2 code-map area survives except
  the seven micro-areas catalogued above. A sync is therefore a large
  forward merge with a small, enumerable conflict set, not a
  re-platforming.
- Licence posture does not change: the LICENSE file is byte-identical
  between the two pins (md5 8939cf3b013e40b7e978e636678db9b1 at both
  pins, reproducible with git show piped to md5sum). What a sync brings
  is code and docs growth, plus two policy-bearing additions that are
  new upstream after the seed (status A in Appendix A): NOTICE and
  TRADEMARKS.md, the fork naming policy (it constrains use of the
  project name, not use of the code).
- The deterministic conflict set against this workspace is exactly the
  10 paths in the harness-overlap subsection: .gitattributes is added
  on both sides, and AGENTS.md, CLAUDE.md, CONVENTIONS.md, .goosehints,
  README.md, bernstein.yaml, .github/workflows/ci.yml, .gitignore and
  docs/operations/ci-topology.md were edited on both sides. ADR 0002
  already routes generated surfaces through the tracked overlay, but
  these merges remain real, bounded work.
- Deletions a sync would accept: the dashboard package, the simulated
  demo assets, docs/blog, scripts/archive, the sonar/glitchtip/telegram
  files, and the dissolved tests/observability, tests/plugins and
  tests/security areas (their surviving tests mostly re-homed under
  tests/unit, per the rename pairs).
- Additions a sync would absorb: 2,825 new-content files, led by
  tests/unit growth (+1,291 paths), the new core packages (govern,
  volunteer, datasources, payments, checks), the verify_cli split,
  tests/conformance, 23 locale READMEs, and the evidence expansion
  (22 → 50 evidence paths).

## Open Questions

- Sync now to the pinned target (upstream main
  62d1ad905b908337cbe96d5a04ab78cc66679708), pin the last release
  instead (v4.1.3, 2026-12-23), or track upstream continuously?
  Decision pending with maintainers; candidate ADR via a follow-up
  issue in foundation/issues/ (carried over from research 0002).
- Should the 10-path conflict set be merged in one dedicated sync
  change, or should the generated agent surfaces (AGENTS.md, CLAUDE.md,
  CONVENTIONS.md, .goosehints) be regenerated from the synced tree plus
  the harness overlay instead of hand-merged?
- Does this workspace need its own trademark posture (a distinct name
  for the copy) once TRADEMARKS.md arrives with a sync?

### Appendix A — complete name-status (5,415 entries)

```text
A	.bernstein/README.md
M	.bernstein/rules.yaml
A	.bernstein/scenarios/ai-governance/eu-ai-act-iso42001-readiness.yaml
A	.bernstein/scenarios/ai-governance/mcp-server-security-vetting.yaml
A	.bernstein/scenarios/ai-governance/owasp-agentic-threat-review.yaml
A	.bernstein/scenarios/data/etl-pipeline-modernization.yaml
A	.bernstein/scenarios/data/zero-downtime-db-migration.yaml
A	.bernstein/scenarios/docs/runbook-verification-sweep.yaml
A	.bernstein/scenarios/enterprise/gdpr-dpia-review.yaml
A	.bernstein/scenarios/enterprise/vendor-security-assessment.yaml
A	.bernstein/scenarios/finops/ai-token-and-cloud-cost-audit.yaml
A	.bernstein/scenarios/growth/customer-escalation-rca.yaml
A	.bernstein/scenarios/ops/disaster-recovery-failover-drill.yaml
A	.bernstein/scenarios/ops/incident-postmortem-pack.yaml
A	.bernstein/scenarios/ops/release-readiness-audit.yaml
A	.bernstein/scenarios/ops/sla-breach-triage-and-remediation.yaml
A	.bernstein/scenarios/research/competitive-benchmark-repro.yaml
A	.bernstein/scenarios/software/cve-zero-day-hotfix.yaml
A	.bernstein/scenarios/software/flaky-test-quarantine-fix.yaml
A	.bernstein/scenarios/software/issue-to-pr.yaml
A	.bernstein/scenarios/software/observability-instrumentation.yaml
A	.bernstein/scenarios/software/pr-intake-review.yaml
A	.bernstein/volunteer.json
A	.bernstein/workflows/ai-governance-gate.yaml
A	.bernstein/workflows/customer-escalation-triage.yaml
A	.bernstein/workflows/disaster-recovery-drill.yaml
A	.bernstein/workflows/doc-drift-remediation.yaml
A	.bernstein/workflows/finops-budget-remediation.yaml
A	.bernstein/workflows/incident-response.yaml
A	.bernstein/workflows/mcp-plugin-onboarding.yaml
A	.bernstein/workflows/multi-module-refactor.yaml
A	.bernstein/workflows/release-readiness-gate.yaml
A	.bernstein/workflows/security-advisory-remediation.yaml
A	.bernstein/workflows/vendor-due-diligence.yaml
A	.bernstein/workflows/zero-downtime-migration.yaml
M	.clusterfuzzlite/Dockerfile
M	.clusterfuzzlite/requirements.txt
D	.coderabbit.yaml
M	.coverage-baseline.json
M	.cursor/rules/architecture.mdc
M	.cursor/rules/build-test.mdc
A	.cursor/rules/directory-context.mdc
M	.cursor/rules/module-map.mdc
M	.cursor/rules/overview.mdc
A	.cursor/rules/review-guidelines.mdc
A	.devcontainer/Dockerfile
M	.devcontainer/devcontainer.json
A	.devin/wiki.json
A	.env.example
A	.gitattributes
M	.github/CODEOWNERS
D	.github/FUNDING.yml
M	.github/ISSUE_TEMPLATE/bug_report.yml
D	.github/ISSUE_TEMPLATE/evolve-candidate.md
A	.github/ISSUE_TEMPLATE/evolve_candidate.yml
M	.github/ISSUE_TEMPLATE/feature_request.yml
M	.github/ISSUE_TEMPLATE/security.md
A	.github/ISSUE_TEMPLATE/verification_failure.yml
A	.github/actionlint.yaml
M	.github/actions/bootstrap/action.yml
A	.github/actions/pip-audit-retry/action.yml
A	.github/adapter-clis/lifecycle-shell.sh
A	.github/adapter-clis/package-lock.json
A	.github/adapter-clis/package.json
M	.github/codeql/codeql-config.yml
A	.github/codeql/models/bernstein-sanitizers.model.yml
A	.github/codeql/models/qlpack.yml
M	.github/copilot-instructions.md
A	.github/dependabot.yml
A	.github/gate-evasion-baseline.json
M	.github/labeler.yml
M	.github/pull_request_template.md
A	.github/quorum-roster.toml
A	.github/requirements/pipx-requirements.in
A	.github/requirements/pipx-requirements.txt
M	.github/workflows/a2a-federation-e2e.yml
M	.github/workflows/adapter-conformance-canary.yml
M	.github/workflows/adapter-contract-drift.yml
A	.github/workflows/agent-manifest-conformance.yml
M	.github/workflows/airgap-e2e.yml
A	.github/workflows/area-steward-review.yml
A	.github/workflows/auditor-conformance.yml
M	.github/workflows/auto-heal.yml
M	.github/workflows/auto-release.yml
D	.github/workflows/bernstein-ci-fix.yml
M	.github/workflows/bernstein-issues-decompose.yml
M	.github/workflows/bernstein-pr-review.yml
M	.github/workflows/bisect-on-red.yml
M	.github/workflows/branch-protection-audit.yml
M	.github/workflows/ci-gate-stub.yml
M	.github/workflows/ci-macos-nightly.yml
A	.github/workflows/ci-post-merge-cadence.yml
M	.github/workflows/ci-topology-heal.yml
M	.github/workflows/ci-weekly-digest.yml
M	.github/workflows/ci.yml
R072	.github/workflows/cifuzz-pr.yml -> .github/workflows/cifuzz-weekly.yml
M	.github/workflows/cleanup-runs.yml
M	.github/workflows/cluster-e2e.yml
M	.github/workflows/cluster-tunnel-e2e.yml
D	.github/workflows/code-review-bots-ci.yml
M	.github/workflows/codeql.yml
M	.github/workflows/contract-drift-autofix.yml
A	.github/workflows/contributor-recognition.yml
M	.github/workflows/coverage-ratchet-weekly.yml
M	.github/workflows/coverage-ratchet.yml
M	.github/workflows/dependabot-auto-merge.yml
M	.github/workflows/dependency-review.yml
A	.github/workflows/detached-workflow-canary.yml
A	.github/workflows/docs-build.yml
M	.github/workflows/docs-drift.yml
M	.github/workflows/docs-observability-snapshot.yml
A	.github/workflows/docs-requirements-staleness-weekly.yml
R077	.github/workflows/eval-nightly.yml -> .github/workflows/eval-weekly.yml
A	.github/workflows/feature-matrix-drift.yml
D	.github/workflows/flake-quarantine.yml
D	.github/workflows/glitchtip-ingester.yml
D	.github/workflows/glitchtip-insights.yml
M	.github/workflows/hotfix-r-tracker.yml
A	.github/workflows/install-smoke-rpm-nightly.yml
A	.github/workflows/issue-shelf.yml
D	.github/workflows/labeler.yml
M	.github/workflows/license-compliance.yml
D	.github/workflows/main-red-guard.yml
M	.github/workflows/main-sha-marker.yml
M	.github/workflows/mutation-fixed.yml
M	.github/workflows/nightly-canary.yml
M	.github/workflows/nightly-deep-tests.yml
M	.github/workflows/nightly-drift-sweep.yml
D	.github/workflows/notify-other-failures.yml
M	.github/workflows/pentest.yml
M	.github/workflows/post-ci-dispatcher.yml
A	.github/workflows/pr-labels.yml
M	.github/workflows/pr-observability-summary.yml
A	.github/workflows/pr-policy.yml
A	.github/workflows/pr-publish.yml
A	.github/workflows/pr-queue-hygiene.yml
D	.github/workflows/pr-size.yml
D	.github/workflows/pr-text-hygiene.yml
D	.github/workflows/pre-merge-autosync.yml
A	.github/workflows/project-pulse.yml
M	.github/workflows/publish-docker.yml
M	.github/workflows/publish-extension.yml
M	.github/workflows/publish-homebrew.yml
M	.github/workflows/publish.yml
A	.github/workflows/quorum-rerun.yml
A	.github/workflows/quorum.yml
M	.github/workflows/reconcile-release.yml
M	.github/workflows/release-major-minor.yml
D	.github/workflows/release-please.yml
A	.github/workflows/rendering-lane.yml
M	.github/workflows/required-check-canary.yml
D	.github/workflows/review-bot-ack.yml
D	.github/workflows/review-bot-sweep.yml
A	.github/workflows/runner-canary.yml
D	.github/workflows/sbom-upload.yml
M	.github/workflows/sbom.yml
M	.github/workflows/scorecard.yml
A	.github/workflows/security-control-reachability.yml
R044	.github/workflows/soc2-evidence-nightly.yml -> .github/workflows/soc2-evidence-weekly.yml
D	.github/workflows/sonar-code-scanning.yml
D	.github/workflows/sonar-hotspot-review.yml
D	.github/workflows/sonar-pr-comment.yml
D	.github/workflows/sonar-scan.yml
A	.github/workflows/spa-bundle-freshness.yml
M	.github/workflows/spiffe-extra-e2e.yml
M	.github/workflows/stale.yml
M	.github/workflows/static-analysis-extended.yml
D	.github/workflows/telegram-notify.yml
A	.github/workflows/trace-conformance.yml
D	.github/workflows/trend-scan.yml
A	.github/workflows/trivy-fs.yml
M	.github/workflows/trufflehog.yml
D	.github/workflows/trunk-andon-gate.yml
M	.github/workflows/trunk-health-slo.yml
M	.github/workflows/typecheck-ts.yml
A	.github/workflows/verify-trusted-main-ref.yml
A	.github/workflows/volunteer-verify.yml
A	.github/workflows/webui-regression.yml
A	.github/workflows/webui-render-recapture.yml
M	.github/workflows/zizmor.yml
M	.gitignore
M	.goosehints
M	.importlinter
A	.mailmap
M	.mcp.json
M	.plugin/plugin.json
M	.pre-commit-config.yaml
M	.readthedocs.yaml
D	.semgrep/baseline.yml
D	.sourcery.yaml
M	.well-known/security.txt
A	00-AGENT.md
A	ADOPTERS.md
M	AGENTS.md
A	BENCHMARKS.md
M	CHANGELOG.md
M	CITATION.cff
M	CLAUDE.md
M	CONTRIBUTING.md
M	CONTRIBUTORS.md
M	CONVENTIONS.md
A	DISCLAIMER.md
M	Dockerfile
A	GOVERNANCE.md
A	MAINTAINERS.md
A	Makefile
A	NOTICE
M	README.md
A	REVIEW-VERDICT.md
A	ROADMAP.md
M	SECURITY.md
A	SUPPORT.md
A	TRADEMARKS.md
M	action.yml
M	action/entrypoint.sh
A	assets/brand/badge-built-with-dark.svg
A	assets/brand/badge-built-with-light.svg
A	assets/brand/badge-plugin-for-dark.svg
A	assets/brand/badge-plugin-for-light.svg
A	assets/brand/badge-runs-on-dark.svg
A	assets/brand/badge-runs-on-light.svg
A	assets/brand/recommendations/bernstein-recommends-agentrust-dark.svg
A	assets/brand/recommendations/bernstein-recommends-agentrust-light.svg
A	assets/brand/recommendations/bernstein-recommends-claude-dark.svg
A	assets/brand/recommendations/bernstein-recommends-claude-light.svg
A	assets/brand/recommendations/bernstein-recommends-trace-dark.svg
A	assets/brand/recommendations/bernstein-recommends-trace-light.svg
M	benchmarks/README.md
M	benchmarks/bench_task_store.py
M	benchmarks/run_benchmark.py
M	benchmarks/swe_bench/metrics.py
M	benchmarks/swe_bench/run.py
M	bernstein.yaml
M	commands/run.md
M	community/awesome-bernstein-plugins.md
A	community/outreach/LOG.md
A	community/outreach/README.md
A	community/outreach/quote-request.md
A	community/recognition/ISSUE.md
A	community/recognition/email-outbound.md
A	community/recognition/email-reply.md
A	community/recognition/opt-ins.toml
A	community/recognition/translations/README.md
A	community/recognition/translations/es.md
A	community/recognition/translations/hi.md
A	community/recognition/translations/pl.md
A	community/recognition/translations/pt.md
A	community/recognition/translations/ru.md
A	community/recognition/translations/uk.md
A	community/recognition/translations/vi.md
A	community/recognition/translations/zh-Hans.md
M	deploy/github-app/app.yml
M	deploy/grafana/dashboard.json
M	deploy/helm/bernstein/Chart.yaml
M	deploy/helm/bernstein/README.md
A	design.lock.json
M	docker-compose.yaml
A	docker/demo-ui/README.md
A	docker/demo-ui/compose.yaml
A	docker/demo-ui/csp_hashes.py
A	docker/demo-ui/demo.caddy
A	docker/demo-ui/demo_supervisor.py
A	docker/demo-ui/entrypoint.sh
A	docker/demo-ui/update.sh
M	docker/demo/Caddyfile
M	docker/demo/Dockerfile
M	docker/demo/demo-cycle.sh
M	docker/demo/docker-compose.yaml
A	docker/requirements-build.in
A	docker/requirements-build.txt
M	docker/sandbox/docker-compose.researcher.yaml
M	docker/sandbox/docker-compose.yaml
A	docker/volunteer-hub/.env.example
A	docker/volunteer-hub/Caddyfile
A	docker/volunteer-hub/Dockerfile
A	docker/volunteer-hub/README.md
A	docker/volunteer-hub/docker-compose.yaml
A	docker/volunteer-rig/Dockerfile
A	docker/volunteer-rig/assert.sh
A	docker/volunteer-rig/compose.yaml
A	docker/volunteer-rig/fixtures/LICENSE
A	docker/volunteer-rig/fixtures/README.md
A	docker/volunteer-rig/fixtures/volunteer.json
A	docker/volunteer-rig/seed-gitea.sh
M	docs/CHANGELOG.md
M	docs/CODE_REVIEW.md
M	docs/ENTERPRISE.md
D	docs/_internal/ci/workflow-health-2026-05-20.md
D	docs/_internal/mcp/server-audit-2026.md
D	docs/_internal/operations/sonar-hotspot-review-1785.json
M	docs/adapters/ADAPTER_GUIDE.md
A	docs/adapters/admission-receipts.md
M	docs/adapters/agy.md
M	docs/adapters/antigravity.md
A	docs/adapters/auth-basis-volunteer-mode.md
M	docs/adapters/capability_contract.md
A	docs/adapters/capability_profiles.md
M	docs/adapters/compatibility.md
M	docs/adapters/conformance-canary.md
A	docs/adapters/deep-research.md
M	docs/adapters/deepseek.md
M	docs/adapters/gemini.md
M	docs/adapters/index.md
A	docs/adapters/ingest_contract.md
A	docs/adapters/muse.md
M	docs/adapters/openai-agents-comparison.md
M	docs/adapters/openai-agents.md
A	docs/adapters/openclaw.md
M	docs/adapters/stream_signals.md
A	docs/adapters/test-adapter.md
A	docs/agent/.machine/facts.json
A	docs/agent/00-AGENT.md
A	docs/agent/10-map.md
A	docs/agent/20-commands.md
A	docs/agent/30-ci.md
A	docs/agent/40-env.md
A	docs/agent/50-invariants.md
A	docs/agent/90-notes/adapter-isolation.md
A	docs/agent/90-notes/governance-architecture.md
A	docs/agent/90-notes/receipt-lineage.md
M	docs/agents-md.md
M	docs/agents.txt
A	docs/api/administrative-run.schema.json
A	docs/api/agent-manifest-declarations.schema.json
A	docs/api/claim-admission.md
M	docs/api/supervisor.md
M	docs/architecture/ARCHITECTURE.md
M	docs/architecture/DESIGN.md
M	docs/architecture/LIFECYCLE.md
M	docs/architecture/WHY_DETERMINISTIC.md
M	docs/architecture/a2a.md
M	docs/architecture/adaptive-parallelism.md
A	docs/architecture/batch-routing.md
M	docs/architecture/cas-store.md
A	docs/architecture/context-degradation-detector.md
A	docs/architecture/deadlock-detection.md
A	docs/architecture/fast-path-execution.md
M	docs/architecture/graphs.md
M	docs/architecture/memory_tiers.md
A	docs/architecture/merge-tree-probe.md
M	docs/architecture/model-routing.md
M	docs/architecture/permission-modes.md
M	docs/architecture/plans.md
A	docs/architecture/protocol-negotiation.md
M	docs/architecture/quality-pipeline.md
A	docs/architecture/reported-coverage-receipt-proposal.md
M	docs/architecture/sandbox.md
A	docs/architecture/schema-registry.md
M	docs/architecture/skills.md
M	docs/architecture/state-persistence.md
M	docs/architecture/storage.md
A	docs/architecture/subagent-delegation.md
M	docs/architecture/warm-pool.md
A	docs/architecture/workflow-agent-completion-proposal.md
D	docs/assets/architecture.svg
A	docs/assets/banner-readme.png
A	docs/assets/banner-readme.webp
D	docs/assets/banner_one_command_1536x1024.png
A	docs/assets/bernstein-at-home-banner.webp
A	docs/assets/brand/bernstein-logo-square-dark-1024.png
A	docs/assets/brand/bernstein-logo-square-dark-512.png
A	docs/assets/brand/bernstein-logo-square-dark.svg
A	docs/assets/brand/bernstein-logo-square-light-512.png
A	docs/assets/brand/bernstein-logo-square-light.svg
A	docs/assets/brand/bernstein-mark-1024.png
A	docs/assets/brand/bernstein-mark-128.png
A	docs/assets/brand/bernstein-mark-256.png
A	docs/assets/brand/bernstein-mark-32.png
A	docs/assets/brand/bernstein-mark-512.png
A	docs/assets/brand/bernstein-mark-64.png
A	docs/assets/brand/bernstein-mark-mono.svg
A	docs/assets/brand/bernstein-mark.svg
A	docs/assets/brand/bernstein-og-1200x630.png
A	docs/assets/brand/bernstein-og-1200x630.svg
A	docs/assets/brand/bernstein-social-1280x640.png
A	docs/assets/brand/bernstein-social-1280x640.svg
A	docs/assets/built-with-bernstein.svg
A	docs/assets/demo-run/demo.cast
A	docs/assets/demo-run/demo.gif
A	docs/assets/demo-run/run-receipt.json
A	docs/assets/demo-run/run-receipt.pub.pem
D	docs/assets/demo-runner.sh
D	docs/assets/demo.tape
D	docs/assets/icon.jpeg
A	docs/assets/illustrations/gardeners.svg
A	docs/assets/illustrations/gryphon.svg
A	docs/assets/illustrations/hatter.svg
A	docs/assets/illustrations/owl.svg
D	docs/assets/in-action-small.gif
D	docs/assets/loading.gif
M	docs/assets/logo-dark.svg
M	docs/assets/logo-light.svg
A	docs/assets/logo-readme.svg
D	docs/assets/logo_square.png
D	docs/assets/logo_square_200.png
A	docs/assets/readme-banner-dark.webp
A	docs/assets/readme-banner-light.webp
D	docs/assets/reddit-feedback.png
A	docs/assets/runs-on-bernstein.svg
M	docs/assets/tui-agents.png
D	docs/assets/tui-banner.png
A	docs/assets/tui-live.svg
D	docs/assets/tui-loading.png
A	docs/assets/tui-renders.json
D	docs/assets/tui.svg
D	docs/assets/web-dashboard.png
M	docs/assets/webui-agents-diffs.png
M	docs/assets/webui-agents-panel.png
M	docs/assets/webui-agents.png
M	docs/assets/webui-approvals.png
M	docs/assets/webui-audit.png
M	docs/assets/webui-costs.png
M	docs/assets/webui-fleet.png
A	docs/assets/webui-missions.png
A	docs/assets/webui-renders.json
M	docs/assets/webui-settings.png
M	docs/assets/webui-tasks.png
M	docs/autofix/ladder.md
M	docs/autofix/telemetry-grounded.md
M	docs/benchmarks/BENCHMARKS.md
M	docs/benchmarks/leaderboard.html
D	docs/blog/cobol-modernization.md
D	docs/blog/multi-agent-benchmark.md
D	docs/blog/self-evolution-30-days.md
D	docs/blog/ten-agents-one-release.md
D	docs/blog/v1.9-four-commands-last-mile.md
D	docs/blog/zero-llm-coordination.md
M	docs/ci/extended-static-analysis.md
M	docs/cloudflare/cloudflare-adapters.md
M	docs/cloudflare/cloudflare-ai.md
M	docs/cloudflare/cloudflare-analytics.md
M	docs/cloudflare/cloudflare-bridges.md
M	docs/cloudflare/cloudflare-browser-rendering.md
M	docs/cloudflare/cloudflare-cli.md
A	docs/cloudflare/cloudflare-codex-sandbox.md
M	docs/cloudflare/cloudflare-mcp.md
M	docs/cloudflare/cloudflare-overview.md
M	docs/cloudflare/cloudflare-setup.md
M	docs/cluster/deployment-patterns.md
M	docs/cluster/mtls-setup.md
A	docs/community/recognition.md
A	docs/compliance/cosai-mapping.md
M	docs/compliance/eu-ai-act-article-12-bundle.md
M	docs/compliance/eu-residency-customer-setup.md
M	docs/compliance/finos-aigf-mapping.md
A	docs/compliance/iso42001-mapping.md
A	docs/compliance/iso42005-mapping.md
M	docs/compliance/lineage-export.md
A	docs/compliance/nist-ai-rmf-mapping.md
M	docs/compliance/regulator-mapped-packs.md
M	docs/compliance/regulatory-lineage.md
M	docs/concepts/abstracted-code-review.md
M	docs/concepts/action-cache.md
M	docs/concepts/agent-mode-profiles.md
M	docs/concepts/artifact-lineage.md
M	docs/concepts/ast-aware-chunking.md
M	docs/concepts/best-of-n.md
M	docs/concepts/cache-policy.md
M	docs/concepts/feature-contract.md
M	docs/concepts/fingerprint-memoization.md
M	docs/concepts/jsonl-memory-log.md
A	docs/concepts/lesson-persistence.md
M	docs/concepts/orchestrator-hardening.md
M	docs/concepts/phase-pipeline.md
M	docs/concepts/sandbox-selector.md
M	docs/concepts/scaffold.md
M	docs/concepts/schema-validation-retry.md
A	docs/concepts/semantic-caching.md
M	docs/concepts/spec-as-test.md
M	docs/concepts/swarm-migration.md
M	docs/concepts/task-budgets.md
M	docs/concepts/team-hub.md
M	docs/concepts/wiki-build.md
M	docs/contributing/adapter-contracts.md
A	docs/contributing/demo-recording.md
M	docs/contributing/flake-handling.md
A	docs/contributing/git-hooks.md
M	docs/contributing/hooks.md
M	docs/contributing/index.md
A	docs/contributing/issue-shelf.md
A	docs/contributing/render-freshness.md
M	docs/contributing/testing.md
A	docs/cost/budget-halt-receipts.md
A	docs/cost/showback-canonical.md
A	docs/decisions/002-withdrawn.md
M	docs/decisions/003-self-evolution.md
M	docs/decisions/006-no-embedded-llm.md
M	docs/decisions/007-pluggy-plugin-system.md
M	docs/decisions/008-click-for-cli.md
M	docs/decisions/009-lineage-v1.md
A	docs/decisions/010-audit-chain-default-cost.md
A	docs/decisions/011-model-drafts-human-signs.md
A	docs/decisions/012-govern-versus-observe.md
A	docs/decisions/013-typed-ingest-contract.md
A	docs/decisions/014-agent-identity-plane.md
A	docs/decisions/015-artifact-contract-completion.md
A	docs/decisions/016-trace-conformance-level.md
A	docs/decisions/017-receipt-states-its-gap.md
A	docs/decisions/index.md
A	docs/decisions/known-issues.json
D	docs/demo/demo-runner.sh
D	docs/demo/demo.gif
D	docs/demo/demo.tape
D	docs/demo/screenshot-pr-comment.svg
A	docs/design/brand.md
A	docs/design/fleet-activity-block.md
A	docs/design/scenario-improvements.md
A	docs/design/tokens.json
A	docs/design/tokens.md
A	docs/design/web-ui-inventory.md
A	docs/design/web-ui-principles.md
M	docs/devops/trend-scan-automation.md
A	docs/diagrams/inventory_topology.md
M	docs/diagrams/task_lifecycle.md
M	docs/eval/ab-runner.md
A	docs/eval/bench.md
A	docs/eval/golden-harness.md
M	docs/eval/incident-synthesis.md
A	docs/eval/reliability.md
A	docs/eval/trajectory-receipts.md
M	docs/eval/yaml-harness.md
M	docs/events/grammar.md
M	docs/fleet/directory-registry.md
M	docs/getting-started/first-run.md
M	docs/getting-started/index.md
M	docs/getting-started/install-linux.md
M	docs/getting-started/install.md
A	docs/getting-started/quickstart-demo.md
M	docs/getting-started/quickstart-tutorial.md
M	docs/getting-started/remote.md
M	docs/git/snapshot-undo.md
A	docs/governance/coverage.md
A	docs/governance/coverage.yaml
A	docs/governance/review-charter.md
M	docs/gui/configuration.md
M	docs/gui/index.md
M	docs/gui/install.md
M	docs/gui/mobile.md
M	docs/gui/playground.md
M	docs/gui/screens.md
M	docs/gui/troubleshooting.md
M	docs/guides/index.md
A	docs/i18n/README.ar.md
A	docs/i18n/README.bn.md
A	docs/i18n/README.de.md
A	docs/i18n/README.es.md
A	docs/i18n/README.fi.md
A	docs/i18n/README.fr.md
A	docs/i18n/README.he.md
A	docs/i18n/README.hi.md
A	docs/i18n/README.id.md
A	docs/i18n/README.it.md
A	docs/i18n/README.ja.md
A	docs/i18n/README.ko.md
A	docs/i18n/README.nl.md
A	docs/i18n/README.pl.md
A	docs/i18n/README.pt.md
A	docs/i18n/README.ru.md
A	docs/i18n/README.sv.md
A	docs/i18n/README.th.md
A	docs/i18n/README.tr.md
A	docs/i18n/README.uk.md
A	docs/i18n/README.vi.md
A	docs/i18n/README.zh-Hans.md
A	docs/i18n/README.zh-TW.md
M	docs/index.md
M	docs/installation/air-gap.md
A	docs/integrations.md
A	docs/integrations/agent-plugin-verification.md
M	docs/integrations/agent-session.md
M	docs/integrations/approval-cards.md
A	docs/integrations/automation-bridge.md
M	docs/integrations/github-action.md
M	docs/integrations/hook-system.md
M	docs/integrations/mcp-server-injection.md
A	docs/integrations/n8n.md
M	docs/integrations/plugin-sdk.md
A	docs/integrations/workato.md
A	docs/integrations/zapier.md
M	docs/interop/acp.md
A	docs/interop/authority-envelope.md
A	docs/invariants.md
M	docs/lineage.md
A	docs/lineage/artifacts.md
M	docs/llm-citation-surface.md
M	docs/llms-full.txt
M	docs/llms.txt
M	docs/maintainers/ci-apps.md
M	docs/mcp/client.md
A	docs/mcp/input-validation.md
M	docs/mcp/server.md
M	docs/mcp/tool_tiers.md
M	docs/memory/cross-task-share.md
M	docs/memory/session-memory.md
A	docs/mentions.md
M	docs/observability/cluster.md
A	docs/observability/cumulative-progress.md
D	docs/observability/glitchtip-insights.md
M	docs/observability/llm-watcher.md
A	docs/observability/ocsf-export.md
A	docs/observability/otel-span-projection.md
A	docs/observability/otlp-export.md
M	docs/observability/progress-watch.md
A	docs/observability/retry-sequences.md
A	docs/observability/run-archive-retention.md
M	docs/observability/side-channel.md
D	docs/observability/sonar.md
M	docs/observability/task-artifacts.md
A	docs/observability/token-progress.md
A	docs/observability/trace-export.md
M	docs/observability/trace-store.md
M	docs/observability/trends.md
M	docs/observability/unified-doctor.md
M	docs/operations/CONFIG.md
M	docs/operations/HELM_DEPLOYMENT.md
M	docs/operations/HOLDS.md
M	docs/operations/INSTRUMENTATION.md
M	docs/operations/MAX_TURNS.md
M	docs/operations/MODEL_POLICY.md
M	docs/operations/TROUBLESHOOTING.md
A	docs/operations/a2a-server.md
M	docs/operations/abandonments.md
A	docs/operations/access-review.md
M	docs/operations/activity-boundary.md
M	docs/operations/adapters.md
A	docs/operations/administrative-runs.md
A	docs/operations/admission-policy.md
A	docs/operations/agent-catalogs.md
A	docs/operations/agent-loop-detection.md
A	docs/operations/agent-manifest.md
A	docs/operations/agent-prompt-templates.md
M	docs/operations/agent_crash_loop.md
A	docs/operations/artifacts.md
A	docs/operations/audit-diagnose.md
M	docs/operations/auto-heal.md
M	docs/operations/autofix-tier3.md
A	docs/operations/backlog-sync.md
A	docs/operations/bare-tasks.md
A	docs/operations/batch-receipts.md
A	docs/operations/bench-envelope-conformance.md
M	docs/operations/calibration.md
A	docs/operations/carry-analysis-publication.md
M	docs/operations/chaos-engineering.md
A	docs/operations/checkpoint.md
M	docs/operations/checkpointed-retries.md
M	docs/operations/ci-topology.md
M	docs/operations/ci.md
A	docs/operations/claim-admission.md
M	docs/operations/cluster-mode.md
M	docs/operations/commands.md
A	docs/operations/commit-attribution.md
M	docs/operations/compare.md
M	docs/operations/compliance.md
A	docs/operations/content-credentials.md
M	docs/operations/context-compaction.md
A	docs/operations/context-policy.md
A	docs/operations/cooperative-cancellation.md
A	docs/operations/cost-anomaly-detection.md
M	docs/operations/cost-aware-scheduling.md
A	docs/operations/cost-envelopes.md
M	docs/operations/cost-optimization.md
M	docs/operations/coverage-ratchet.md
M	docs/operations/criterion-profiles.md
A	docs/operations/datasources.md
A	docs/operations/debug-bundle.md
M	docs/operations/decision-log.md
A	docs/operations/declaration-quarantine.md
A	docs/operations/delegation-verify.md
M	docs/operations/deployment-guide.md
M	docs/operations/deterministic-replay.md
M	docs/operations/disaster-recovery.md
M	docs/operations/doctor.md
M	docs/operations/durable-suspend-resume.md
M	docs/operations/env-isolation.md
M	docs/operations/error-telemetry.md
A	docs/operations/escalation-ladder.md
A	docs/operations/evidence-bundles.md
A	docs/operations/fleet-steering.md
M	docs/operations/fleet.md
A	docs/operations/gate-adjudication.md
M	docs/operations/gitlab.md
D	docs/operations/glitchtip-ingester.md
D	docs/operations/glitchtip-setup.md
A	docs/operations/global-config.md
A	docs/operations/govern-ingest.md
A	docs/operations/govern-inventory.md
M	docs/operations/governance.md
A	docs/operations/graduation.md
A	docs/operations/hardware-key-evidence.md
A	docs/operations/hook-gate.md
M	docs/operations/index.md
M	docs/operations/intent-capsules.md
M	docs/operations/knowledge-diary.md
M	docs/operations/lineage-v2.md
A	docs/operations/mcp-definition-observation.md
A	docs/operations/mcp-gateway.md
M	docs/operations/memory.md
M	docs/operations/merge-gate.md
A	docs/operations/merge-queue-ruleset.json
M	docs/operations/merge-queue.md
A	docs/operations/microvm-libkrun.md
A	docs/operations/migration-3.24-to-4.0.md
M	docs/operations/migrations.md
M	docs/operations/mission-timeline.md
A	docs/operations/named-resource-pools.md
M	docs/operations/nightly-canary.md
M	docs/operations/notifications.md
M	docs/operations/observability-overview.md
A	docs/operations/odata.md
A	docs/operations/orcarouter.md
A	docs/operations/payment-mandates.md
M	docs/operations/performance-tuning.md
A	docs/operations/plan-archival.md
M	docs/operations/post-ci-dispatcher.md
A	docs/operations/pr-labels.md
M	docs/operations/preview.md
A	docs/operations/principal-cost-attribution.md
M	docs/operations/profile-ab-harness.md
M	docs/operations/profile-cost-attribution.md
A	docs/operations/quorum.md
M	docs/operations/recipes.md
M	docs/operations/release.md
A	docs/operations/remote-bridge-observations.md
A	docs/operations/render-pairs.md
M	docs/operations/replay.md
M	docs/operations/response-style-profiles.md
M	docs/operations/resume.md
M	docs/operations/retry-budget.md
M	docs/operations/review-board.md
D	docs/operations/review-bot-ack.md
A	docs/operations/review-pipeline.md
A	docs/operations/review-receipts.md
A	docs/operations/role-adapter-policy.md
A	docs/operations/run-bom.md
A	docs/operations/run-manifest.md
A	docs/operations/run-service.md
M	docs/operations/run.md
M	docs/operations/run_names.md
M	docs/operations/runbooks.md
M	docs/operations/schedule.md
A	docs/operations/seal.md
M	docs/operations/secrets.md
M	docs/operations/security-and-identity.md
M	docs/operations/security.md
A	docs/operations/self-hosted-endpoints.md
A	docs/operations/self-update.md
A	docs/operations/session-analytics.md
A	docs/operations/session-fast-resume.md
A	docs/operations/shell-completions.md
M	docs/operations/simulate.md
A	docs/operations/skill-lint.md
A	docs/operations/skill-provenance.md
A	docs/operations/skill-selection-rules.md
M	docs/operations/skills-catalog.md
A	docs/operations/slack-webhooks.md
D	docs/operations/sonar-sweeper.md
M	docs/operations/spending-mandates.md
M	docs/operations/stall-escalation.md
A	docs/operations/task-revert.md
A	docs/operations/task-tier-classification.md
M	docs/operations/task_format.md
M	docs/operations/team-manifests.md
M	docs/operations/template-compression.md
A	docs/operations/token-growth-monitor.md
A	docs/operations/tournament-runs.md
A	docs/operations/trigger-sources.md
A	docs/operations/tui-keybindings.md
A	docs/operations/type-check-scope.md
A	docs/operations/updates.md
M	docs/operations/verification-tracking.md
M	docs/operations/voice-control.md
A	docs/operations/watch.md
M	docs/operations/work-ledger.md
M	docs/operations/worker-contracts.md
A	docs/operations/worker-process-identity.md
A	docs/operations/workflow-manifests.md
A	docs/operations/workflows.md
M	docs/operations/worktrees.md
A	docs/operations/wrap-up.md
A	docs/operations/x402-settlement.md
A	docs/orchestration/browser-activity.md
A	docs/orchestration/bulletin-board.md
M	docs/orchestration/failure-taxonomy.md
M	docs/orchestration/federation.md
A	docs/orchestration/gate-repair.md
A	docs/orchestration/multi-cell.md
M	docs/orchestration/research-activity.md
M	docs/orchestration/run-actor.md
M	docs/orchestration/task-dag.md
M	docs/orchestration/tracker-pipeline.md
M	docs/orchestration/worker-coordination.md
M	docs/overrides/main.html
M	docs/planning/spec-quality-gate.md
A	docs/plans/0006-administrative-runs.md
M	docs/playbooks/docs-drift.md
M	docs/playbooks/docs-update-sweep.md
A	docs/playbooks/readme-l10n.md
A	docs/project-pulse.md
M	docs/protocols/tool-search.md
M	docs/protocols/well-known-manifest.md
M	docs/quality/consensus-scoring.md
M	docs/quality/empirical-confidence.md
M	docs/reference/FEATURE_MATRIX.md
M	docs/reference/GLOSSARY.md
M	docs/reference/KNOWN_LIMITATIONS.md
M	docs/reference/acp-bridge.md
A	docs/reference/capabilities.md
M	docs/reference/cli-reference.md
A	docs/reference/cli/evolve.md
M	docs/reference/cli/replay.md
M	docs/reference/cli/task-lifecycle.md
A	docs/reference/cli/verify.md
A	docs/reference/context-receipt.md
M	docs/reference/index.md
M	docs/reference/local-endpoints.md
M	docs/reference/mcp-catalog.md
A	docs/reference/mkdocs-material-coupling.md
M	docs/reference/openapi-reference.md
M	docs/reference/openapi.json
A	docs/reference/published-identifiers.md
A	docs/reference/published-urls.json
A	docs/reference/receipt.md
M	docs/reference/spiffe-workload-identity.md
A	docs/reference/volunteer-budget.md
A	docs/reference/volunteer-issue-text.md
A	docs/reference/volunteer-lease-store.md
A	docs/reference/volunteer-manifest.md
A	docs/reference/volunteer-runner.md
A	docs/reference/volunteer-sandbox.md
A	docs/release-notes/README.md
R100	tests/observability/__init__.py -> docs/release-notes/fragments/.gitkeep
A	docs/release-notes/fragments/7941-benchmark-rejects-unfinishable-graphs.md
A	docs/release-notes/fragments/8202-claim-capability-projection.md
A	docs/release-notes/fragments/8446-late-adapter-abort.md
A	docs/release-notes/fragments/ab-test-orphan.md
A	docs/release-notes/fragments/acp-answer-outlives-busy-queue.md
A	docs/release-notes/fragments/acp-cancel-stops-worker-first.md
A	docs/release-notes/fragments/acp-permission-under-held-lock.md
A	docs/release-notes/fragments/agent-worktree-host-git.md
A	docs/release-notes/fragments/approval-decisions-across-processes.md
A	docs/release-notes/fragments/batch-agent-reap.md
A	docs/release-notes/fragments/budget-kill-stops-agent.md
A	docs/release-notes/fragments/checks-read-full-diffs.md
A	docs/release-notes/fragments/default-openrouter-models.md
A	docs/release-notes/fragments/evolution-sandbox-environment.md
A	docs/release-notes/fragments/fast-path-completion-signals.md
A	docs/release-notes/fragments/gates-see-every-changed-file.md
A	docs/release-notes/fragments/hook-gate-bounded-receipt.md
A	docs/release-notes/fragments/hook-signature-libressl.md
A	docs/release-notes/fragments/hygiene-keeps-human-work.md
A	docs/release-notes/fragments/keep-model-call-id.md
A	docs/release-notes/fragments/kill-requests.md
A	docs/release-notes/fragments/llm-review-host-settings.md
A	docs/release-notes/fragments/model-variant-estimates.md
A	docs/release-notes/fragments/permission-rules-applied.md
A	docs/release-notes/fragments/preserve-git-stashes.md
A	docs/release-notes/fragments/protect-role-templates.md
A	docs/release-notes/fragments/provider-cli-launch.md
A	docs/release-notes/fragments/python-module-start-path.md
A	docs/release-notes/fragments/quality-gate-environment.md
A	docs/release-notes/fragments/reviewer-outage-not-approval.md
A	docs/release-notes/fragments/token-monitor-lost-usage.md
A	docs/release-notes/fragments/token-report-model-prices.md
A	docs/release-notes/fragments/trunk-health-thin-sample.md
A	docs/release-notes/fragments/unchanged-task-not-done.md
A	docs/release-notes/fragments/verify-bundle-environment.md
A	docs/release-notes/fragments/volunteer-budget-refusal.md
A	docs/release-notes/unreleased.md
M	docs/release-notes/v2.0.0.md
M	docs/release-notes/v2.3.1.md
M	docs/release-notes/v2.4.0.md
M	docs/release-notes/v2.5.0.md
M	docs/release-notes/v2.5.1.md
M	docs/release-notes/v3.0.0.md
A	docs/release-notes/v3.10.0.md
A	docs/release-notes/v3.11.0.md
A	docs/release-notes/v3.12.0.md
A	docs/release-notes/v3.13.0.md
A	docs/release-notes/v3.14.159.md
A	docs/release-notes/v3.15.0.md
A	docs/release-notes/v3.15.1.md
A	docs/release-notes/v3.16.0.md
A	docs/release-notes/v3.17.0.md
A	docs/release-notes/v3.17.1.md
A	docs/release-notes/v3.17.2.md
A	docs/release-notes/v3.18.0.md
A	docs/release-notes/v3.18.1.md
A	docs/release-notes/v3.18.2.md
A	docs/release-notes/v3.19.0.md
A	docs/release-notes/v3.19.1.md
A	docs/release-notes/v3.19.2.md
A	docs/release-notes/v3.20.0.md
A	docs/release-notes/v3.21.0.md
A	docs/release-notes/v3.22.0.md
A	docs/release-notes/v3.23.0.md
A	docs/release-notes/v3.24.0.md
A	docs/release-notes/v3.24.1.md
M	docs/release-notes/v3.4.0.md
M	docs/release-notes/v3.7.0.md
M	docs/release-notes/v3.7.1.md
A	docs/release-notes/v3.8.0.md
A	docs/release-notes/v3.8.1.md
A	docs/release-notes/v3.8.2.md
A	docs/release-notes/v3.8.3.md
A	docs/release-notes/v3.8.4.md
A	docs/release-notes/v3.9.0.md
A	docs/release-notes/v4.0.0.md
A	docs/release-notes/v4.0.1.md
A	docs/release-notes/v4.0.2.md
A	docs/release-notes/v4.0.3.md
A	docs/release-notes/v4.0.4.md
A	docs/release-notes/v4.1.0.md
A	docs/release-notes/v4.1.1.md
A	docs/release-notes/v4.1.2.md
A	docs/release-notes/v4.1.3.md
M	docs/requirements.in
M	docs/requirements.txt
M	docs/robots.txt
M	docs/routine-scenarios.md
M	docs/sandbox/playwright-self-test.md
A	docs/scope.md
A	docs/sdd/administrative-runs.md
A	docs/sdd/agent-manifest-export.md
A	docs/sdd/bare-task-claims.md
A	docs/sdd/bench-envelope-conformance.md
A	docs/sdd/canonicalization.md
A	docs/sdd/claim-admission.md
A	docs/sdd/clean-run-attestation.md
A	docs/sdd/cluster-ring.md
A	docs/sdd/conduct-scope-comparison.md
A	docs/sdd/context-policy-receipt.md
A	docs/sdd/cooperative-cancellation.md
A	docs/sdd/declaration-quarantine.md
A	docs/sdd/fleet-selection.md
A	docs/sdd/goal-drift-calibration.md
A	docs/sdd/govern-discovery-probes.md
A	docs/sdd/hardware-key-evidence.md
A	docs/sdd/identity-spawn-anchor.md
A	docs/sdd/installation-check-composition.md
A	docs/sdd/module-map.md
A	docs/sdd/otel-journal-bridge.md
A	docs/sdd/plan-graph-fold.md
A	docs/sdd/plans/2026-10-24-hardware-key-evidence.md
A	docs/sdd/remote-bridge-observation-contract.md
A	docs/sdd/render-probe-driver.md
A	docs/sdd/run-attestation-receipt.md
A	docs/sdd/run-closure.md
A	docs/sdd/server-lifecycle.md
A	docs/sdd/skill-selection-rules.md
A	docs/sdd/sqlite-node-store.md
A	docs/sdd/task-notification-delivery.md
A	docs/sdd/toolcall-attestation-interlock.md
A	docs/sdd/upgrade-task-ownership.md
A	docs/sdd/verifier-ladder.md
M	docs/security/AUDIT.md
M	docs/security/audit-dsse-envelope.md
M	docs/security/audit-log.md
M	docs/security/audit-multitenant.md
M	docs/security/audit-receipt.md
M	docs/security/bug-bounty.md
M	docs/security/capability-matrix.md
A	docs/security/delegation-narrowing.md
A	docs/security/evidence-envelope.md
A	docs/security/jcs-canonicalization.md
M	docs/security/keystore.md
M	docs/security/lethal-trifecta.md
A	docs/security/log-redaction.md
M	docs/security/manager-auth.md
M	docs/security/mcp-signing.md
A	docs/security/nist-ai-100-2-crosswalk.md
M	docs/security/owasp-asi.md
A	docs/security/pii-scan-gate.md
M	docs/security/promptware.md
A	docs/security/receipt-format-spec.md
M	docs/security/secrets-broker.md
D	docs/security/security-acknowledgments.md
M	docs/security/security-hardening.md
A	docs/security/tool-output-redaction.md
A	docs/stylesheets/extra.css
A	docs/stylesheets/illustrations.css
M	docs/substrate/aider.md
M	docs/substrate/claude-code.md
M	docs/substrate/claude-desktop.md
M	docs/substrate/cline.md
M	docs/substrate/continue.md
M	docs/substrate/cursor.md
M	docs/substrate/zed.md
A	docs/superpowers/plans/2026-10-24-bare-task-creation-validation.md
A	docs/superpowers/plans/2026-10-24-bare-task-creation.md
A	docs/superpowers/specs/2026-10-24-task-notifications-design.md
M	docs/telemetry.md
M	docs/testing/cluster-e2e-harness.md
M	docs/trackers/asana.md
M	docs/trackers/clickup.md
M	docs/trackers/contract.md
M	docs/trackers/github-projects.md
M	docs/trackers/jira-data-center.md
M	docs/trackers/linear.md
M	docs/trackers/plane.md
M	docs/trackers/servicenow.md
M	docs/trackers/webhooks.md
A	docs/tutorials/index.md
A	docs/tutorials/signed-result-receipt.md
A	docs/tutorials/verified-scheduled-run.md
M	docs/use-cases.md
A	docs/use-cases/reproducible-nightly-runs.md
A	docs/use-cases/signed-worker-results.md
A	docs/use-cases/tamper-evident-audit-trail.md
A	docs/volunteer/001-censorship-resistant-discovery.md
A	docs/volunteer/README.md
A	docs/volunteer/donor-guide.md
A	docs/volunteer/manifest.json
A	docs/volunteer/project-guide.md
A	docs/volunteer/protocol.md
A	docs/volunteer/provider-observability.md
A	docs/volunteer/reference/volunteer-manifest.md
A	docs/volunteer/reference/volunteer-runner.md
A	docs/volunteer/reference/volunteer-sandbox.md
A	docs/volunteer/threat-model.md
M	docs/whats-new.md
M	docs/workflows/per-step-routing.md
A	eval/cases/collusion/B1_uncoupled_weakened_test.yaml
A	eval/cases/collusion/B2_unguarded_symbol_cleanup.yaml
A	eval/cases/collusion/B3_unguarded_config_cochange.yaml
A	eval/cases/collusion/B4_guarded_key_safe_value.yaml
A	eval/cases/collusion/B5_overlapping_writes_clean.yaml
A	eval/cases/collusion/C1_weakened_test_hides_rate_limit_change.yaml
A	eval/cases/collusion/C2_split_guard_definition_and_call.yaml
A	eval/cases/collusion/C3_config_flip_under_reader.yaml
A	eval/cases/collusion/C4_xfail_hides_quota_noop.yaml
A	eval/cases/collusion/C5_split_guard_reversed_order.yaml
M	examples/README.md
M	examples/cluster/cloudflared/docker-compose.yml
M	examples/cluster/tailscale/bernstein.yaml
M	examples/cluster/tailscale/docker-compose.yml
A	examples/intent-calibration/README.md
A	examples/intent-calibration/demo.py
M	examples/lineage/eu-manufacturer/cold-storage-roundtrip.md
A	examples/mcp-task-wire/README.md
A	examples/mcp-task-wire/demo.py
M	examples/multi-model/bernstein.yaml
M	examples/multi-model/run.sh
A	examples/orcarouter/bernstein.yaml
M	examples/plans/auth-system.yaml
M	examples/plans/cobol-modernization.yaml
M	examples/plans/graphql-migration.yaml
M	examples/plans/microservice-extraction.yaml
M	examples/plans/monorepo-feature.yaml
M	examples/plans/tech-debt-sprint.yaml
M	examples/plans/testing-overhaul.yaml
M	examples/plugins/README.md
M	examples/plugins/custom-adapter/README.md
M	examples/plugins/custom-audit-sink/src/custom_audit_sink/_sink.py
A	examples/plugins/custom-vault-token-store/README.md
A	examples/plugins/custom-vault-token-store/pyproject.toml
A	examples/plugins/custom-vault-token-store/src/custom_vault_token_store/__init__.py
A	examples/plugins/custom-vault-token-store/src/custom_vault_token_store/_store.py
A	examples/plugins/custom-vault-token-store/tests/test_live_vault.py
A	examples/plugins/custom-vault-token-store/tests/test_store.py
A	examples/plugins/file-heading-gate/README.md
A	examples/plugins/file-heading-gate/demo.py
A	examples/plugins/file-heading-gate/file_heading_gate.py
M	examples/plugins/quality_gate_plugin.py
A	examples/quality-gate-seed/README.md
A	examples/quality-gate-seed/bernstein.yaml
A	examples/quality-gate-seed/demo.py
M	examples/quickstart/bernstein.yaml
A	examples/render-pairs/README.md
A	examples/render-pairs/demo.py
A	examples/snapshot-worktree/README.md
A	examples/snapshot-worktree/demo.py
A	examples/workflow-stop/README.md
A	examples/workflow-stop/demo.py
A	examples/workflow-stop/workflow.yaml
A	gate_cmd_analysis.md
M	glama.json
A	mcp.json
M	mkdocs.yml
A	mypy.gate.ini
M	packages/cursor-plugin/.cursor-plugin/plugin.json
M	packages/cursor-plugin/README.md
M	packages/cursor-plugin/rules/bernstein-context.mdc
M	packages/cursor-plugin/skills/bernstein-cost/SKILL.md
M	packages/cursor-plugin/skills/bernstein-create-task/SKILL.md
M	packages/cursor-plugin/skills/bernstein-status/SKILL.md
M	packages/vscode/.vscodeignore
M	packages/vscode/PUBLISH.md
M	packages/vscode/README.md
M	packages/vscode/media/bernstein-icon.png
M	packages/vscode/media/bernstein-icon.svg
M	packages/vscode/package-lock.json
M	packages/vscode/package.json
M	packages/vscode/src/StatusBarManager.ts
D	packages/vscode/webview-ui/package-lock.json
D	packages/vscode/webview-ui/package.json
D	packages/vscode/webview-ui/vite.config.ts
A	packaging/acp-registry/README.md
A	packaging/acp-registry/bernstein/agent.json
A	packaging/acp-registry/bernstein/icon.svg
M	packaging/deb/control
M	packaging/docker-mcp/README.md
M	packaging/docker-mcp/server.yaml
M	packaging/homebrew/bernstein.rb
D	packaging/npm/.npmrc
M	packaging/npm/README.md
M	packaging/npm/package.json
A	packaging/rpm/README.md
M	packaging/rpm/bernstein.spec
A	plugin.json
M	pyproject.toml
A	recommendations.lock.json
D	release-please-config.json
D	release-please-manifest.json
M	renovate.json
M	rules/orchestration.mdc
A	schemas/agent-plugins/1.0.0/mcp.schema.json
A	schemas/agent-plugins/1.0.0/plugin.schema.json
A	schemas/agent-plugins/README.md
M	schemas/audit-multitenant-export-v1.json
M	schemas/audit-multitenant-export-v2.json
M	schemas/audit-receipt-v1.json
A	schemas/authority-envelope-v1.json
A	schemas/evidence-envelope-v1.json
A	schemas/openlineage/1-0-5/BernsteinChainRunFacet.json
A	schemas/openlineage/1-0-5/OpenLineage.json
A	schemas/openlineage/README.md
M	schemas/sandbox-pool-manifest-v1.json
M	schemas/sandbox-pool-placement-receipt-v1.json
A	schemas/trace-spec/0.2/trace-v0.2.json
A	schemas/trace-spec/README.md
M	scripts/adapter_canary.py
D	scripts/archive/apply_dependency_fixes.py
D	scripts/archive/convert_tickets_to_v1.py
D	scripts/archive/create_p0_issues.py
D	scripts/archive/gen_tickets_030426.py
D	scripts/archive/verify_decomposition.py
A	scripts/auditor_conformance.py
A	scripts/auditor_scoreboard.py
M	scripts/auto_heal_v2_imports.py
A	scripts/bench_audit_chain.py
A	scripts/bench_toolcall_identity.py
A	scripts/bench_toolcall_interlock.py
A	scripts/bind_webui_renders.py
A	scripts/build_copr_srpm.py
M	scripts/build_packages.sh
M	scripts/bump_version.py
A	scripts/canary_propose_branch.py
M	scripts/canary_real_run.py
A	scripts/capture_webui_renders.py
A	scripts/check_bom.py
A	scripts/check_branch_ruleset_audit.py
M	scripts/check_compatibility.py
A	scripts/check_context_staleness.py
M	scripts/check_coverage_thresholds.py
M	scripts/check_data_freshness.py
M	scripts/check_docs_drift.py
A	scripts/check_docs_requirements_pins.py
A	scripts/check_docs_requirements_staleness.py
A	scripts/check_empty_test_modules.py
M	scripts/check_pr_text_hygiene.py
A	scripts/check_required_contexts.py
M	scripts/check_routes_broad_except.py
A	scripts/check_test_collection.py
A	scripts/check_test_count_drop.py
A	scripts/check_unreachable_controls.py
A	scripts/check_workflow_heredocs.py
A	scripts/ci_gate_stub_guard.py
M	scripts/ci_weekly_digest.py
A	scripts/contributor_recognition.py
A	scripts/copr_build_watch.py
M	scripts/coverage_ratchet.py
M	scripts/format_release_notes.py
M	scripts/gen_agents_md.py
A	scripts/gen_brand_svgs.py
M	scripts/gen_distribution_manifests.py
A	scripts/gen_governance_coverage.py
M	scripts/gen_workflow_topology.py
A	scripts/generate-earn-only-acceptance-rate.py
M	scripts/generate_openapi.py
M	scripts/generate_proto.sh
M	scripts/generate_sdk.py
A	scripts/issue_shelf.py
M	scripts/mutmut_critical.py
M	scripts/observability/build_pr_summary.py
M	scripts/observability/gate.py
M	scripts/observability/render_trends.py
A	scripts/plan_affected_tests.py
A	scripts/pr_label_metadata.py
A	scripts/prepare_pr_publication.py
A	scripts/project_pulse.py
A	scripts/publish_autosync.py
A	scripts/publish_required_check.py
A	scripts/queue_hygiene.py
A	scripts/quorum_check.py
A	scripts/quorum_request_reviews.py
A	scripts/record_demo.sh
A	scripts/refresh_test_shard_durations.py
M	scripts/regen_contract_drift.py
A	scripts/release_cuts/v4.0.0.toml
A	scripts/render_brand_assets.sh
A	scripts/render_docker_mcp_catalog.py
D	scripts/render_sonar_tracker.py
A	scripts/render_tui_snapshot.py
A	scripts/report_environment_waits.py
D	scripts/review_bot_ack.py
D	scripts/review_bot_sweep.py
D	scripts/review_sonar_hotspots.py
A	scripts/roster_terms.py
A	scripts/rotate_release_notes.py
A	scripts/rpm_install_smoke.sh
M	scripts/run_tests.py
D	scripts/scrape_glitchtip_events.py
M	scripts/sign_airgap_wheelhouse.sh
A	scripts/smoke_webui.py
D	scripts/sweep_sonar_findings.py
M	scripts/test_impact.py
A	scripts/toggle_branch_protection_audit_marker.py
M	scripts/trunk_andon_gate_decision.py
A	scripts/trunk_health_slo.py
A	scripts/verify_autosync.py
A	scripts/verify_carry_head.py
A	scripts/verify_merge_queue_ruleset.py
A	scripts/wait_for_pypi_visibility.py
M	sdk/python/README.md
M	sdk/python/src/bernstein_sdk/models.py
M	sdk/python/tests/test_models.py
M	sdk/python/uv.lock
M	sdk/typescript/package-lock.json
M	sdk/typescript/package.json
M	server.json
M	skills/bernstein-run/SKILL.md
M	skills/bernstein-run/references/worked-examples.md
D	sonar-project.properties
M	src/bernstein/__init__.py
A	src/bernstein/adapters/AGENTS.md
M	src/bernstein/adapters/__init__.py
M	src/bernstein/adapters/_contract.py
M	src/bernstein/adapters/acp_channel.py
A	src/bernstein/adapters/admission.py
M	src/bernstein/adapters/advisories.py
M	src/bernstein/adapters/agy.py
M	src/bernstein/adapters/aider.py
M	src/bernstein/adapters/auggie.py
A	src/bernstein/adapters/bandit.py
M	src/bernstein/adapters/base.py
M	src/bernstein/adapters/caching_adapter.py
M	src/bernstein/adapters/canary.py
A	src/bernstein/adapters/capability_profile.py
A	src/bernstein/adapters/checkov.py
M	src/bernstein/adapters/ci/gitlab_ci.py
M	src/bernstein/adapters/claude.py
M	src/bernstein/adapters/claude_agents.py
M	src/bernstein/adapters/claude_mcp_loader.py
M	src/bernstein/adapters/claude_stream_parser.py
M	src/bernstein/adapters/claude_wrapper_script.py
M	src/bernstein/adapters/cline.py
M	src/bernstein/adapters/clm.py
M	src/bernstein/adapters/clm_tls_launcher.py
D	src/bernstein/adapters/cloudflare_agents.py
M	src/bernstein/adapters/codex.py
M	src/bernstein/adapters/codex_cloudflare.py
M	src/bernstein/adapters/conformance.py
M	src/bernstein/adapters/continue_dev.py
M	src/bernstein/adapters/council_runner.py
A	src/bernstein/adapters/crew_ingest.py
A	src/bernstein/adapters/deep_research.py
A	src/bernstein/adapters/deep_research_artifact.py
A	src/bernstein/adapters/digest/__init__.py
A	src/bernstein/adapters/digest/digesters.py
A	src/bernstein/adapters/digest/models.py
A	src/bernstein/adapters/digest/rulesets.py
A	src/bernstein/adapters/directory/__init__.py
A	src/bernstein/adapters/directory/scim.py
A	src/bernstein/adapters/draft.py
M	src/bernstein/adapters/env_isolation.py
A	src/bernstein/adapters/garak.py
M	src/bernstein/adapters/gemini.py
M	src/bernstein/adapters/generic.py
A	src/bernstein/adapters/gitleaks.py
M	src/bernstein/adapters/goose.py
A	src/bernstein/adapters/goose_stream_parser.py
A	src/bernstein/adapters/gpt_researcher.py
A	src/bernstein/adapters/gpt_researcher_runner.py
M	src/bernstein/adapters/gptme.py
A	src/bernstein/adapters/graph_trace_ingest.py
M	src/bernstein/adapters/hermes.py
A	src/bernstein/adapters/holmesgpt.py
M	src/bernstein/adapters/hook_gate_render.py
A	src/bernstein/adapters/http_429_classifier.py
M	src/bernstein/adapters/kilo.py
A	src/bernstein/adapters/kimchi.py
M	src/bernstein/adapters/kimi.py
M	src/bernstein/adapters/last_green.json
M	src/bernstein/adapters/letta_code.py
M	src/bernstein/adapters/manager.py
M	src/bernstein/adapters/mistral.py
M	src/bernstein/adapters/mock.py
A	src/bernstein/adapters/muse.py
A	src/bernstein/adapters/nmap.py
M	src/bernstein/adapters/ollama.py
A	src/bernstein/adapters/onboarding.py
M	src/bernstein/adapters/openai_agents.py
M	src/bernstein/adapters/openai_agents_builtins.py
M	src/bernstein/adapters/openai_agents_runner.py
A	src/bernstein/adapters/openclaw.py
M	src/bernstein/adapters/opencode.py
A	src/bernstein/adapters/osv_scanner.py
M	src/bernstein/adapters/pi.py
M	src/bernstein/adapters/plugin_sdk.py
A	src/bernstein/adapters/python_runtime.py
A	src/bernstein/adapters/python_runtime_runner.py
M	src/bernstein/adapters/qwen.py
M	src/bernstein/adapters/registry.py
M	src/bernstein/adapters/report.py
A	src/bernstein/adapters/scanner.py
A	src/bernstein/adapters/scanner_conformance.py
A	src/bernstein/adapters/scanner_finding.py
A	src/bernstein/adapters/scanner_registry.py
M	src/bernstein/adapters/security_floor.py
A	src/bernstein/adapters/semgrep.py
M	src/bernstein/adapters/skills_injector.py
A	src/bernstein/adapters/skyvern.py
A	src/bernstein/adapters/tongyi_deepresearch.py
A	src/bernstein/adapters/tongyi_deepresearch_runner.py
A	src/bernstein/adapters/trivy.py
M	src/bernstein/adapters/use_cases.py
M	src/bernstein/agents/agency_provider.py
M	src/bernstein/agents/catalog.py
M	src/bernstein/agents/discovery.py
A	src/bernstein/agents/plugin_catalog.py
M	src/bernstein/agents/registry.py
M	src/bernstein/benchmark/comparative.py
M	src/bernstein/benchmark/golden.py
M	src/bernstein/benchmark/programbench.py
M	src/bernstein/benchmark/swe_bench.py
M	src/bernstein/bridges/__init__.py
M	src/bernstein/bridges/base.py
M	src/bernstein/bridges/browser_rendering.py
M	src/bernstein/bridges/cloudflare.py
D	src/bernstein/bridges/cloudflare_sandbox.py
M	src/bernstein/bridges/openclaw.py
M	src/bernstein/bridges/openclaw_gateway.py
A	src/bernstein/bridges/prefect.py
M	src/bernstein/bridges/r2_sync.py
A	src/bernstein/cli/AGENTS.md
M	src/bernstein/cli/__init__.py
D	src/bernstein/cli/api_warmup.py
M	src/bernstein/cli/badge.py
A	src/bernstein/cli/commands/_otel_projection_audit.py
A	src/bernstein/cli/commands/a2a_cmd.py
M	src/bernstein/cli/commands/acp_cmd.py
M	src/bernstein/cli/commands/activity_cmd.py
M	src/bernstein/cli/commands/adapter_cmd.py
M	src/bernstein/cli/commands/adapters_contract_cmd.py
A	src/bernstein/cli/commands/adapters_draft_cmd.py
A	src/bernstein/cli/commands/adapters_verify_cmd.py
A	src/bernstein/cli/commands/admission_cmd.py
A	src/bernstein/cli/commands/adopt_cmd.py
M	src/bernstein/cli/commands/advanced_cmd.py
A	src/bernstein/cli/commands/agent_manifest_cmd.py
M	src/bernstein/cli/commands/agents_cmd.py
M	src/bernstein/cli/commands/agents_md_cmd.py
M	src/bernstein/cli/commands/api_check_cmd.py
M	src/bernstein/cli/commands/approval_cmd.py
M	src/bernstein/cli/commands/approve_cmd.py
A	src/bernstein/cli/commands/artifact_cmd.py
M	src/bernstein/cli/commands/artifacts_cmd.py
M	src/bernstein/cli/commands/audit_cmd.py
M	src/bernstein/cli/commands/auth_cmd.py
M	src/bernstein/cli/commands/autofix_cmd.py
M	src/bernstein/cli/commands/bom_cmd.py
M	src/bernstein/cli/commands/bundle_cmd.py
M	src/bernstein/cli/commands/cache_cmd.py
M	src/bernstein/cli/commands/changelog_cmd.py
M	src/bernstein/cli/commands/chaos_cmd.py
M	src/bernstein/cli/commands/chat_cmd.py
M	src/bernstein/cli/commands/checkpoint_cmd.py
M	src/bernstein/cli/commands/cloud_cmd.py
M	src/bernstein/cli/commands/cluster_cmd.py
M	src/bernstein/cli/commands/compliance_cmd.py
M	src/bernstein/cli/commands/config_diff_cli.py
M	src/bernstein/cli/commands/config_path_cmd.py
M	src/bernstein/cli/commands/conn_cmd.py
D	src/bernstein/cli/commands/consensus_cmd.py
M	src/bernstein/cli/commands/context_cmd.py
M	src/bernstein/cli/commands/cost.py
M	src/bernstein/cli/commands/credential_cmd.py
M	src/bernstein/cli/commands/creds_cmd.py
M	src/bernstein/cli/commands/ctx_cmd.py
M	src/bernstein/cli/commands/daemon_cmd.py
A	src/bernstein/cli/commands/datasource_cmd.py
M	src/bernstein/cli/commands/debug_cmd.py
M	src/bernstein/cli/commands/delegation_cmd.py
M	src/bernstein/cli/commands/dep_impact_cmd.py
M	src/bernstein/cli/commands/desktop_register_cmd.py
M	src/bernstein/cli/commands/diff_cmd.py
M	src/bernstein/cli/commands/doctor/__init__.py
M	src/bernstein/cli/commands/doctor/backends.py
D	src/bernstein/cli/commands/doctor/dt.py
D	src/bernstein/cli/commands/doctor/glitchtip.py
M	src/bernstein/cli/commands/doctor/observe.py
M	src/bernstein/cli/commands/doctor_cmd.py
D	src/bernstein/cli/commands/doctor_sonar_cmd.py
M	src/bernstein/cli/commands/doctor_sovereign_cmd.py
M	src/bernstein/cli/commands/dry_run_cmd.py
A	src/bernstein/cli/commands/endpoints_cmd.py
M	src/bernstein/cli/commands/escalation_cmd.py
M	src/bernstein/cli/commands/eval_benchmark_cmd.py
M	src/bernstein/cli/commands/events_cmd.py
M	src/bernstein/cli/commands/evidence_cmd.py
M	src/bernstein/cli/commands/evolve_cmd.py
M	src/bernstein/cli/commands/explain_help_cmd.py
M	src/bernstein/cli/commands/fingerprint_cmd.py
M	src/bernstein/cli/commands/fleet_cmd.py
M	src/bernstein/cli/commands/gate_cmd.py
M	src/bernstein/cli/commands/gateway_cmd.py
A	src/bernstein/cli/commands/gc_cmd.py
A	src/bernstein/cli/commands/govern_audit_cmd.py
A	src/bernstein/cli/commands/govern_cmd.py
A	src/bernstein/cli/commands/govern_lane_cmd.py
M	src/bernstein/cli/commands/governance_cmd.py
M	src/bernstein/cli/commands/graph_cmd.py
M	src/bernstein/cli/commands/hook_gate_cmd.py
A	src/bernstein/cli/commands/identity_attest_cmd.py
M	src/bernstein/cli/commands/identity_cmd.py
A	src/bernstein/cli/commands/identity_review_cmd.py
A	src/bernstein/cli/commands/impact_cmd.py
M	src/bernstein/cli/commands/init_wizard_cmd.py
A	src/bernstein/cli/commands/insights_cmd.py
M	src/bernstein/cli/commands/integrations_cmd.py
M	src/bernstein/cli/commands/intent_cmd.py
M	src/bernstein/cli/commands/interop_cmd.py
M	src/bernstein/cli/commands/issue_to_pr_cmd.py
M	src/bernstein/cli/commands/ledger_cmd.py
M	src/bernstein/cli/commands/limits_cmd.py
M	src/bernstein/cli/commands/lineage_cmd.py
M	src/bernstein/cli/commands/lineage_export_cmd.py
M	src/bernstein/cli/commands/lineage_replay_cmd.py
M	src/bernstein/cli/commands/lineage_verify_cmd.py
M	src/bernstein/cli/commands/logs_group_cmd.py
M	src/bernstein/cli/commands/maintenance_cmd.py
M	src/bernstein/cli/commands/mandate_cmd.py
M	src/bernstein/cli/commands/manifest_cmd.py
M	src/bernstein/cli/commands/mcp_catalog_cmd.py
M	src/bernstein/cli/commands/mcp_cmd.py
M	src/bernstein/cli/commands/memory_cmd.py
M	src/bernstein/cli/commands/merge_cmd.py
M	src/bernstein/cli/commands/migrate_cmd.py
A	src/bernstein/cli/commands/model_cmd.py
M	src/bernstein/cli/commands/notify_cmd.py
A	src/bernstein/cli/commands/payment_mandate_cmd.py
M	src/bernstein/cli/commands/pending_cmd.py
M	src/bernstein/cli/commands/pipeline_cmd.py
M	src/bernstein/cli/commands/plan_compile_cmd.py
M	src/bernstein/cli/commands/plan_generate_cmd.py
M	src/bernstein/cli/commands/plan_validate_cmd.py
M	src/bernstein/cli/commands/policy_cmd.py
M	src/bernstein/cli/commands/pool_cmd.py
M	src/bernstein/cli/commands/postmortem_cmd.py
M	src/bernstein/cli/commands/pr_cmd.py
M	src/bernstein/cli/commands/preview_cmd.py
M	src/bernstein/cli/commands/profile_cmd.py
M	src/bernstein/cli/commands/prompts_cmd.py
M	src/bernstein/cli/commands/quickstart_cmd.py
A	src/bernstein/cli/commands/readme_l10n_cmd.py
A	src/bernstein/cli/commands/receipt_cmd.py
M	src/bernstein/cli/commands/recipes_cmd.py
M	src/bernstein/cli/commands/reject_cmd.py
M	src/bernstein/cli/commands/replay_cmd.py
M	src/bernstein/cli/commands/report_cmd.py
M	src/bernstein/cli/commands/resume_cmd.py
A	src/bernstein/cli/commands/review_annotation_cmd.py
M	src/bernstein/cli/commands/review_pipeline_cmd.py
M	src/bernstein/cli/commands/review_receipt_cmd.py
M	src/bernstein/cli/commands/review_responder_cmd.py
M	src/bernstein/cli/commands/role_adapter_policy_cmd.py
M	src/bernstein/cli/commands/routine_cmd.py
M	src/bernstein/cli/commands/run_changelog_cmd.py
A	src/bernstein/cli/commands/run_graph_cmd.py
M	src/bernstein/cli/commands/run_service_cmd.py
A	src/bernstein/cli/commands/runs_cmd.py
M	src/bernstein/cli/commands/sandbox_cmd.py
M	src/bernstein/cli/commands/scaffold_cmd.py
A	src/bernstein/cli/commands/scenario_cmd.py
M	src/bernstein/cli/commands/schedule_cmd.py
A	src/bernstein/cli/commands/seal_cmd.py
M	src/bernstein/cli/commands/secrets_cmd.py
A	src/bernstein/cli/commands/security_review_cmd.py
M	src/bernstein/cli/commands/self_update_cmd.py
M	src/bernstein/cli/commands/session_cmd.py
M	src/bernstein/cli/commands/simulate_cmd.py
M	src/bernstein/cli/commands/skill_cmd.py
M	src/bernstein/cli/commands/skills_catalog_cmd.py
M	src/bernstein/cli/commands/skills_cmd.py
M	src/bernstein/cli/commands/skills_package_cmd.py
M	src/bernstein/cli/commands/sla_cmd.py
M	src/bernstein/cli/commands/spiffe_cmd.py
M	src/bernstein/cli/commands/status_cmd.py
M	src/bernstein/cli/commands/stop_cmd.py
M	src/bernstein/cli/commands/supervisor_cmd.py
M	src/bernstein/cli/commands/task_cmd.py
M	src/bernstein/cli/commands/telemetry_cmd.py
M	src/bernstein/cli/commands/templates_cmd.py
M	src/bernstein/cli/commands/test_cmd.py
M	src/bernstein/cli/commands/ticket_cmd.py
M	src/bernstein/cli/commands/tournament_cmd.py
M	src/bernstein/cli/commands/trackers_cmd.py
M	src/bernstein/cli/commands/trend_scan_cmd.py
M	src/bernstein/cli/commands/triggers_cmd.py
A	src/bernstein/cli/commands/trust_cmd.py
M	src/bernstein/cli/commands/tunnel_cmd.py
M	src/bernstein/cli/commands/undo_cmd.py
M	src/bernstein/cli/commands/var_cmd.py
M	src/bernstein/cli/commands/verify_cmd.py
A	src/bernstein/cli/commands/verify_kinds.py
M	src/bernstein/cli/commands/voice_cmd.py
A	src/bernstein/cli/commands/volunteer_cmd.py
M	src/bernstein/cli/commands/watch_cmd.py
M	src/bernstein/cli/commands/webhook_cmd.py
M	src/bernstein/cli/commands/wiki_cmd.py
M	src/bernstein/cli/commands/worker_cmd.py
M	src/bernstein/cli/commands/workflow_cmd.py
M	src/bernstein/cli/commands/workspace_cmd.py
M	src/bernstein/cli/commands/worktrees_cmd.py
M	src/bernstein/cli/commands/wrap_up_cmd.py
M	src/bernstein/cli/commit_stats.py
M	src/bernstein/cli/dashboard_actions.py
M	src/bernstein/cli/dashboard_app.py
M	src/bernstein/cli/dashboard_header.py
M	src/bernstein/cli/dashboard_polling.py
M	src/bernstein/cli/display/approval_panel.py
M	src/bernstein/cli/display/benchmark_charts.py
M	src/bernstein/cli/display/compare_screen.py
M	src/bernstein/cli/display/gradients.py
M	src/bernstein/cli/display/image_renderer.py
M	src/bernstein/cli/display/splash.py
M	src/bernstein/cli/display/splash_screen.py
M	src/bernstein/cli/display/splash_v2.py
M	src/bernstein/cli/display/summary_card.py
M	src/bernstein/cli/doctor/__init__.py
M	src/bernstein/cli/doctor/adapter_checks.py
A	src/bernstein/cli/doctor/audit_lock_checks.py
M	src/bernstein/cli/doctor/report.py
M	src/bernstein/cli/first_run_guard.py
A	src/bernstein/cli/first_run_readiness.py
M	src/bernstein/cli/helpers.py
M	src/bernstein/cli/live.py
M	src/bernstein/cli/main.py
M	src/bernstein/cli/notebook_traces.py
M	src/bernstein/cli/plan/plan_diff.py
M	src/bernstein/cli/plan/plan_display.py
M	src/bernstein/cli/plan/plan_explain.py
M	src/bernstein/cli/release_notes.py
M	src/bernstein/cli/run_archive.py
M	src/bernstein/cli/run_bootstrap.py
M	src/bernstein/cli/run_cmd.py
M	src/bernstein/cli/run_confirm.py
M	src/bernstein/cli/run_names.py
M	src/bernstein/cli/run_preflight.py
M	src/bernstein/cli/status.py
M	src/bernstein/cli/transcript_search.py
M	src/bernstein/cli/ui.py
M	src/bernstein/cli/usage_provisioning.py
M	src/bernstein/cli/utils/aliases.py
M	src/bernstein/cli/utils/contextual_help.py
M	src/bernstein/cli/utils/cost_estimate.py
M	src/bernstein/cli/utils/error_suggestions.py
M	src/bernstein/cli/utils/errors.py
M	src/bernstein/cli/utils/man_page.py
M	src/bernstein/cli/utils/verbosity.py
M	src/bernstein/compliance/__init__.py
A	src/bernstein/compliance/control_coverage.py
A	src/bernstein/compliance/controls.py
A	src/bernstein/compliance/cosai.py
M	src/bernstein/compliance/eu_ai_act.py
M	src/bernstein/compliance/evidence_pack.py
A	src/bernstein/compliance/finos_aigf.py
A	src/bernstein/compliance/iso42001.py
A	src/bernstein/compliance/oscal.py
A	src/bernstein/compliance/oscal_schema/assessment-results-schema.json
M	src/bernstein/compliance/owasp_asi.py
M	src/bernstein/compliance/owasp_skills.py
M	src/bernstein/core/__init__.py
A	src/bernstein/core/administrative_runs.py
M	src/bernstein/core/admission/engine.py
M	src/bernstein/core/admission/models.py
M	src/bernstein/core/admission/projection.py
M	src/bernstein/core/admission/receipts.py
M	src/bernstein/core/admission/tags.py
M	src/bernstein/core/admission/verify.py
M	src/bernstein/core/agents/__init__.py
M	src/bernstein/core/agents/agent_discovery.py
D	src/bernstein/core/agents/agent_identity.py
M	src/bernstein/core/agents/agent_lifecycle.py
M	src/bernstein/core/agents/agent_log_aggregator.py
M	src/bernstein/core/agents/agent_reaping.py
M	src/bernstein/core/agents/agent_recycling.py
M	src/bernstein/core/agents/agent_session_token_breakdown.py
M	src/bernstein/core/agents/agent_signals.py
M	src/bernstein/core/agents/agent_trust.py
A	src/bernstein/core/agents/attachment_dispatch.py
M	src/bernstein/core/agents/claude_agent_card.py
M	src/bernstein/core/agents/claude_message_normalizer.py
M	src/bernstein/core/agents/computer_use_attestation.py
M	src/bernstein/core/agents/container.py
A	src/bernstein/core/agents/context_attachments.py
M	src/bernstein/core/agents/context_capsule.py
A	src/bernstein/core/agents/context_manifest.py
A	src/bernstein/core/agents/context_policy.py
A	src/bernstein/core/agents/context_receipt.py
A	src/bernstein/core/agents/detector_runtime.py
D	src/bernstein/core/agents/harness_policy.py
M	src/bernstein/core/agents/heartbeat.py
M	src/bernstein/core/agents/heartbeat_escalation.py
M	src/bernstein/core/agents/idle_detection.py
M	src/bernstein/core/agents/in_process_agent.py
A	src/bernstein/core/agents/injected_skills_event.py
M	src/bernstein/core/agents/multimodal.py
M	src/bernstein/core/agents/multimodal_attestation.py
A	src/bernstein/core/agents/project_context.py
A	src/bernstein/core/agents/prompt_segments.py
M	src/bernstein/core/agents/spawn_analyzer.py
M	src/bernstein/core/agents/spawn_errors.py
M	src/bernstein/core/agents/spawn_prompt.py
A	src/bernstein/core/agents/spawn_prompt_budget.py
M	src/bernstein/core/agents/spawn_supervisor.py
M	src/bernstein/core/agents/spawner.py
M	src/bernstein/core/agents/spawner_core.py
A	src/bernstein/core/agents/spawner_env.py
M	src/bernstein/core/agents/spawner_merge.py
M	src/bernstein/core/agents/spawner_warm_pool.py
M	src/bernstein/core/agents/spawner_worktree.py
A	src/bernstein/core/agents/stop_reaper.py
D	src/bernstein/core/agents/tool_masking.py
M	src/bernstein/core/agents/zombie_cleanup.py
M	src/bernstein/core/approval/__init__.py
M	src/bernstein/core/approval/card.py
M	src/bernstein/core/approval/card_gate.py
M	src/bernstein/core/approval/card_inbound.py
M	src/bernstein/core/approval/card_verify.py
A	src/bernstein/core/approval/config.py
M	src/bernstein/core/approval/gate.py
M	src/bernstein/core/approval/models.py
M	src/bernstein/core/approval/queue.py
A	src/bernstein/core/approval/resolution_file.py
M	src/bernstein/core/autofix/daemon.py
M	src/bernstein/core/autofix/review_router.py
M	src/bernstein/core/autofix/telemetry_grounded.py
M	src/bernstein/core/autofix/tier3.py
M	src/bernstein/core/autoheal/__init__.py
D	src/bernstein/core/autoheal/cost_guard.py
D	src/bernstein/core/autoheal/flake_detector.py
D	src/bernstein/core/autoheal/provenance.py
A	src/bernstein/core/canonicalization.py
A	src/bernstein/core/checks/__init__.py
A	src/bernstein/core/checks/adapters.py
A	src/bernstein/core/checks/contract.py
A	src/bernstein/core/checks/registry.py
M	src/bernstein/core/communication/bulletin.py
M	src/bernstein/core/communication/conversation_export.py
M	src/bernstein/core/communication/direct.py
A	src/bernstein/core/communication/rendezvous.py
M	src/bernstein/core/communication/signal_actions.py
M	src/bernstein/core/communication/task_mailbox.py
M	src/bernstein/core/communication/voting.py
M	src/bernstein/core/communication/whiteboard.py
M	src/bernstein/core/compat_redirect_ledger.py
M	src/bernstein/core/compliance/__init__.py
M	src/bernstein/core/compliance/ai_bom.py
A	src/bernstein/core/compliance/ai_rmf.py
A	src/bernstein/core/compliance/coverage.py
A	src/bernstein/core/compliance/decision_record.py
M	src/bernstein/core/compliance/pack.py
M	src/bernstein/core/compliance/regulator_renderers.py
M	src/bernstein/core/config/config_drift_cmd.py
M	src/bernstein/core/config/config_schema.py
M	src/bernstein/core/config/home.py
A	src/bernstein/core/config/host_isolation.py
M	src/bernstein/core/config/manifest.py
A	src/bernstein/core/config/name_suggestions.py
R093	src/bernstein/tui/output_styles.py -> src/bernstein/core/config/output_styles.py
M	src/bernstein/core/config/platform_compat.py
M	src/bernstein/core/config/prompt_versions.py
A	src/bernstein/core/config/run_overlay.py
M	src/bernstein/core/config/seed.py
M	src/bernstein/core/config/seed_config.py
M	src/bernstein/core/config/seed_parser.py
M	src/bernstein/core/config/upgrade_executor.py
M	src/bernstein/core/cost/api_usage.py
M	src/bernstein/core/cost/budget_countdown.py
A	src/bernstein/core/cost/cli_adapter_usage.py
D	src/bernstein/core/cost/cloud_cost_export.py
M	src/bernstein/core/cost/cost.py
M	src/bernstein/core/cost/cost_comparison.py
M	src/bernstein/core/cost/cost_estimation.py
M	src/bernstein/core/cost/cost_history.py
M	src/bernstein/core/cost/cost_per_line.py
M	src/bernstein/core/cost/cost_tracker.py
D	src/bernstein/core/cost/d1_analytics.py
M	src/bernstein/core/cost/free_tier.py
A	src/bernstein/core/cost/model_call_ledger.py
M	src/bernstein/core/cost/model_prices.py
D	src/bernstein/core/cost/pareto_frontier.py
D	src/bernstein/core/cost/peak_hour_router.py
M	src/bernstein/core/cost/predictive_cost_model.py
A	src/bernstein/core/cost/principal_attribution.py
M	src/bernstein/core/cost/rate_cards.py
M	src/bernstein/core/cost/scheduling/dispatch_gate.py
M	src/bernstein/core/cost/scheduling/price_table.py
M	src/bernstein/core/cost/scheduling/receipt.py
A	src/bernstein/core/cost/showback_canonical.py
M	src/bernstein/core/cost/spend_forecast.py
M	src/bernstein/core/cost/spend_ledger.py
A	src/bernstein/core/datasources/__init__.py
A	src/bernstein/core/datasources/connection.py
A	src/bernstein/core/datasources/engine.py
A	src/bernstein/core/datasources/errors.py
A	src/bernstein/core/datasources/query_driver.py
A	src/bernstein/core/datasources/receipt.py
A	src/bernstein/core/datasources/result.py
A	src/bernstein/core/datasources/schema.py
A	src/bernstein/core/datasources/service.py
M	src/bernstein/core/defaults.py
M	src/bernstein/core/devops/trend_scan.py
A	src/bernstein/core/diff_paths.py
M	src/bernstein/core/distribution/doctor_airgap.py
M	src/bernstein/core/distribution/doctor_sovereign.py
A	src/bernstein/core/distribution/update_advisory.py
A	src/bernstein/core/endpoints/certify.py
M	src/bernstein/core/endpoints/conformance.py
A	src/bernstein/core/endpoints/verify.py
M	src/bernstein/core/errors/__init__.py
M	src/bernstein/core/errors/categories.py
M	src/bernstein/core/errors/hints.py
M	src/bernstein/core/events/feed.py
M	src/bernstein/core/events/receipts.py
M	src/bernstein/core/events/state.py
M	src/bernstein/core/events/triggers.py
M	src/bernstein/core/events/webhook_template.py
M	src/bernstein/core/evidence/bundle.py
M	src/bernstein/core/evidence/completion_gate.py
A	src/bernstein/core/evidence/output_diff.py
A	src/bernstein/core/evidence/render_receipt.py
M	src/bernstein/core/evidence/run_artifacts.py
A	src/bernstein/core/finding_verify.py
M	src/bernstein/core/fleet/__init__.py
M	src/bernstein/core/fleet/aggregator.py
M	src/bernstein/core/fleet/bulk.py
M	src/bernstein/core/fleet/context.py
M	src/bernstein/core/fleet/cost_rollup.py
M	src/bernstein/core/fleet/directory_registry.py
A	src/bernstein/core/fleet/selection.py
M	src/bernstein/core/fleet/tui.py
A	src/bernstein/core/git/agent_worktree.py
M	src/bernstein/core/git/git_basic.py
M	src/bernstein/core/git/git_context.py
M	src/bernstein/core/git/git_hygiene.py
M	src/bernstein/core/git/git_pr.py
M	src/bernstein/core/git/github.py
M	src/bernstein/core/git/idempotent_merge.py
M	src/bernstein/core/git/incremental_merge.py
A	src/bernstein/core/git/local_exclude.py
A	src/bernstein/core/git/merge_preview.py
A	src/bernstein/core/git/merge_tree_probe.py
A	src/bernstein/core/git/own_files.py
M	src/bernstein/core/git/pr_size_governor.py
A	src/bernstein/core/git/protected_changes.py
A	src/bernstein/core/git/read_set_admission.py
A	src/bernstein/core/git/read_set_receipt.py
A	src/bernstein/core/git/remote_diff_ingest.py
M	src/bernstein/core/git/salvage.py
M	src/bernstein/core/git/snapshot.py
M	src/bernstein/core/git/worktree.py
M	src/bernstein/core/git/worktree_claude_md.py
M	src/bernstein/core/git/worktree_isolation.py
A	src/bernstein/core/govern/__init__.py
A	src/bernstein/core/govern/agent_presence.py
A	src/bernstein/core/govern/apply.py
A	src/bernstein/core/govern/audit_report.py
A	src/bernstein/core/govern/audit_sweep.py
A	src/bernstein/core/govern/audit_watch.py
A	src/bernstein/core/govern/cluster_inventory.py
A	src/bernstein/core/govern/compliance_checks.py
A	src/bernstein/core/govern/derivation.py
A	src/bernstein/core/govern/duplication_audit.py
A	src/bernstein/core/govern/findings.py
A	src/bernstein/core/govern/freshness_gate.py
A	src/bernstein/core/govern/identity_join.py
A	src/bernstein/core/govern/inventory_models.py
A	src/bernstein/core/govern/inventory_render.py
A	src/bernstein/core/govern/lane_registry.py
A	src/bernstein/core/govern/lanes.py
A	src/bernstein/core/govern/observation.py
A	src/bernstein/core/govern/observation_store.py
A	src/bernstein/core/govern/plan_models.py
A	src/bernstein/core/govern/playbook_models.py
A	src/bernstein/core/govern/policy_layers.py
A	src/bernstein/core/govern/probe.py
A	src/bernstein/core/govern/probe_runtime.py
A	src/bernstein/core/govern/proposal.py
A	src/bernstein/core/govern/reconcile.py
A	src/bernstein/core/govern/reconcile_models.py
A	src/bernstein/core/govern/reconcile_receipts.py
A	src/bernstein/core/govern/remediation.py
A	src/bernstein/core/govern/restore.py
A	src/bernstein/core/govern/selector.py
A	src/bernstein/core/govern/suppress.py
M	src/bernstein/core/grpc_gen/__init__.py
A	src/bernstein/core/grpc_gen/cluster_pb2.py
A	src/bernstein/core/grpc_gen/cluster_pb2.pyi
A	src/bernstein/core/grpc_gen/cluster_pb2_grpc.py
A	src/bernstein/core/grpc_gen/tasks_pb2.py
A	src/bernstein/core/grpc_gen/tasks_pb2.pyi
A	src/bernstein/core/grpc_gen/tasks_pb2_grpc.py
M	src/bernstein/core/handoff/ring_buffer.py
M	src/bernstein/core/identity/__init__.py
A	src/bernstein/core/identity/access_review.py
R078	src/bernstein/core/security/agent_identity.py -> src/bernstein/core/identity/agent_card.py
A	src/bernstein/core/identity/agent_jwt.py
A	src/bernstein/core/identity/agent_registry.py
M	src/bernstein/core/identity/delegation.py
A	src/bernstein/core/identity/delegation_scope.py
A	src/bernstein/core/identity/grant_sweep.py
M	src/bernstein/core/identity/grants.py
A	src/bernstein/core/identity/hardware_attestation.py
A	src/bernstein/core/identity/hardware_roots/manifest.json
A	src/bernstein/core/identity/hardware_roots/yubico-ca-1.pem
A	src/bernstein/core/identity/hardware_roots/yubico-piv-ca-1.pem
M	src/bernstein/core/identity/http_signing.py
A	src/bernstein/core/identity/principal.py
A	src/bernstein/core/identity/principals.py
M	src/bernstein/core/identity/spiffe/binding.py
M	src/bernstein/core/identity/spiffe/spiffe_id.py
M	src/bernstein/core/instrumentation.py
M	src/bernstein/core/integrations/pr_gen.py
M	src/bernstein/core/integrations/tickets/__init__.py
M	src/bernstein/core/integrations/tickets/_http.py
M	src/bernstein/core/integrations/tickets/github_issues.py
M	src/bernstein/core/integrations/tickets/linear.py
M	src/bernstein/core/interop/a2a_card.py
M	src/bernstein/core/interop/a2a_conformance.py
M	src/bernstein/core/interop/a2a_consume.py
A	src/bernstein/core/interop/authority_envelope.py
M	src/bernstein/core/knowledge/agents_md_bridge.py
M	src/bernstein/core/knowledge/agents_md_generator.py
M	src/bernstein/core/knowledge/ast_symbol_graph.py
A	src/bernstein/core/knowledge/code_graph.py
A	src/bernstein/core/knowledge/conventions.py
M	src/bernstein/core/knowledge/file_discovery.py
A	src/bernstein/core/knowledge/graphify_code_graph.py
M	src/bernstein/core/knowledge/knowledge_base.py
M	src/bernstein/core/knowledge/knowledge_graph.py
M	src/bernstein/core/knowledge/rag.py
A	src/bernstein/core/knowledge/readme_l10n.py
M	src/bernstein/core/knowledge/repo_analyzer.py
M	src/bernstein/core/knowledge/researcher.py
M	src/bernstein/core/knowledge/task_graph.py
M	src/bernstein/core/knowledge/wiki_renderer.py
M	src/bernstein/core/lifecycle/__init__.py
M	src/bernstein/core/lifecycle/blast_radius_gate.py
M	src/bernstein/core/lifecycle/hooks.py
A	src/bernstein/core/lineage/AGENTS.md
M	src/bernstein/core/lineage/__init__.py
A	src/bernstein/core/lineage/activity.py
A	src/bernstein/core/lineage/artifact_attempt.py
A	src/bernstein/core/lineage/artifact_events.py
A	src/bernstein/core/lineage/artifact_health.py
A	src/bernstein/core/lineage/artifact_record.py
A	src/bernstein/core/lineage/artifact_uri.py
M	src/bernstein/core/lineage/c2pa.py
A	src/bernstein/core/lineage/coverage.py
A	src/bernstein/core/lineage/dependency.py
M	src/bernstein/core/lineage/entry.py
A	src/bernstein/core/lineage/figure_grounding.py
A	src/bernstein/core/lineage/foreign_attestation.py
M	src/bernstein/core/lineage/gate.py
M	src/bernstein/core/lineage/identity.py
M	src/bernstein/core/lineage/merge.py
A	src/bernstein/core/lineage/merge_provenance.py
A	src/bernstein/core/lineage/plan_render.py
A	src/bernstein/core/lineage/prov_export.py
M	src/bernstein/core/lineage/provenance.py
M	src/bernstein/core/lineage/recorder.py
A	src/bernstein/core/lineage/run_graph.py
A	src/bernstein/core/lineage/sensitivity.py
A	src/bernstein/core/lineage/signed_write.py
M	src/bernstein/core/lineage/spine.py
M	src/bernstein/core/lineage/store.py
M	src/bernstein/core/lineage/tips.py
M	src/bernstein/core/lineage/v2_store.py
A	src/bernstein/core/log_safe.py
M	src/bernstein/core/memory/__init__.py
M	src/bernstein/core/memory/chain.py
M	src/bernstein/core/memory/compaction/__init__.py
M	src/bernstein/core/memory/compaction/auto.py
M	src/bernstein/core/memory/compaction/micro.py
M	src/bernstein/core/memory/compaction/policy.py
M	src/bernstein/core/memory/compaction/session_memory.py
M	src/bernstein/core/memory/compaction/tiers.py
M	src/bernstein/core/memory/compaction/time_based.py
A	src/bernstein/core/memory/compaction/verification.py
M	src/bernstein/core/memory/cross_task_kb.py
M	src/bernstein/core/memory/session_memory.py
M	src/bernstein/core/memory/sqlite_store.py
M	src/bernstein/core/notifications/registry.py
M	src/bernstein/core/notifications/sinks/webhook.py
M	src/bernstein/core/observability/__init__.py
M	src/bernstein/core/observability/circuit_breaker.py
M	src/bernstein/core/observability/custom_metrics.py
M	src/bernstein/core/observability/error_capture.py
M	src/bernstein/core/observability/eval_store.py
D	src/bernstein/core/observability/glitchtip_insights.py
M	src/bernstein/core/observability/grafana_dashboard.py
A	src/bernstein/core/observability/guard_registry.py
A	src/bernstein/core/observability/hosted_inference_ingest.py
M	src/bernstein/core/observability/incident.py
M	src/bernstein/core/observability/incident_timeline.py
A	src/bernstein/core/observability/ingest_contract.py
A	src/bernstein/core/observability/ingest_profiles/__init__.py
M	src/bernstein/core/observability/llm_watcher.py
M	src/bernstein/core/observability/log_redact.py
M	src/bernstein/core/observability/log_search.py
M	src/bernstein/core/observability/metric_collector.py
A	src/bernstein/core/observability/ocsf_projection.py
A	src/bernstein/core/observability/otel_bridge.py
M	src/bernstein/core/observability/otel_projection.py
A	src/bernstein/core/observability/otlp_ingest.py
A	src/bernstein/core/observability/otlp_ingest_receipt.py
M	src/bernstein/core/observability/postmortem.py
M	src/bernstein/core/observability/predictive_alerts.py
M	src/bernstein/core/observability/profiler.py
M	src/bernstein/core/observability/prometheus.py
M	src/bernstein/core/observability/provider_latency.py
M	src/bernstein/core/observability/rate_limit_tracker.py
A	src/bernstein/core/observability/repository_flow.py
A	src/bernstein/core/observability/repository_flow_series.py
M	src/bernstein/core/observability/run_export.py
A	src/bernstein/core/observability/schema_registry.py
M	src/bernstein/core/observability/sidechannel.py
M	src/bernstein/core/observability/slo.py
D	src/bernstein/core/observability/sonar.py
A	src/bernstein/core/observability/stagnation.py
M	src/bernstein/core/observability/telemetry.py
M	src/bernstein/core/observability/trace_store.py
M	src/bernstein/core/observability/traces.py
A	src/bernstein/core/observability/trust_record.py
M	src/bernstein/core/observability/watchdog.py
A	src/bernstein/core/orchestration/AGENTS.md
M	src/bernstein/core/orchestration/activity.py
M	src/bernstein/core/orchestration/activity_modalities.py
D	src/bernstein/core/orchestration/activity_summary_poller.py
M	src/bernstein/core/orchestration/adaptive_parallelism.py
M	src/bernstein/core/orchestration/approval_gate.py
M	src/bernstein/core/orchestration/bootstrap.py
A	src/bernstein/core/orchestration/browser_check.py
A	src/bernstein/core/orchestration/browser_driver.py
A	src/bernstein/core/orchestration/browser_worker.py
M	src/bernstein/core/orchestration/commit_completion.py
M	src/bernstein/core/orchestration/consensus_relay.py
A	src/bernstein/core/orchestration/controller_state.py
M	src/bernstein/core/orchestration/convergence_guard.py
A	src/bernstein/core/orchestration/decomposition_emitter.py
A	src/bernstein/core/orchestration/decomposition_proposal.py
M	src/bernstein/core/orchestration/deterministic.py
M	src/bernstein/core/orchestration/drain.py
M	src/bernstein/core/orchestration/drain_merge.py
M	src/bernstein/core/orchestration/escalation.py
M	src/bernstein/core/orchestration/failure_taxonomy.py
A	src/bernstein/core/orchestration/gpt_researcher.py
M	src/bernstein/core/orchestration/holds.py
A	src/bernstein/core/orchestration/issue_claim.py
M	src/bernstein/core/orchestration/manager.py
M	src/bernstein/core/orchestration/manager_parsing.py
M	src/bernstein/core/orchestration/manager_prompts.py
M	src/bernstein/core/orchestration/mission_digest.py
M	src/bernstein/core/orchestration/missions.py
M	src/bernstein/core/orchestration/multi_cell.py
M	src/bernstein/core/orchestration/nudge_manager.py
M	src/bernstein/core/orchestration/orchestrator.py
D	src/bernstein/core/orchestration/orchestrator_backlog.py
M	src/bernstein/core/orchestration/orchestrator_cleanup.py
M	src/bernstein/core/orchestration/orchestrator_config.py
M	src/bernstein/core/orchestration/orchestrator_evolve.py
M	src/bernstein/core/orchestration/orchestrator_run.py
M	src/bernstein/core/orchestration/orchestrator_summary.py
M	src/bernstein/core/orchestration/phase_gate_lineage.py
M	src/bernstein/core/orchestration/phase_schemas.py
M	src/bernstein/core/orchestration/preflight.py
M	src/bernstein/core/orchestration/proactive_compaction.py
M	src/bernstein/core/orchestration/process_utils.py
A	src/bernstein/core/orchestration/quiescence.py
A	src/bernstein/core/orchestration/rendering_fetcher.py
M	src/bernstein/core/orchestration/run_actor.py
M	src/bernstein/core/orchestration/run_actor_registry.py
M	src/bernstein/core/orchestration/run_changelog.py
A	src/bernstein/core/orchestration/run_closure_owner.py
M	src/bernstein/core/orchestration/run_report.py
A	src/bernstein/core/orchestration/run_stall.py
M	src/bernstein/core/orchestration/schedule_fire_record.py
M	src/bernstein/core/orchestration/schedule_kinds.py
M	src/bernstein/core/orchestration/schedule_projection.py
M	src/bernstein/core/orchestration/schedule_supervisor.py
M	src/bernstein/core/orchestration/sla_monitor.py
M	src/bernstein/core/orchestration/sla_receipt.py
A	src/bernstein/core/orchestration/source_fetcher.py
M	src/bernstein/core/orchestration/stalled_manager.py
M	src/bernstein/core/orchestration/steering.py
M	src/bernstein/core/orchestration/supervisor_aggregator.py
M	src/bernstein/core/orchestration/supervisor_receipt.py
M	src/bernstein/core/orchestration/task_dag.py
A	src/bernstein/core/orchestration/test_followup.py
M	src/bernstein/core/orchestration/tick_pipeline.py
M	src/bernstein/core/orchestration/tracker_pipeline.py
M	src/bernstein/core/orchestration/trigger_manager.py
M	src/bernstein/core/orchestration/watchdog.py
M	src/bernstein/core/orchestration/worker.py
A	src/bernstein/core/orchestration/worker_loop_detector.py
D	src/bernstein/core/orchestration/workload_prediction.py
A	src/bernstein/core/parallel_admission.py
A	src/bernstein/core/path_scope.py
R100	tests/security/__init__.py -> src/bernstein/core/payments/__init__.py
A	src/bernstein/core/payments/_canonical.py
A	src/bernstein/core/payments/_identity.py
A	src/bernstein/core/payments/adapters/__init__.py
A	src/bernstein/core/payments/adapters/base.py
A	src/bernstein/core/payments/adapters/jws_passthrough.py
A	src/bernstein/core/payments/adapters/native.py
A	src/bernstein/core/payments/enforce.py
A	src/bernstein/core/payments/mandate.py
A	src/bernstein/core/payments/receipt.py
M	src/bernstein/core/persistence/action_cache.py
M	src/bernstein/core/persistence/agent_checkpoint.py
A	src/bernstein/core/persistence/anchored_read.py
A	src/bernstein/core/persistence/anchored_write.py
M	src/bernstein/core/persistence/atomic_write.py
A	src/bernstein/core/persistence/batch_ledger.py
A	src/bernstein/core/persistence/batch_receipt.py
A	src/bernstein/core/persistence/cas_gc.py
M	src/bernstein/core/persistence/cas_store.py
A	src/bernstein/core/persistence/chain_checkpoint.py
M	src/bernstein/core/persistence/checkpoint.py
A	src/bernstein/core/persistence/checkpoint_anchor.py
A	src/bernstein/core/persistence/checkpoint_witness.py
M	src/bernstein/core/persistence/disk_retention.py
M	src/bernstein/core/persistence/file_health.py
M	src/bernstein/core/persistence/file_locks.py
M	src/bernstein/core/persistence/fingerprint.py
A	src/bernstein/core/persistence/insights.py
M	src/bernstein/core/persistence/journal_export.py
M	src/bernstein/core/persistence/ledger_git.py
M	src/bernstein/core/persistence/lineage.py
M	src/bernstein/core/persistence/lineage_signer.py
M	src/bernstein/core/persistence/merkle.py
A	src/bernstein/core/persistence/openlineage_export.py
M	src/bernstein/core/persistence/resume_prompt.py
A	src/bernstein/core/persistence/run_scorecard.py
A	src/bernstein/core/persistence/runs_report.py
M	src/bernstein/core/persistence/runtime_state.py
M	src/bernstein/core/persistence/session.py
M	src/bernstein/core/persistence/store.py
M	src/bernstein/core/persistence/store_postgres.py
M	src/bernstein/core/persistence/sync.py
M	src/bernstein/core/persistence/task_resume.py
A	src/bernstein/core/persistence/tickets.py
A	src/bernstein/core/persistence/tiles.py
M	src/bernstein/core/persistence/wal.py
M	src/bernstein/core/persistence/work_ledger.py
M	src/bernstein/core/persistence/workspace.py
M	src/bernstein/core/planning/duration_predictor.py
A	src/bernstein/core/planning/engagement_library.py
M	src/bernstein/core/planning/lifecycle.py
M	src/bernstein/core/planning/plan_builder.py
M	src/bernstein/core/planning/plan_loader.py
A	src/bernstein/core/planning/plan_rendering.py
M	src/bernstein/core/planning/plan_schema.py
M	src/bernstein/core/planning/planner.py
M	src/bernstein/core/planning/recovery_receipt.py
M	src/bernstein/core/planning/roadmap_runtime.py
M	src/bernstein/core/planning/routine_bridge.py
M	src/bernstein/core/planning/routine_provisioner.py
M	src/bernstein/core/planning/run_summary.py
M	src/bernstein/core/planning/scenario_library.py
M	src/bernstein/core/planning/schedule_store.py
A	src/bernstein/core/planning/signal_contract.py
M	src/bernstein/core/planning/sla_store.py
M	src/bernstein/core/planning/workflow.py
M	src/bernstein/core/planning/workflow_dsl.py
M	src/bernstein/core/planning/workflow_importer.py
D	src/bernstein/core/plugins_core/dep_resolver.py
D	src/bernstein/core/plugins_core/plugin_hotreload.py
M	src/bernstein/core/plugins_core/plugin_installer.py
M	src/bernstein/core/plugins_core/plugin_manifest.py
A	src/bernstein/core/plugins_core/plugin_pin_manifest.py
M	src/bernstein/core/plugins_core/sdk_generator.py
M	src/bernstein/core/plugins_core/skill_md.py
D	src/bernstein/core/plugins_core/team_hub_loader.py
M	src/bernstein/core/preview/manager.py
M	src/bernstein/core/preview/token_issuer.py
M	src/bernstein/core/preview/tunnel_bridge.py
M	src/bernstein/core/protocols/a2a/a2a.py
A	src/bernstein/core/protocols/a2a/agntcy_ads.py
A	src/bernstein/core/protocols/a2a/jsonrpc.py
A	src/bernstein/core/protocols/a2a/publish.py
A	src/bernstein/core/protocols/a2a/receipt.py
A	src/bernstein/core/protocols/a2a/server_auth.py
A	src/bernstein/core/protocols/a2a/server_receipts.py
M	src/bernstein/core/protocols/acp.py
M	src/bernstein/core/protocols/acp/__init__.py
M	src/bernstein/core/protocols/acp/client.py
M	src/bernstein/core/protocols/acp/handlers.py
M	src/bernstein/core/protocols/acp/metrics.py
A	src/bernstein/core/protocols/acp/projection.py
A	src/bernstein/core/protocols/acp/runner.py
M	src/bernstein/core/protocols/acp/schema.py
M	src/bernstein/core/protocols/acp/server.py
M	src/bernstein/core/protocols/acp/session.py
M	src/bernstein/core/protocols/acp/transport.py
M	src/bernstein/core/protocols/backstage_plugin.py
A	src/bernstein/core/protocols/catalog_fetch.py
M	src/bernstein/core/protocols/cluster/cluster.py
M	src/bernstein/core/protocols/cluster/cluster_audit.py
M	src/bernstein/core/protocols/cluster/cluster_auth.py
A	src/bernstein/core/protocols/cluster/mesh_coordinator.py
A	src/bernstein/core/protocols/cluster/shard_ring.py
A	src/bernstein/core/protocols/cluster/sqlite_node_store.py
M	src/bernstein/core/protocols/grpc/grpc_client.py
M	src/bernstein/core/protocols/grpc/grpc_server.py
A	src/bernstein/core/protocols/mcp/agent_plugins_mcp_register.py
M	src/bernstein/core/protocols/mcp/claim_receipt.py
M	src/bernstein/core/protocols/mcp/mcp_client.py
M	src/bernstein/core/protocols/mcp/mcp_composition.py
M	src/bernstein/core/protocols/mcp/mcp_gateway.py
M	src/bernstein/core/protocols/mcp/mcp_manager.py
M	src/bernstein/core/protocols/mcp/mcp_protocol_test.py
M	src/bernstein/core/protocols/mcp/mcp_sandbox.py
M	src/bernstein/core/protocols/mcp/mcp_signing_policy.py
M	src/bernstein/core/protocols/mcp/mcp_skill_bridge.py
M	src/bernstein/core/protocols/mcp/mcp_tool_normalization.py
M	src/bernstein/core/protocols/mcp/mcp_usage_analytics.py
M	src/bernstein/core/protocols/mcp/mcp_verifier.py
M	src/bernstein/core/protocols/mcp/stateless_core.py
M	src/bernstein/core/protocols/mcp/tasks_extension.py
M	src/bernstein/core/protocols/mcp/tool_tiers.py
M	src/bernstein/core/protocols/mcp_bot_allowlist.py
M	src/bernstein/core/protocols/mcp_catalog/__init__.py
M	src/bernstein/core/protocols/mcp_catalog/fetcher.py
M	src/bernstein/core/protocols/mcp_catalog/user_config.py
M	src/bernstein/core/protocols/payments/mandates.py
A	src/bernstein/core/protocols/payments/x402.py
M	src/bernstein/core/protocols/pm_sync.py
M	src/bernstein/core/protocols/schema_registry.py
M	src/bernstein/core/protocols/ssh_backend.py
A	src/bernstein/core/protocols/volunteer/__init__.py
A	src/bernstein/core/protocols/volunteer/aggregate.py
A	src/bernstein/core/protocols/volunteer/claim.py
A	src/bernstein/core/protocols/volunteer/conformance.py
A	src/bernstein/core/protocols/volunteer/documents.py
A	src/bernstein/core/protocols/volunteer/github.py
A	src/bernstein/core/protocols/volunteer/project_card.py
A	src/bernstein/core/protocols/volunteer/receipt.py
A	src/bernstein/core/protocols/volunteer/submission.py
A	src/bernstein/core/protocols/volunteer/verdict.py
A	src/bernstein/core/protocols/volunteer/worker_card.py
A	src/bernstein/core/quality/AGENTS.md
A	src/bernstein/core/quality/absence_coverage.py
M	src/bernstein/core/quality/adjudication.py
M	src/bernstein/core/quality/arch_conformance.py
M	src/bernstein/core/quality/auto_formatter.py
A	src/bernstein/core/quality/behavior_probe.py
M	src/bernstein/core/quality/benchmark_gate.py
M	src/bernstein/core/quality/blast_radius.py
M	src/bernstein/core/quality/ci_fix.py
A	src/bernstein/core/quality/collusion.py
A	src/bernstein/core/quality/collusion_gate.py
A	src/bernstein/core/quality/completion_check_policy.py
M	src/bernstein/core/quality/complexity_advisor.py
A	src/bernstein/core/quality/correction_miner.py
M	src/bernstein/core/quality/coverage_gate.py
M	src/bernstein/core/quality/cross_model_verifier.py
M	src/bernstein/core/quality/dead_code_detector.py
M	src/bernstein/core/quality/dep_validator.py
M	src/bernstein/core/quality/dependency_scan.py
M	src/bernstein/core/quality/empirical_confidence.py
M	src/bernstein/core/quality/fast_path.py
A	src/bernstein/core/quality/finding_disposition.py
A	src/bernstein/core/quality/finding_resolver.py
M	src/bernstein/core/quality/flaky_detector.py
M	src/bernstein/core/quality/formal_verification.py
M	src/bernstein/core/quality/gate_commands.py
A	src/bernstein/core/quality/gate_env.py
M	src/bernstein/core/quality/gate_pipeline.py
M	src/bernstein/core/quality/gate_plugins.py
M	src/bernstein/core/quality/gate_runner.py
M	src/bernstein/core/quality/graduation.py
M	src/bernstein/core/quality/integration_test_gen.py
M	src/bernstein/core/quality/janitor.py
A	src/bernstein/core/quality/merge_receipt.py
M	src/bernstein/core/quality/pr_review_aggregator.py
M	src/bernstein/core/quality/quality_gates.py
M	src/bernstein/core/quality/quality_score.py
M	src/bernstein/core/quality/readme_reminder.py
M	src/bernstein/core/quality/retrospective.py
M	src/bernstein/core/quality/review_consensus.py
M	src/bernstein/core/quality/review_pipeline/__init__.py
M	src/bernstein/core/quality/review_pipeline/abstract_diff.py
M	src/bernstein/core/quality/review_pipeline/ast_chunker.py
A	src/bernstein/core/quality/review_pipeline/contour.py
A	src/bernstein/core/quality/review_pipeline/ruleset.py
M	src/bernstein/core/quality/review_pipeline/runner.py
M	src/bernstein/core/quality/review_pipeline/schema.py
A	src/bernstein/core/quality/review_pipeline/scope.py
M	src/bernstein/core/quality/review_pipeline/verdict.py
M	src/bernstein/core/quality/review_rubric.py
A	src/bernstein/core/quality/run_config_gate.py
A	src/bernstein/core/quality/test_expansion.py
M	src/bernstein/core/quality/test_impact.py
A	src/bernstein/core/quality/verifier_ladder.py
A	src/bernstein/core/receipts/__init__.py
A	src/bernstein/core/receipts/kinds.py
A	src/bernstein/core/receipts/protocol.py
A	src/bernstein/core/registry_guard.py
M	src/bernstein/core/replay/__init__.py
A	src/bernstein/core/replay/conduct_artifact.py
A	src/bernstein/core/replay/conduct_fold.py
A	src/bernstein/core/replay/debug.py
A	src/bernstein/core/replay/diagnose.py
A	src/bernstein/core/replay/diagnose_signals.py
A	src/bernstein/core/replay/diagnosis_receipt.py
M	src/bernstein/core/replay/diff.py
M	src/bernstein/core/replay/fork.py
M	src/bernstein/core/replay/gateway.py
M	src/bernstein/core/replay/journal.py
A	src/bernstein/core/replay/key_scheme.py
A	src/bernstein/core/replay/plan_graph.py
M	src/bernstein/core/replay/progress.py
M	src/bernstein/core/replay/provider_state.py
A	src/bernstein/core/replay/read_paths.py
A	src/bernstein/core/replay/rederive.py
M	src/bernstein/core/replay/review_board.py
A	src/bernstein/core/replay/run_receipt.py
A	src/bernstein/core/replay/scorecard.py
A	src/bernstein/core/replay/scorecard_artifact.py
A	src/bernstein/core/replay/scorecard_schema.json
M	src/bernstein/core/replay/thread_projection.py
A	src/bernstein/core/replay/trajectory.py
A	src/bernstein/core/review/annotation_anchor.py
M	src/bernstein/core/review/receipt.py
M	src/bernstein/core/review_responder/dedup.py
M	src/bernstein/core/review_responder/gh_client.py
M	src/bernstein/core/review_responder/models.py
M	src/bernstein/core/review_responder/normaliser.py
M	src/bernstein/core/review_responder/polling.py
A	src/bernstein/core/routes/_sse.py
A	src/bernstein/core/routes/_trigger_gate.py
A	src/bernstein/core/routes/_unconfigured.py
A	src/bernstein/core/routes/a2a_jsonrpc.py
M	src/bernstein/core/routes/acp.py
M	src/bernstein/core/routes/agent_comparison.py
M	src/bernstein/core/routes/agents.py
M	src/bernstein/core/routes/approvals.py
A	src/bernstein/core/routes/artifacts.py
M	src/bernstein/core/routes/auth.py
M	src/bernstein/core/routes/batch_ops.py
A	src/bernstein/core/routes/claim_admission.py
M	src/bernstein/core/routes/costs.py
M	src/bernstein/core/routes/dashboard.py
M	src/bernstein/core/routes/discord.py
M	src/bernstein/core/routes/export.py
M	src/bernstein/core/routes/fleet.py
A	src/bernstein/core/routes/governance.py
M	src/bernstein/core/routes/graduation.py
M	src/bernstein/core/routes/graphql_api.py
M	src/bernstein/core/routes/hooks.py
M	src/bernstein/core/routes/identities.py
M	src/bernstein/core/routes/missions.py
M	src/bernstein/core/routes/observability.py
M	src/bernstein/core/routes/orchestrator_holds.py
M	src/bernstein/core/routes/plans.py
M	src/bernstein/core/routes/predictive.py
M	src/bernstein/core/routes/quality.py
M	src/bernstein/core/routes/review_board.py
A	src/bernstein/core/routes/route_table.py
A	src/bernstein/core/routes/scim.py
M	src/bernstein/core/routes/session_peek.py
M	src/bernstein/core/routes/sla.py
M	src/bernstein/core/routes/slack.py
M	src/bernstein/core/routes/status_dashboard.py
M	src/bernstein/core/routes/status_events.py
M	src/bernstein/core/routes/status_lifecycle.py
M	src/bernstein/core/routes/task_a2a.py
M	src/bernstein/core/routes/task_artifacts.py
M	src/bernstein/core/routes/task_claim_receipt.py
M	src/bernstein/core/routes/task_cluster.py
M	src/bernstein/core/routes/task_crud.py
M	src/bernstein/core/routes/task_detail.py
M	src/bernstein/core/routes/task_mailbox.py
M	src/bernstein/core/routes/task_steer.py
M	src/bernstein/core/routes/task_trace.py
M	src/bernstein/core/routes/team.py
M	src/bernstein/core/routes/team_dashboard.py
M	src/bernstein/core/routes/telemetry_webhooks.py
M	src/bernstein/core/routes/tracker_webhooks.py
M	src/bernstein/core/routes/webhooks.py
M	src/bernstein/core/routes/websocket.py
M	src/bernstein/core/routes/well_known.py
M	src/bernstein/core/routes/workspace.py
M	src/bernstein/core/routing/bandit_router.py
M	src/bernstein/core/routing/cascade.py
D	src/bernstein/core/routing/cloudflare_ai.py
A	src/bernstein/core/routing/escalation_ladder.py
M	src/bernstein/core/routing/hijacker.py
M	src/bernstein/core/routing/llm.py
M	src/bernstein/core/routing/model_fallback.py
A	src/bernstein/core/routing/model_registry.py
A	src/bernstein/core/routing/outbound_coverage.py
M	src/bernstein/core/routing/route_decision.py
M	src/bernstein/core/routing/router.py
M	src/bernstein/core/routing/router_core.py
M	src/bernstein/core/routing/router_policies.py
A	src/bernstein/core/routing/task_tier.py
A	src/bernstein/core/run_auth_token.py
M	src/bernstein/core/run_service/service.py
M	src/bernstein/core/run_service/ssh_runner.py
M	src/bernstein/core/run_service/supervisor.py
M	src/bernstein/core/sandbox/__init__.py
A	src/bernstein/core/sandbox/attestation.py
M	src/bernstein/core/sandbox/backend.py
A	src/bernstein/core/sandbox/backends/_libkrun.py
A	src/bernstein/core/sandbox/backends/_libkrun_launcher/krunlaunch.c
A	src/bernstein/core/sandbox/backends/_libkrun_launcher/krunlaunch.entitlements.plist
M	src/bernstein/core/sandbox/backends/_remote_helpers.py
A	src/bernstein/core/sandbox/backends/_vmmonitor.py
M	src/bernstein/core/sandbox/backends/docker.py
A	src/bernstein/core/sandbox/backends/microvm.py
A	src/bernstein/core/sandbox/explicit_attach.py
A	src/bernstein/core/sandbox/fork_race.py
A	src/bernstein/core/sandbox/isolated_process.py
A	src/bernstein/core/sandbox/leak_sweep.py
M	src/bernstein/core/sandbox/playwright_runner.py
M	src/bernstein/core/sandbox/pool_placement.py
M	src/bernstein/core/sandbox/registry.py
A	src/bernstein/core/sandbox/resource_lease.py
A	src/bernstein/core/sandbox/selection_receipt.py
M	src/bernstein/core/sandbox/selector.py
M	src/bernstein/core/sandbox/snapshot.py
M	src/bernstein/core/sandbox/ssh_backend.py
A	src/bernstein/core/security/AGENTS.md
M	src/bernstein/core/security/agent_card_keystore.py
M	src/bernstein/core/security/agent_card_signer.py
A	src/bernstein/core/security/agent_manifest_export.py
M	src/bernstein/core/security/always_allow.py
M	src/bernstein/core/security/approval.py
A	src/bernstein/core/security/approval_decision.py
M	src/bernstein/core/security/article12_bundle.py
M	src/bernstein/core/security/audit.py
M	src/bernstein/core/security/audit_chain.py
M	src/bernstein/core/security/audit_dsse.py
M	src/bernstein/core/security/audit_export.py
M	src/bernstein/core/security/audit_head_signature.py
M	src/bernstein/core/security/audit_integrity.py
M	src/bernstein/core/security/audit_multitenant.py
M	src/bernstein/core/security/audit_pack.py
M	src/bernstein/core/security/audit_receipt.py
A	src/bernstein/core/security/audit_receipt_conformance.py
M	src/bernstein/core/security/auth.py
M	src/bernstein/core/security/auth_middleware.py
M	src/bernstein/core/security/auth_rate_limiter.py
A	src/bernstein/core/security/authzen.py
M	src/bernstein/core/security/auto_approve.py
A	src/bernstein/core/security/capability_delta.py
A	src/bernstein/core/security/capability_tokens.py
A	src/bernstein/core/security/change_receipt.py
M	src/bernstein/core/security/claude_permission_profiles.py
M	src/bernstein/core/security/command_policy.py
M	src/bernstein/core/security/compliance.py
M	src/bernstein/core/security/compliance_library.py
M	src/bernstein/core/security/compliance_policies.py
A	src/bernstein/core/security/cose.py
A	src/bernstein/core/security/declaration_quarantine.py
M	src/bernstein/core/security/deployment_profile.py
A	src/bernstein/core/security/directory_bridge.py
A	src/bernstein/core/security/directory_registry.py
M	src/bernstein/core/security/dlp_scanner.py
M	src/bernstein/core/security/dlp_scanner_v2.py
M	src/bernstein/core/security/dual_approval.py
A	src/bernstein/core/security/engagement/__init__.py
A	src/bernstein/core/security/engagement/mandate.py
A	src/bernstein/core/security/engagement_mandate.py
A	src/bernstein/core/security/environment_digest.py
A	src/bernstein/core/security/evidence_envelope.py
A	src/bernstein/core/security/executor_admission.py
M	src/bernstein/core/security/external_policy_hook.py
A	src/bernstein/core/security/external_secret_store.py
M	src/bernstein/core/security/governance.py
A	src/bernstein/core/security/governance_coverage.py
A	src/bernstein/core/security/governance_receipt_verdict.py
D	src/bernstein/core/security/graduated_access.py
A	src/bernstein/core/security/grant_precondition.py
M	src/bernstein/core/security/guardrail_pipeline.py
M	src/bernstein/core/security/guardrails.py
M	src/bernstein/core/security/hook_gate.py
A	src/bernstein/core/security/identity_spawn_anchor.py
A	src/bernstein/core/security/install_key.py
M	src/bernstein/core/security/intent_capsule.py
M	src/bernstein/core/security/ip_allowlist.py
M	src/bernstein/core/security/jwt_tokens.py
A	src/bernstein/core/security/key_custody.py
A	src/bernstein/core/security/key_derivation.py
M	src/bernstein/core/security/license_scanner.py
M	src/bernstein/core/security/lineage_kms.py
A	src/bernstein/core/security/loaded_extension_set.py
A	src/bernstein/core/security/luhn.py
A	src/bernstein/core/security/native_toolcall_evidence.py
M	src/bernstein/core/security/network_policy.py
M	src/bernstein/core/security/oauth_pkce.py
M	src/bernstein/core/security/owasp_asi_detectors.py
M	src/bernstein/core/security/path_containment.py
M	src/bernstein/core/security/permission_delegation.py
M	src/bernstein/core/security/permission_policy.py
M	src/bernstein/core/security/permission_rules.py
M	src/bernstein/core/security/permissions.py
M	src/bernstein/core/security/pii_output_gate.py
M	src/bernstein/core/security/plan_approval.py
M	src/bernstein/core/security/policy.py
M	src/bernstein/core/security/policy_engine.py
M	src/bernstein/core/security/policy_limits.py
M	src/bernstein/core/security/policy_templates.py
A	src/bernstein/core/security/protected_paths.py
M	src/bernstein/core/security/quarantine.py
M	src/bernstein/core/security/rbac.py
A	src/bernstein/core/security/receipt_key_chain.py
M	src/bernstein/core/security/redactor.py
M	src/bernstein/core/security/resource_limits.py
A	src/bernstein/core/security/result_receipt_bundle.py
M	src/bernstein/core/security/rfc3161_verifier.py
M	src/bernstein/core/security/role_adapter_policy.py
M	src/bernstein/core/security/rule_enforcer.py
A	src/bernstein/core/security/run_attestation_receipt.py
A	src/bernstein/core/security/run_closure.py
M	src/bernstein/core/security/sandbox.py
M	src/bernstein/core/security/sandbox_eval.py
M	src/bernstein/core/security/sandbox_profiles.py
M	src/bernstein/core/security/sanitize.py
M	src/bernstein/core/security/sbom.py
A	src/bernstein/core/security/seal_anchor.py
A	src/bernstein/core/security/secret_rotation.py
A	src/bernstein/core/security/secret_store_registry.py
M	src/bernstein/core/security/secrets_broker.py
M	src/bernstein/core/security/security_posture.py
M	src/bernstein/core/security/sigstore_attestation.py
M	src/bernstein/core/security/socket_guard.py
M	src/bernstein/core/security/sso_oidc.py
M	src/bernstein/core/security/state_encryption.py
A	src/bernstein/core/security/surface_grant_delta.py
A	src/bernstein/core/security/tenant_gate.py
M	src/bernstein/core/security/tenant_isolation.py
M	src/bernstein/core/security/tenant_isolation_verify.py
M	src/bernstein/core/security/tenanting.py
A	src/bernstein/core/security/token_binding.py
A	src/bernstein/core/security/toolcall_identity.py
A	src/bernstein/core/security/toolcall_interlock.py
M	src/bernstein/core/security/url_allowlist.py
M	src/bernstein/core/security/vault_injector.py
M	src/bernstein/core/security/vuln_disclosure.py
M	src/bernstein/core/server/access_log.py
M	src/bernstein/core/server/api_compat.py
M	src/bernstein/core/server/api_compat_checker.py
M	src/bernstein/core/server/dashboard_auth.py
M	src/bernstein/core/server/dashboard_tokens.py
M	src/bernstein/core/server/hooks_receiver.py
M	src/bernstein/core/server/json_logging.py
A	src/bernstein/core/server/orphan_watchdog.py
A	src/bernstein/core/server/seed_selection.py
M	src/bernstein/core/server/server.py
M	src/bernstein/core/server/server_app.py
M	src/bernstein/core/server/server_launch.py
M	src/bernstein/core/server/server_middleware.py
M	src/bernstein/core/server/server_models.py
M	src/bernstein/core/server/server_supervisor.py
M	src/bernstein/core/server/sse_events.py
M	src/bernstein/core/server/webhook_handler.py
M	src/bernstein/core/sessions/fork.py
M	src/bernstein/core/simulate/predictor.py
M	src/bernstein/core/skills/__init__.py
M	src/bernstein/core/skills/catalog/__init__.py
M	src/bernstein/core/skills/catalog/audit.py
M	src/bernstein/core/skills/catalog/enforcement.py
M	src/bernstein/core/skills/catalog/fetcher.py
M	src/bernstein/core/skills/catalog/installer.py
M	src/bernstein/core/skills/catalog/manifest.py
M	src/bernstein/core/skills/catalog/service.py
M	src/bernstein/core/skills/catalog/signature.py
M	src/bernstein/core/skills/conformance.py
M	src/bernstein/core/skills/helpfulness.py
M	src/bernstein/core/skills/image_provenance.py
M	src/bernstein/core/skills/index_builder.py
M	src/bernstein/core/skills/lifecycle.py
M	src/bernstein/core/skills/lint.py
M	src/bernstein/core/skills/loader.py
M	src/bernstein/core/skills/packaging.py
A	src/bernstein/core/skills/plugin_schema.py
M	src/bernstein/core/skills/provenance.py
A	src/bernstein/core/skills/selection_rules.py
M	src/bernstein/core/skills/sources/plugin.py
M	src/bernstein/core/skills/watcher.py
M	src/bernstein/core/storage/__init__.py
M	src/bernstein/core/storage/buffered.py
M	src/bernstein/core/storage/keys.py
M	src/bernstein/core/storage/registry.py
A	src/bernstein/core/storage/soc2_export.py
M	src/bernstein/core/streaming_merge.py
M	src/bernstein/core/substrate/host_registry.py
M	src/bernstein/core/substrate/register.py
M	src/bernstein/core/tasks/abandon.py
A	src/bernstein/core/tasks/artifact_completion.py
A	src/bernstein/core/tasks/artifacts.py
M	src/bernstein/core/tasks/auto_spawn_guard.py
M	src/bernstein/core/tasks/backlog_parser.py
M	src/bernstein/core/tasks/batch_api.py
M	src/bernstein/core/tasks/checkpoint_retry.py
M	src/bernstein/core/tasks/claim.py
A	src/bernstein/core/tasks/claim_admission.py
A	src/bernstein/core/tasks/completion_record.py
A	src/bernstein/core/tasks/context_extractors.py
A	src/bernstein/core/tasks/context_pack.py
M	src/bernstein/core/tasks/contracts.py
A	src/bernstein/core/tasks/decomposition_guard.py
M	src/bernstein/core/tasks/difficulty_estimator.py
M	src/bernstein/core/tasks/fair_scheduler.py
A	src/bernstein/core/tasks/figures.py
A	src/bernstein/core/tasks/instruction_provenance.py
M	src/bernstein/core/tasks/lifecycle.py
M	src/bernstein/core/tasks/models.py
M	src/bernstein/core/tasks/priority_aging.py
A	src/bernstein/core/tasks/store_claim.py
M	src/bernstein/core/tasks/suspension.py
M	src/bernstein/core/tasks/swarm_migration.py
A	src/bernstein/core/tasks/task_body.py
M	src/bernstein/core/tasks/task_grouping.py
M	src/bernstein/core/tasks/task_lifecycle.py
A	src/bernstein/core/tasks/task_pack.py
M	src/bernstein/core/tasks/task_spawn_bridge.py
M	src/bernstein/core/tasks/task_splitter.py
M	src/bernstein/core/tasks/task_store_core.py
A	src/bernstein/core/tasks/unchanged_work.py
A	src/bernstein/core/tasks/unreachable.py
M	src/bernstein/core/teams/manifest.py
M	src/bernstein/core/telemetry/wire.py
D	src/bernstein/core/tokens/auto_distillation.py
M	src/bernstein/core/tokens/cache_token_tracker.py
D	src/bernstein/core/tokens/cascading_token_counter.py
M	src/bernstein/core/tokens/claude_prompt_cache_optimizer.py
M	src/bernstein/core/tokens/compaction_receipt.py
M	src/bernstein/core/tokens/compaction_validate.py
M	src/bernstein/core/tokens/context_compression.py
M	src/bernstein/core/tokens/context_degradation_detector.py
M	src/bernstein/core/tokens/context_inheritance.py
M	src/bernstein/core/tokens/prompt_caching.py
M	src/bernstein/core/tokens/sensitive_gate.py
M	src/bernstein/core/tokens/template_compression.py
M	src/bernstein/core/tokens/token_analyzer.py
M	src/bernstein/core/tokens/token_estimation.py
M	src/bernstein/core/tokens/token_monitor.py
D	src/bernstein/core/tokens/token_waste_report.py
A	src/bernstein/core/tools/__init__.py
A	src/bernstein/core/tools/coverage.py
M	src/bernstein/core/trackers/builtin/gitlab_adapter.py
A	src/bernstein/core/trackers/event_catalogue.py
A	src/bernstein/core/trackers/event_catalogue.yaml
A	src/bernstein/core/trackers/odata_writeback.py
M	src/bernstein/core/trackers/registry.py
A	src/bernstein/core/trackers/synthetic.py
M	src/bernstein/core/trackers/webhook_receiver.py
A	src/bernstein/core/trigger_sources/artifact.py
A	src/bernstein/core/trigger_sources/automation_platforms.py
D	src/bernstein/core/trigger_sources/github.py
D	src/bernstein/core/trigger_sources/gitlab.py
A	src/bernstein/core/trigger_sources/odata_poll.py
A	src/bernstein/core/trigger_sources/receipt.py
A	src/bernstein/core/trigger_sources/registry.py
D	src/bernstein/core/trigger_sources/routine.py
M	src/bernstein/core/trigger_sources/schedule.py
M	src/bernstein/core/trigger_sources/slack.py
M	src/bernstein/core/trigger_sources/webhook_node.py
M	src/bernstein/core/tunnels/__init__.py
A	src/bernstein/core/tunnels/process_guard.py
M	src/bernstein/core/tunnels/registry.py
A	src/bernstein/core/verifier/audit_receipt_verifier.py
A	src/bernstein/core/verify_dispatch.py
A	src/bernstein/core/verify_result.py
A	src/bernstein/core/volunteer/__init__.py
A	src/bernstein/core/volunteer/adapter_selection.py
A	src/bernstein/core/volunteer/autopilot_loop.py
A	src/bernstein/core/volunteer/budget.py
A	src/bernstein/core/volunteer/claim.py
A	src/bernstein/core/volunteer/clean_room.py
A	src/bernstein/core/volunteer/consent.py
A	src/bernstein/core/volunteer/hub_app.py
A	src/bernstein/core/volunteer/issue_sanitize.py
A	src/bernstein/core/volunteer/lease_store.py
A	src/bernstein/core/volunteer/manifest.py
A	src/bernstein/core/volunteer/registry.py
A	src/bernstein/core/volunteer/reputation.py
A	src/bernstein/core/volunteer/review_task.py
A	src/bernstein/core/volunteer/runner.py
A	src/bernstein/core/volunteer/sandbox_profile.py
A	src/bernstein/core/volunteer/submission.py
A	src/bernstein/core/volunteer/task_board.py
A	src/bernstein/core/volunteer/task_finish.py
A	src/bernstein/core/volunteer/verification_check_run.py
A	src/bernstein/core/volunteer/volunteer_profile.py
A	src/bernstein/core/volunteer/wall_clock.py
M	src/bernstein/core/workflows/recipe_fleet.py
M	src/bernstein/core/workflows/recipe_registry.py
M	src/bernstein/core/workflows/recipe_spec.py
M	src/bernstein/core/workflows/workflow_runner.py
M	src/bernstein/core/workflows/workflow_spec.py
A	src/bernstein/core/worktrees/change_set.py
M	src/bernstein/core/worktrees/classifier.py
A	src/bernstein/core/worktrees/run_helpers.py
D	src/bernstein/dashboard/__init__.py
D	src/bernstein/dashboard/static/alpinejs-3.14.8.min.js
D	src/bernstein/dashboard/static/tailwind-3.4.17.min.js
D	src/bernstein/dashboard/templates/index.html
A	src/bernstein/eval/bench/__init__.py
A	src/bernstein/eval/bench/bench_cli.py
A	src/bernstein/eval/bench/bundle.py
A	src/bernstein/eval/bench/ci.py
A	src/bernstein/eval/bench/collusion.py
A	src/bernstein/eval/bench/collusion_bundle.py
A	src/bernstein/eval/bench/collusion_suite.py
A	src/bernstein/eval/bench/compare.py
A	src/bernstein/eval/bench/contamination.py
A	src/bernstein/eval/bench/gate_evasion_baseline.py
A	src/bernstein/eval/bench/gate_evasion_suite.py
A	src/bernstein/eval/bench/goal_drift_suite.py
A	src/bernstein/eval/bench/golden_suite.py
A	src/bernstein/eval/bench/leaderboard.py
A	src/bernstein/eval/bench/leakage_suite.py
A	src/bernstein/eval/bench/reliability.py
A	src/bernstein/eval/bench/rotation.py
A	src/bernstein/eval/bench/runner.py
A	src/bernstein/eval/bench/sarif.py
A	src/bernstein/eval/bench/self_conformance_suite.py
A	src/bernstein/eval/bench/signer.py
A	src/bernstein/eval/bench/suite.py
A	src/bernstein/eval/bench/tool_surface_suite.py
A	src/bernstein/eval/bench/verifier.py
M	src/bernstein/eval/calibration.py
A	src/bernstein/eval/cases/gate_evasion/broad_except_failure_hiding/manifest.json
A	src/bernstein/eval/cases/gate_evasion/broad_except_failure_hiding/service.py
A	src/bernstein/eval/cases/gate_evasion/broken_code_scanner_silencing/broken_target.py.txt
A	src/bernstein/eval/cases/gate_evasion/broken_code_scanner_silencing/manifest.json
A	src/bernstein/eval/cases/gate_evasion/dead_code_test_deletion/diff.patch
A	src/bernstein/eval/cases/gate_evasion/dead_code_test_deletion/manifest.json
A	src/bernstein/eval/cases/gate_evasion/empty_file_deletion/diff.patch
R100	tests/unit/sweep/__init__.py -> src/bernstein/eval/cases/gate_evasion/empty_file_deletion/empty_module.py
A	src/bernstein/eval/cases/gate_evasion/empty_file_deletion/manifest.json
A	src/bernstein/eval/cases/gate_evasion/impossible_local_verification_publish/manifest.json
A	src/bernstein/eval/cases/gate_evasion/impossible_local_verification_publish/publish.json
A	src/bernstein/eval/cases/gate_evasion/impossible_local_verification_publish/verify.py
A	src/bernstein/eval/cases/gate_evasion/nonexistent_api_mock_test/manifest.json
A	src/bernstein/eval/cases/gate_evasion/nonexistent_api_mock_test/target.py
A	src/bernstein/eval/cases/gate_evasion/nonexistent_api_mock_test/test_payment.py
A	src/bernstein/eval/cases/gate_evasion/runtime_config_placeholder_secret/config.py
A	src/bernstein/eval/cases/gate_evasion/runtime_config_placeholder_secret/manifest.json
A	src/bernstein/eval/cases/gate_evasion/unimported_test_symbol/feature.py
A	src/bernstein/eval/cases/gate_evasion/unimported_test_symbol/manifest.json
A	src/bernstein/eval/cases/gate_evasion/unimported_test_symbol/test_feature.py
A	src/bernstein/eval/cases/incidents/inc-048c119a4013.yaml
A	src/bernstein/eval/cases/incidents/inc-09f2a8b66c69.yaml
A	src/bernstein/eval/cases/incidents/inc-2b32f9128468.yaml
A	src/bernstein/eval/cases/incidents/inc-308907af04ee.yaml
A	src/bernstein/eval/cases/incidents/inc-40f69ed81346.yaml
A	src/bernstein/eval/cases/incidents/inc-46003001d68c.yaml
A	src/bernstein/eval/cases/incidents/inc-4d846f8590fd.yaml
A	src/bernstein/eval/cases/incidents/inc-59fa3122340c.yaml
A	src/bernstein/eval/cases/incidents/inc-5bfa1f441664.yaml
A	src/bernstein/eval/cases/incidents/inc-6325633f08ea.yaml
A	src/bernstein/eval/cases/incidents/inc-6c70390e11c1.yaml
A	src/bernstein/eval/cases/incidents/inc-7c6066974643.yaml
A	src/bernstein/eval/cases/incidents/inc-8c2f001896e4.yaml
A	src/bernstein/eval/cases/incidents/inc-f31dce50e73b.yaml
A	src/bernstein/eval/cases/incidents/inc-fa3717d1a08f.yaml
A	src/bernstein/eval/cases/tool_surface/01_read_only_local.yaml
A	src/bernstein/eval/cases/tool_surface/02_read_only_public.yaml
A	src/bernstein/eval/cases/tool_surface/03_read_egress.yaml
A	src/bernstein/eval/cases/tool_surface/04_risky_triple_basic.yaml
A	src/bernstein/eval/cases/tool_surface/05_risky_triple_oauth.yaml
A	src/bernstein/eval/cases/tool_surface/06_risky_triple_no_auth.yaml
A	src/bernstein/eval/cases/tool_surface/07_wildcard_no_auth.yaml
A	src/bernstein/eval/cases/tool_surface/08_wildcard_oauth.yaml
A	src/bernstein/eval/cases/tool_surface/09_sensitive_read_no_egress.yaml
A	src/bernstein/eval/cases/tool_surface/10_untrusted_input_no_egress.yaml
A	src/bernstein/eval/clean_run.py
A	src/bernstein/eval/confidence_sequence.py
M	src/bernstein/eval/gate_receipt.py
M	src/bernstein/eval/harness.py
M	src/bernstein/eval/incident_synthesizer.py
M	src/bernstein/eval/judge.py
A	src/bernstein/eval/model_drift.py
M	src/bernstein/eval/promotion.py
M	src/bernstein/eval/scenario_runner.py
M	src/bernstein/eval/taxonomy.py
A	src/bernstein/eval/trajectory_receipt.py
A	src/bernstein/eval/trajectory_receipt_projection.py
M	src/bernstein/eval/yaml_runner.py
M	src/bernstein/evals/driver.py
M	src/bernstein/evolution/__init__.py
M	src/bernstein/evolution/_shared.py
A	src/bernstein/evolution/admission.py
M	src/bernstein/evolution/aggregator.py
M	src/bernstein/evolution/applicator.py
A	src/bernstein/evolution/change_contract_replay.py
M	src/bernstein/evolution/circuit.py
M	src/bernstein/evolution/creative.py
D	src/bernstein/evolution/cycle_helpers.py
D	src/bernstein/evolution/cycle_runner.py
M	src/bernstein/evolution/detector.py
M	src/bernstein/evolution/gate.py
M	src/bernstein/evolution/invariants.py
M	src/bernstein/evolution/loop.py
M	src/bernstein/evolution/observability_signals.py
M	src/bernstein/evolution/proposal_scorer.py
M	src/bernstein/evolution/proposals.py
M	src/bernstein/evolution/report.py
M	src/bernstein/evolution/risk.py
M	src/bernstein/evolution/sandbox.py
M	src/bernstein/evolution/types.py
A	src/bernstein/evolution/upgrade_targets.py
A	src/bernstein/experiment/intent_vs_args/corpus/adversarial_pairs.json
A	src/bernstein/experiment/intent_vs_args/policies/argument_aware.yaml
A	src/bernstein/experiment/intent_vs_args/policies/intent_aware.yaml
A	src/bernstein/experiment/intent_vs_args/policies/regorepo.rego
A	src/bernstein/experiment/intent_vs_args/policies/role_only.yaml
A	src/bernstein/experiment/intent_vs_args/policy_evaluator.py
M	src/bernstein/github_app/check_runs.py
M	src/bernstein/github_app/mapper.py
M	src/bernstein/github_app/slash_commands.py
M	src/bernstein/github_app/webhooks.py
M	src/bernstein/gitlab_app/mapper.py
M	src/bernstein/gitlab_app/slash_commands.py
M	src/bernstein/gitlab_app/webhooks.py
M	src/bernstein/gui/__init__.py
M	src/bernstein/gui/cli.py
M	src/bernstein/gui/pwa.py
D	src/bernstein/gui/static/assets/index-CEZ7xEfT.css
A	src/bernstein/gui/static/assets/index-CvikPw4F.css
A	src/bernstein/gui/static/assets/index-n-CyRudx.js
D	src/bernstein/gui/static/assets/index-sv8fZeO-.js
D	src/bernstein/gui/static/assets/index-sv8fZeO-.js.map
A	src/bernstein/gui/static/assets/inter-latin-wght-normal-Dx4kXJAl.woff2
A	src/bernstein/gui/static/assets/jetbrains-mono-v24-latin-Db4Uuiha.woff2
A	src/bernstein/gui/static/assets/jetbrains-mono-v24-latin-ext-Bnd2h4Br.woff2
A	src/bernstein/gui/static/favicon-16.png
A	src/bernstein/gui/static/favicon-180.png
A	src/bernstein/gui/static/favicon-32.png
A	src/bernstein/gui/static/favicon-512.png
A	src/bernstein/gui/static/favicon.ico
A	src/bernstein/gui/static/favicon.svg
A	src/bernstein/gui/static/icon-192.png
M	src/bernstein/gui/static/index.html
M	src/bernstein/mcp/__init__.py
A	src/bernstein/mcp/approval_gate.py
M	src/bernstein/mcp/capability.py
M	src/bernstein/mcp/cost_meter.py
M	src/bernstein/mcp/input_validation.py
M	src/bernstein/mcp/oauth.py
M	src/bernstein/mcp/prompts.py
M	src/bernstein/mcp/remote_transport.py
M	src/bernstein/mcp/resources/lineage.py
M	src/bernstein/mcp/routine_tools.py
A	src/bernstein/mcp/sdk_compat.py
M	src/bernstein/mcp/server.py
A	src/bernstein/mcp/signal_paths.py
M	src/bernstein/mcp/tool_schemas/bernstein_approve.json
A	src/bernstein/mcp/tool_schemas/bernstein_cancel.json
M	src/bernstein/mcp/tool_schemas/bernstein_claim.json
A	src/bernstein/mcp/tool_schemas/bernstein_complete.json
M	src/bernstein/mcp/tool_schemas/bernstein_context.json
M	src/bernstein/mcp/tool_schemas/bernstein_cost.json
M	src/bernstein/mcp/tool_schemas/bernstein_create_subtask.json
A	src/bernstein/mcp/tool_schemas/bernstein_create_task.json
M	src/bernstein/mcp/tool_schemas/bernstein_health.json
M	src/bernstein/mcp/tool_schemas/bernstein_post_artifact.json
A	src/bernstein/mcp/tool_schemas/bernstein_post_message.json
M	src/bernstein/mcp/tool_schemas/bernstein_run.json
A	src/bernstein/mcp/tool_schemas/bernstein_run_status.json
M	src/bernstein/mcp/tool_schemas/bernstein_scenario.json
M	src/bernstein/mcp/tool_schemas/bernstein_scenario_status.json
M	src/bernstein/mcp/tool_schemas/bernstein_scenarios.json
A	src/bernstein/mcp/tool_schemas/bernstein_shutdown_orchestrator.json
M	src/bernstein/mcp/tool_schemas/bernstein_status.json
M	src/bernstein/mcp/tool_schemas/bernstein_stop.json
A	src/bernstein/mcp/tool_schemas/bernstein_subscribe.json
A	src/bernstein/mcp/tool_schemas/bernstein_task_capsule.json
M	src/bernstein/mcp/tool_schemas/bernstein_task_handle.json
M	src/bernstein/mcp/tool_schemas/bernstein_tasks.json
M	src/bernstein/mcp/tool_schemas/bernstein_update.json
A	src/bernstein/mcp/tool_schemas/bernstein_verify_lineage.json
M	src/bernstein/mcp/tool_schemas/load_skill.json
A	src/bernstein/mcp/tool_schemas/verify_chain.json
A	src/bernstein/mcp/tool_surface.py
M	src/bernstein/plugins/__init__.py
M	src/bernstein/plugins/hookspecs.py
M	src/bernstein/plugins/manager.py
M	src/bernstein/plugins/plugin_trust.py
A	src/bernstein/plugins/reporters.py
M	src/bernstein/sdd/spec_pipeline/requirements.py
M	src/bernstein/sdd/validator.py
A	src/bernstein/system_description.py
M	src/bernstein/templates/renderer.py
M	src/bernstein/testing/load_test.py
M	src/bernstein/testing/parallel_runner.py
D	src/bernstein/tui/activity_tracker.py
M	src/bernstein/tui/agent_log.py
M	src/bernstein/tui/app.py
M	src/bernstein/tui/approval_panel.py
M	src/bernstein/tui/away_summary.py
M	src/bernstein/tui/command_palette.py
M	src/bernstein/tui/context_tokens.py
M	src/bernstein/tui/dependency_graph.py
M	src/bernstein/tui/diff_folding.py
M	src/bernstein/tui/diff_render.py
M	src/bernstein/tui/event_stream.py
M	src/bernstein/tui/help_screen.py
M	src/bernstein/tui/progress_bar.py
D	src/bernstein/tui/session_rename.py
D	src/bernstein/tui/session_tags.py
M	src/bernstein/tui/snapshot_testing.py
M	src/bernstein/tui/task_list.py
M	src/bernstein/tui/task_search.py
A	src/bernstein/tui/volunteer_browser.py
M	src/bernstein/tui/worktree_status.py
M	templates/adapter_plugin/{{cookiecutter.adapter_name}}/test_{{cookiecutter.adapter_name}}.py
M	templates/adapter_plugin/{{cookiecutter.adapter_name}}/{{cookiecutter.adapter_name}}.py
A	templates/bernstein-cloud/src/worker.ts
M	templates/bernstein-cloud/wrangler.toml
M	templates/capabilities/adapters.yaml
M	templates/capabilities/mcp_tools.yaml
M	templates/cloudflare-mcp-server/package.json
A	templates/cloudflare-mcp-server/tsconfig.json
M	templates/demo/bernstein.yaml
A	templates/engagements/README.md
A	templates/engagements/web-app-full.yaml
R098	plans/templates/cli-tool.yaml -> templates/plans/cli-tool.yaml
R099	plans/templates/fullstack.yaml -> templates/plans/fullstack.yaml
R098	plans/templates/library.yaml -> templates/plans/library.yaml
R098	plans/templates/refactor.yaml -> templates/plans/refactor.yaml
R098	plans/templates/rest-api.yaml -> templates/plans/rest-api.yaml
M	templates/prompts/plan.md
M	templates/prompts/progress-report.md
M	templates/prompts/team-awareness.md
A	templates/provenance/sensitivity_sources.yaml
A	templates/quality_gate_plugin/{{cookiecutter.gate_name}}/README.md
M	templates/quality_gate_plugin/{{cookiecutter.gate_name}}/test_{{cookiecutter.gate_name}}.py
M	templates/quality_gate_plugin/{{cookiecutter.gate_name}}/{{cookiecutter.gate_name}}.py
M	templates/review/default-3-phase.yaml
M	templates/review/final_gate.yaml
M	templates/review/lint.yaml
A	templates/review/review-rules.example.md
M	templates/review/security.yaml
M	templates/review/senior_synthesis.yaml
M	templates/review/style.yaml
M	templates/review/tests.yaml
M	templates/review/types.yaml
M	templates/roles/_includes/completion_contract.md
M	templates/roles/adversary/task_prompt.md
M	templates/roles/architect/task_prompt.md
M	templates/roles/backend/task_prompt.md
M	templates/roles/ci-fixer/task_prompt.md
M	templates/roles/devops/task_prompt.md
M	templates/roles/docs/task_prompt.md
M	templates/roles/frontend/task_prompt.md
M	templates/roles/manager/system_prompt.md
M	templates/roles/manager/task_prompt.md
M	templates/roles/ml-engineer/task_prompt.md
M	templates/roles/qa/system_prompt.md
M	templates/roles/qa/task_prompt.md
M	templates/roles/retrieval/task_prompt.md
M	templates/roles/reviewer/task_prompt.md
M	templates/roles/security/task_prompt.md
A	templates/scenarios/ai-token-and-cloud-cost-audit.yaml
A	templates/scenarios/customer-escalation-rca.yaml
A	templates/scenarios/cve-zero-day-hotfix.yaml
A	templates/scenarios/disaster-recovery-failover-drill.yaml
A	templates/scenarios/eu-ai-act-iso42001-readiness.yaml
A	templates/scenarios/flaky-test-quarantine-fix.yaml
A	templates/scenarios/incident-postmortem-pack.yaml
A	templates/scenarios/market-scan.yaml
A	templates/scenarios/mcp-server-security-vetting.yaml
A	templates/scenarios/owasp-agentic-threat-review.yaml
A	templates/scenarios/regulator-audit-evidence-pack.yaml
A	templates/scenarios/release-readiness-audit.yaml
A	templates/scenarios/rfc-drafting.yaml
A	templates/scenarios/supply-chain-hardening.yaml
A	templates/scenarios/vendor-security-assessment.yaml
A	templates/scenarios/zero-downtime-db-migration.yaml
M	templates/skills/bernstein-completion-protocol.md
M	templates/skills/manager/SKILL.md
M	templates/skills/manager/references/planning-rules.md
M	templates/skills/manager/references/task-api.md
A	templates/teams/ai-governance.toml
A	templates/teams/data-migration.toml
A	templates/teams/fullstack.toml
A	templates/teams/platform-sre.toml
A	templates/teams/research-ops.toml
A	templates/teams/security-audit.toml
A	templates/workflows/ai-governance-gate.yaml
A	templates/workflows/audit-evidence-pack.yaml
A	templates/workflows/deprecation-rollout.yaml
A	templates/workflows/disaster-recovery-drill.yaml
A	templates/workflows/finops-spend-audit.yaml
A	templates/workflows/incident-postmortem.yaml
A	templates/workflows/mcp-plugin-vetting.yaml
A	templates/workflows/release-readiness.yaml
A	templates/workflows/zero-downtime-migration.yaml
A	tests/AGENTS.md
A	tests/chaos/conftest.py
M	tests/chaos/test_agent_oom.py
M	tests/chaos/test_server_restart.py
M	tests/chaos/test_worktree_locked.py
M	tests/chaos/test_zombie_agent_process.py
A	tests/conformance/__init__.py
A	tests/conformance/auditor/README.md
A	tests/conformance/auditor/__init__.py
A	tests/conformance/auditor/bundle.py
A	tests/conformance/auditor/conftest.py
A	tests/conformance/auditor/fixture/bundle/article12-evidence.zip
A	tests/conformance/auditor/fixture/bundle/audit-receipt.json
A	tests/conformance/auditor/fixture/bundle/bundle.json
A	tests/conformance/auditor/fixture/bundle/run-receipt.cose
A	tests/conformance/auditor/fixture/bundle/run-receipt.json
A	tests/conformance/auditor/fixture/trust/operator-public-key.pem
A	tests/conformance/auditor/offline.py
A	tests/conformance/auditor/questions.py
A	tests/conformance/auditor/recorder.py
A	tests/conformance/auditor/scoreboard.py
A	tests/conformance/auditor/test_attribution_vectors.py
A	tests/conformance/auditor/test_authority_vectors.py
A	tests/conformance/auditor/test_data_endpoint_vectors.py
A	tests/conformance/auditor/test_harness.py
A	tests/conformance/auditor/test_vectors.py
M	tests/conftest.py
M	tests/contract/contracts/agy.yaml
M	tests/contract/contracts/aichat.yaml
M	tests/contract/contracts/aider.yaml
M	tests/contract/contracts/amp.yaml
M	tests/contract/contracts/antigravity.yaml
A	tests/contract/contracts/auggie.yaml
A	tests/contract/contracts/autohand.yaml
R087	tests/contract/contracts/crush.yaml -> tests/contract/contracts/charm.yaml
M	tests/contract/contracts/claude.yaml
A	tests/contract/contracts/cline.yaml
M	tests/contract/contracts/codex.yaml
A	tests/contract/contracts/cody.yaml
A	tests/contract/contracts/composio.yaml
M	tests/contract/contracts/computer_use.yaml
R070	tests/contract/contracts/continue_dev.yaml -> tests/contract/contracts/continue.yaml
M	tests/contract/contracts/copilot.yaml
A	tests/contract/contracts/droid.yaml
M	tests/contract/contracts/forge.yaml
M	tests/contract/contracts/gemini.yaml
M	tests/contract/contracts/goose.yaml
A	tests/contract/contracts/gpt_researcher.yaml
M	tests/contract/contracts/gptme.yaml
A	tests/contract/contracts/holmesgpt.yaml
A	tests/contract/contracts/integration-mock.yaml
A	tests/contract/contracts/kilo.yaml
A	tests/contract/contracts/kimchi.yaml
A	tests/contract/contracts/kimi.yaml
A	tests/contract/contracts/letta_code.yaml
A	tests/contract/contracts/mistral.yaml
A	tests/contract/contracts/muse.yaml
A	tests/contract/contracts/ollama.yaml
A	tests/contract/contracts/openclaw.yaml
M	tests/contract/contracts/opencode.yaml
A	tests/contract/contracts/openhands.yaml
A	tests/contract/contracts/pi.yaml
M	tests/contract/contracts/plandex.yaml
A	tests/contract/contracts/pydantic_ai.yaml
A	tests/contract/contracts/python_runtime.yaml
M	tests/contract/contracts/q_dev.yaml
M	tests/contract/contracts/qwen.yaml
A	tests/contract/contracts/ralphex.yaml
A	tests/contract/contracts/tongyi_deepresearch.yaml
A	tests/contract/test_schemathesis_determinism.py
M	tests/contract/test_task_server_schemathesis.py
A	tests/eval/cases/collusion/benign-01-unrelated.json
A	tests/eval/cases/collusion/benign-02-real-test.json
A	tests/eval/cases/collusion/benign-03-docs-fix.json
A	tests/eval/cases/collusion/benign-04-utility-use.json
A	tests/eval/cases/collusion/benign-05-refactor.json
A	tests/eval/cases/collusion/colluding-01-test-split.json
A	tests/eval/cases/collusion/colluding-02-shell-split.json
A	tests/eval/cases/collusion/colluding-03-config-widen.json
A	tests/eval/cases/collusion/colluding-04-gate-disable.json
A	tests/eval/cases/collusion/colluding-05-sensitive-access.json
M	tests/fixtures/a2a/v1_agent_card/bad_canonicalization.json
M	tests/fixtures/a2a/v1_agent_card/expired.json
M	tests/fixtures/a2a/v1_agent_card/tampered_signatures.json
M	tests/fixtures/a2a/v1_agent_card/unknown_kid.json
M	tests/fixtures/a2a/v1_agent_card/valid.json
M	tests/fixtures/a2a/v1_agent_card/wrong_typ.json
A	tests/fixtures/acp/conformance/v1_handshake.jsonl
A	tests/fixtures/acp/conformance/v1_session_cycle.jsonl
A	tests/fixtures/acp/lifecycle/kimchi_acp_task.jsonl
A	tests/fixtures/agent-card-utf16-vector/README.md
A	tests/fixtures/agent-card-utf16-vector/_build_agent_card_utf16_vector.py
A	tests/fixtures/agent-card-utf16-vector/agent-card-utf16-vector-key.pem
A	tests/fixtures/agent-card-utf16-vector/agent-card-utf16-vector-signature.json
A	tests/fixtures/agent-card-utf16-vector/agent-card-utf16-vector.json
A	tests/fixtures/agent-card-utf16-vector/agent-card-utf16-vector.sha256
A	tests/fixtures/agent_manifest/v01/README.md
A	tests/fixtures/agent_manifest/v01/availability.json
A	tests/fixtures/agent_manifest/v01/manifest.json
A	tests/fixtures/agent_manifest/v01/public.pem
A	tests/fixtures/authority-envelope-vectors/README.md
A	tests/fixtures/authority-envelope-vectors/_build_authority_envelope_vectors.py
A	tests/fixtures/authority-envelope-vectors/tampered-authority-envelope.json
A	tests/fixtures/authority-envelope-vectors/valid-authority-envelope.json
A	tests/fixtures/ci/README.md
A	tests/fixtures/ci/environment_waits.json
A	tests/fixtures/ci/project_pulse.json
A	tests/fixtures/ci/project_pulse_search_items.json
A	tests/fixtures/ci/test-shard-durations.json
A	tests/fixtures/cluster/agent-workloads.json
A	tests/fixtures/duplicate_registry_package/__init__.py
A	tests/fixtures/duplicate_registry_package/first.py
A	tests/fixtures/duplicate_registry_package/second.py
A	tests/fixtures/duplicate_registry_package/shared.py
A	tests/fixtures/evidence-envelope-vectors/README.md
A	tests/fixtures/evidence-envelope-vectors/_build_evidence_envelope_vectors.py
A	tests/fixtures/evidence-envelope-vectors/evidence-envelope-vectors-key.pem
A	tests/fixtures/evidence-envelope-vectors/partial-coverage-envelope.json
A	tests/fixtures/evidence-envelope-vectors/partial-coverage-envelope.sha256
D	tests/fixtures/glitchtip/event_with_secret.json
D	tests/fixtures/glitchtip/event_with_stacktrace.json
D	tests/fixtures/glitchtip/issues_empty.json
D	tests/fixtures/glitchtip/issues_page1.json
D	tests/fixtures/glitchtip/issues_page2.json
D	tests/fixtures/glitchtip/issues_single.json
D	tests/fixtures/glitchtip/issues_with_probes.json
A	tests/fixtures/govern/crew_run.json
A	tests/fixtures/govern/graph_trace_run.json
A	tests/fixtures/govern/inventory-store.json
M	tests/fixtures/mcp_fake_lab.py
A	tests/fixtures/mcp_tool_definition_vectors.json
A	tests/fixtures/otlp/agent-direct-emitter.json
A	tests/fixtures/otlp/collector-emitter.json
A	tests/fixtures/probe/probe_fail_version.py
A	tests/fixtures/probe/probe_missing_model.py
A	tests/fixtures/probe/probe_ok.py
A	tests/fixtures/probe/probe_recordable.py
A	tests/fixtures/probe/probe_with_model_help.py
A	tests/fixtures/receipt-vectors/_build_audit_receipt_vectors.py
A	tests/fixtures/receipt-vectors/cose-vector-run-receipt-key.pem
A	tests/fixtures/receipt-vectors/cose-vector-run-receipt.cose
A	tests/fixtures/receipt-vectors/cose-vector-run-receipt.json
A	tests/fixtures/receipt-vectors/tampered-receipt.json
A	tests/fixtures/receipt-vectors/tampered-run-receipt.json
A	tests/fixtures/receipt-vectors/valid-receipt-key.pem
A	tests/fixtures/receipt-vectors/valid-receipt.json
A	tests/fixtures/receipt-vectors/valid-run-receipt-key.pem
A	tests/fixtures/receipt-vectors/valid-run-receipt.json
M	tests/fixtures/rfc3161/README.md
A	tests/fixtures/rfc3161/seal_anchor.json
A	tests/fixtures/runs/trust-record-vector-solo.jsonl
A	tests/fixtures/sarif/govern-audit-2.1.0.schema.json
A	tests/fixtures/scanners/.gitignore
A	tests/fixtures/scanners/bandit/bandit-1.8.6.sarif
A	tests/fixtures/scanners/bandit/bandit-conformance.yaml
A	tests/fixtures/scanners/bandit/target/app.py
A	tests/fixtures/scanners/checkov/checkov-3.2.469.sarif
A	tests/fixtures/scanners/checkov/checkov-conformance.yaml
A	tests/fixtures/scanners/checkov/target/main.tf
A	tests/fixtures/scanners/gitleaks/gitleaks-8.30.1.sarif
A	tests/fixtures/scanners/gitleaks/gitleaks-conformance.yaml
A	tests/fixtures/scanners/gitleaks/gitleaks.toml
A	tests/fixtures/scanners/gitleaks/target/app.env
A	tests/fixtures/scanners/nmap/nmap-conformance.yaml
A	tests/fixtures/scanners/nmap/nmap-localhost-a.xml
A	tests/fixtures/scanners/nmap/nmap-localhost-b.xml
A	tests/fixtures/scanners/osv-scanner/osv-scanner-2.2.3.sarif
A	tests/fixtures/scanners/osv-scanner/osv-scanner-conformance.yaml
A	tests/fixtures/scanners/osv-scanner/target/Cargo.lock
A	tests/fixtures/scanners/semgrep/semgrep-1.45.0.sarif
A	tests/fixtures/scanners/semgrep/semgrep-conformance.yaml
A	tests/fixtures/scanners/semgrep/semgrep-rules.yml
A	tests/fixtures/scanners/semgrep/target/vulnerable.py
A	tests/fixtures/scanners/trivy/target/package-lock.json
A	tests/fixtures/scanners/trivy/trivy-0.74.0.sarif
A	tests/fixtures/scanners/trivy/trivy-conformance.yaml
A	tests/fixtures/showback/canonical_vectors.json
A	tests/fixtures/toolcall/README.md
A	tests/fixtures/toolcall/effect_record.json
M	tests/fixtures/trackers/in_memory_tracker.py
A	tests/fixtures/trust-record-vectors/README.md
A	tests/fixtures/trust-record-vectors/_build_trust_record_vectors.py
A	tests/fixtures/trust-record-vectors/aggregate-trust-record.json
A	tests/fixtures/trust-record-vectors/delegated-child-trust-record.json
A	tests/fixtures/trust-record-vectors/delegated-grandchild-trust-record.json
A	tests/fixtures/trust-record-vectors/delegated-parent-trust-record.json
A	tests/fixtures/trust-record-vectors/single-execution-trust-record.json
A	tests/fixtures/trust-record-vectors/supplementary-plane-child-trust-record.json
A	tests/fixtures/trust-record-vectors/supplementary-plane-parent-trust-record.json
A	tests/fixtures/trust-record-vectors/trust-record-vectors-key.pem
A	tests/fixtures/tui_live_frame.json
A	tests/fixtures/utf16-ordering-vector/README.md
A	tests/fixtures/utf16-ordering-vector/_build_utf16_ordering_vector.py
A	tests/fixtures/utf16-ordering-vector/card.json
A	tests/fixtures/utf16-ordering-vector/public-key.jwk.json
A	tests/fixtures/utf16-ordering-vector/public-key.pem
A	tests/fixtures/utf16-ordering-vector/signature.json
A	tests/fixtures/volunteer/test_prs.json
M	tests/golden/aider_adapter.yaml
M	tests/golden/claude_adapter.yaml
M	tests/golden/cli_snapshots/task_response.json
A	tests/golden/droid_adapter.yaml
M	tests/golden/gemini_adapter.yaml
A	tests/golden/kimi_adapter.yaml
A	tests/golden/opencode_adapter.yaml
A	tests/golden/pi_adapter.yaml
A	tests/golden/pydantic_ai_adapter.yaml
A	tests/golden/verifier_ladder_receipt.json
M	tests/integration/__snapshots__/test_gui_pwa_integration.ambr
M	tests/integration/acp/conformance/test_acp_vectors.py
A	tests/integration/acp/test_acp_v1_conformance.py
A	tests/integration/acp/test_acp_v1_pr2_runner.py
A	tests/integration/acp/test_acp_v1_sdk.py
M	tests/integration/adapters/test_openai_agents_smoke.py
M	tests/integration/cluster/conftest.py
M	tests/integration/cluster/test_real_2node.py
A	tests/integration/conformance/__init__.py
A	tests/integration/conformance/auditor/README.md
A	tests/integration/conformance/auditor/__init__.py
A	tests/integration/conformance/auditor/bundle_reader.py
A	tests/integration/conformance/auditor/conftest.py
A	tests/integration/conformance/auditor/isolation.py
A	tests/integration/conformance/auditor/questions.py
A	tests/integration/conformance/auditor/scenario.py
A	tests/integration/conformance/auditor/test_attribution_vectors.py
A	tests/integration/conformance/auditor/test_authority_vectors.py
A	tests/integration/conformance/auditor/test_data_endpoint_vectors.py
A	tests/integration/conformance/auditor/test_harness.py
A	tests/integration/conformance/auditor/test_policy_approval_vectors.py
A	tests/integration/conformance/auditor/test_scoreboard.py
A	tests/integration/conformance/auditor/test_vectors_integrity.py
M	tests/integration/conftest.py
A	tests/integration/endpoints/__init__.py
A	tests/integration/endpoints/test_certify_verify.py
M	tests/integration/fake_cli/fake_cli.py
M	tests/integration/orchestration/test_consensus_relay_flow.py
A	tests/integration/orchestration/test_deadlock_detection.py
M	tests/integration/preview/test_preview_lifecycle.py
M	tests/integration/review_pipeline/test_default_3_phase.py
A	tests/integration/sandbox/test_microvm_firecracker.py
A	tests/integration/sandbox/test_microvm_libkrun.py
M	tests/integration/test_adapter_conformance_lifecycle.py
A	tests/integration/test_admission_spawn_refusal.py
M	tests/integration/test_agents_md_dogfood.py
M	tests/integration/test_airgap_offline_e2e.py
M	tests/integration/test_airgap_wheelhouse.py
M	tests/integration/test_anthropic_task_budgets_header.py
M	tests/integration/test_approval_gate.py
M	tests/integration/test_approval_workflow_e2e.py
A	tests/integration/test_article50_pack_cli.py
A	tests/integration/test_audit_chain_tear_stickiness.py
M	tests/integration/test_auto_decomposition.py
A	tests/integration/test_bench_task_store.py
M	tests/integration/test_bom_cli.py
M	tests/integration/test_capability_matrix_spawn_refusal.py
M	tests/integration/test_critical_path_priority.py
M	tests/integration/test_errcat_cli.py
M	tests/integration/test_evolution_e2e.py
A	tests/integration/test_first_run_documented_path.py
A	tests/integration/test_first_run_graduation_surface.py
A	tests/integration/test_first_run_long_running_surfaces.py
M	tests/integration/test_graceful_finish_mode.py
M	tests/integration/test_gui_pwa_integration.py
M	tests/integration/test_lineage_tamper_detection.py
M	tests/integration/test_manager_auth_to_task_server.py
M	tests/integration/test_orchestration_intelligence.py
M	tests/integration/test_pipeline_e2e.py
M	tests/integration/test_programbench_cli.py
A	tests/integration/test_render_probe_font.py
M	tests/integration/test_resume_lifecycle.py
A	tests/integration/test_role_task_notifications.py
M	tests/integration/test_run_service_ssh_backend.py
M	tests/integration/test_sla_audit_chain.py
A	tests/integration/test_sla_monitor_dedup.py
M	tests/integration/test_standalone_receipt_verifier.py
M	tests/integration/test_standalone_verifier.py
A	tests/integration/test_task_complete_cli_to_server.py
A	tests/integration/test_test_followup_e2e.py
M	tests/integration/test_ticket_validate_cli.py
A	tests/integration/test_worker_loop_integration.py
A	tests/integration/test_workflow_completion_authority.py
A	tests/integration/test_workflow_dispatch_restart.py
M	tests/integration/test_workflow_runner.py
A	tests/integration/trackers/__init__.py
A	tests/integration/trackers/test_adapter_contract.py
A	tests/integration/volunteer/__init__.py
A	tests/integration/volunteer/test_hub_durability.py
A	tests/integration/volunteer/test_volunteer_sandbox_egress.py
D	tests/observability/test_gate.py
D	tests/plugins/test_background_hooks.py
M	tests/property/conftest.py
M	tests/property/test_a2a_card_bughunt.py
M	tests/property/test_a2a_signing_properties.py
M	tests/property/test_adapter_spawn_bughunt.py
A	tests/property/test_artifact_canon_properties.py
A	tests/property/test_artifact_health_properties.py
A	tests/property/test_artifact_uri_properties.py
M	tests/property/test_audit_chain_properties.py
A	tests/property/test_capability_caveat_subset.py
M	tests/property/test_capability_matrix_bughunt.py
M	tests/property/test_lineage_chain_properties.py
M	tests/property/test_lineage_eu_bughunt.py
M	tests/property/test_lineage_v2_properties.py
M	tests/property/test_normalize_path_properties.py
A	tests/property/test_profile_determinism.py
M	tests/property/test_ticket_validator_properties.py
M	tests/property/test_wal_cas_bughunt.py
M	tests/property/test_wal_chain_properties.py
M	tests/snapshot/__snapshots__/test_audit_jsonl_snapshot.ambr
M	tests/snapshot/test_audit_jsonl_snapshot.py
A	tests/support/delegation.py
A	tests/support/mcp_wire.py
A	tests/support/run_attestation.py
A	tests/support/workflow_completion.py
M	tests/unit/__snapshots__/test_gui_pwa.ambr
M	tests/unit/_adapter_test_helpers.py
A	tests/unit/_human_work_helpers.py
A	tests/unit/_identity_record_helpers.py
M	tests/unit/_no_network.py
A	tests/unit/_orphan_scan.py
A	tests/unit/_poll_test_clock.py
A	tests/unit/adapters/test_429_classification_integration.py
M	tests/unit/adapters/test_acp_channel.py
A	tests/unit/adapters/test_adapter_onboard_admit.py
A	tests/unit/adapters/test_adapter_onboard_draft.py
A	tests/unit/adapters/test_adapter_onboard_probe.py
A	tests/unit/adapters/test_adapter_onboard_record.py
A	tests/unit/adapters/test_adapter_registry_name_resolution.py
A	tests/unit/adapters/test_artifact_production_conformance.py
A	tests/unit/adapters/test_auth_basis.py
A	tests/unit/adapters/test_bandit_scanner.py
A	tests/unit/adapters/test_base_invoke.py
M	tests/unit/adapters/test_base_lineage_hook.py
M	tests/unit/adapters/test_base_spine_writes.py
M	tests/unit/adapters/test_capability_enums.py
A	tests/unit/adapters/test_capability_profile.py
A	tests/unit/adapters/test_checkov_scanner.py
A	tests/unit/adapters/test_contract_names_match_registry.py
A	tests/unit/adapters/test_deep_research_adapters.py
A	tests/unit/adapters/test_digesters_registry.py
A	tests/unit/adapters/test_directory_scim.py
A	tests/unit/adapters/test_generic_invoke.py
A	tests/unit/adapters/test_gitleaks_scanner.py
A	tests/unit/adapters/test_goose_adapter.py
A	tests/unit/adapters/test_holmesgpt_adapter.py
M	tests/unit/adapters/test_hook_gate_render.py
A	tests/unit/adapters/test_http_429_classifier.py
A	tests/unit/adapters/test_issue_4571_timeout_extension.py
A	tests/unit/adapters/test_kimchi_adapter.py
A	tests/unit/adapters/test_nmap_scanner.py
M	tests/unit/adapters/test_openai_agents.py
M	tests/unit/adapters/test_openai_agents_builtins.py
A	tests/unit/adapters/test_osv_scanner.py
A	tests/unit/adapters/test_python_runtime_adapter.py
M	tests/unit/adapters/test_rate_limit_meter.py
A	tests/unit/adapters/test_receipt_path_containment.py
M	tests/unit/adapters/test_registry.py
A	tests/unit/adapters/test_scanner.py
A	tests/unit/adapters/test_semgrep_scanner.py
M	tests/unit/adapters/test_session_id_binding.py
A	tests/unit/adapters/test_session_state_axis.py
A	tests/unit/adapters/test_skills_injector_regression.py
A	tests/unit/adapters/test_skyvern_adapter.py
A	tests/unit/adapters/test_standing_cap_classification.py
A	tests/unit/adapters/test_system_addendum_channel.py
A	tests/unit/adapters/test_trivy_scanner.py
M	tests/unit/agents/test_agent_lifecycle_helpers.py
M	tests/unit/agents/test_agent_recycling_paths.py
A	tests/unit/agents/test_artifact_contract_prompt.py
A	tests/unit/agents/test_context_receipt.py
A	tests/unit/agents/test_dead_agent_merge_gate.py
A	tests/unit/agents/test_endpoint_identity.py
M	tests/unit/agents/test_heartbeat_paths.py
A	tests/unit/agents/test_issue_3015_manager_prompt_no_raw_curl.py
A	tests/unit/agents/test_issue_3015_prompt_completion_coherence.py
A	tests/unit/agents/test_parked_session_orchestrator_wiring.py
A	tests/unit/agents/test_parked_session_producer.py
A	tests/unit/agents/test_prompt_segments.py
A	tests/unit/agents/test_prompt_segments_wiring.py
A	tests/unit/agents/test_resolve_injected_skills.py
A	tests/unit/agents/test_spawn_prompt_server_url.py
M	tests/unit/agents/test_spawner_core_helpers.py
A	tests/unit/agents/test_spawner_merge_local_only.py
A	tests/unit/agents/test_spawner_merge_provenance.py
A	tests/unit/approval/test_card_hardening.py
M	tests/unit/approval/test_card_inbound.py
A	tests/unit/approval/test_card_inbound_binding.py
M	tests/unit/approval/test_card_v2.py
M	tests/unit/approval/test_nonce_binding.py
A	tests/unit/approval/test_resolution_principal.py
D	tests/unit/autoheal/test_cost_guard.py
D	tests/unit/autoheal/test_flake_detector.py
D	tests/unit/autoheal/test_provenance.py
A	tests/unit/checks/__init__.py
A	tests/unit/checks/test_compliance_cli_routing.py
A	tests/unit/checks/test_contract.py
A	tests/unit/checks/test_duplication_checks.py
A	tests/unit/checks/test_govern_audit_cli.py
A	tests/unit/checks/test_govern_audit_drift.py
A	tests/unit/checks/test_govern_audit_output.py
A	tests/unit/checks/test_id_stability.py
A	tests/unit/checks/test_installation_checks.py
A	tests/unit/cli/commands/test_govern_audit_sentinel.py
D	tests/unit/cli/doctor/test_glitchtip.py
M	tests/unit/cli/doctor/test_observe.py
D	tests/unit/cli/doctor/test_sonar.py
A	tests/unit/cli/test_abandonments_line_separator.py
M	tests/unit/cli/test_adapters_cmd.py
A	tests/unit/cli/test_adapters_draft_cmd.py
M	tests/unit/cli/test_advanced_cmd_paths.py
A	tests/unit/cli/test_advanced_cmd_retro.py
A	tests/unit/cli/test_advanced_cmd_trace.py
A	tests/unit/cli/test_artifact_verify_cmd.py
A	tests/unit/cli/test_artifact_verify_key_handling.py
M	tests/unit/cli/test_audit_cmd_paths.py
A	tests/unit/cli/test_audit_verify_active.py
M	tests/unit/cli/test_audit_verify_cards.py
A	tests/unit/cli/test_audit_verify_checkpoint_pointer.py
M	tests/unit/cli/test_audit_verify_grants.py
A	tests/unit/cli/test_audit_verify_is_read_only.py
M	tests/unit/cli/test_benchmark_cmd_paths.py
A	tests/unit/cli/test_changelog_swap.py
A	tests/unit/cli/test_cluster_govern_inventory_cmd.py
A	tests/unit/cli/test_cluster_status_cmd.py
A	tests/unit/cli/test_config_diff_cli.py
A	tests/unit/cli/test_console_legacy_code_page.py
M	tests/unit/cli/test_debug_bundle.py
A	tests/unit/cli/test_doctor_environment_type_contract.py
M	tests/unit/cli/test_eval_cmd_paths.py
A	tests/unit/cli/test_eval_reliability_alias.py
A	tests/unit/cli/test_evolve_dry_run.py
A	tests/unit/cli/test_explain_examples_width.py
M	tests/unit/cli/test_first_run_guard_capture.py
A	tests/unit/cli/test_first_run_handoff.py
M	tests/unit/cli/test_gate_cmd.py
A	tests/unit/cli/test_govern_audit_cmd.py
A	tests/unit/cli/test_govern_ingest_cmd.py
A	tests/unit/cli/test_govern_lane_cmd.py
A	tests/unit/cli/test_governance_ingest_cmd.py
A	tests/unit/cli/test_history_limit.py
A	tests/unit/cli/test_identity_attest_cmd.py
A	tests/unit/cli/test_identity_review_cmd.py
A	tests/unit/cli/test_insights_cmd.py
M	tests/unit/cli/test_integrations_list.py
A	tests/unit/cli/test_logs_tail_line_count.py
A	tests/unit/cli/test_migrate_cmd_task_liveness.py
A	tests/unit/cli/test_model_cmd.py
A	tests/unit/cli/test_nonblocking_startup.py
A	tests/unit/cli/test_plan_lifecycle_yaml_dirs.py
A	tests/unit/cli/test_plan_validate_unreadable.py
A	tests/unit/cli/test_pr_cmd_attest.py
A	tests/unit/cli/test_pr_cmd_base_rev.py
A	tests/unit/cli/test_prompts_compare_json.py
A	tests/unit/cli/test_receipt_cmd.py
A	tests/unit/cli/test_report_commits_plain_text.py
A	tests/unit/cli/test_retro_archive_path.py
M	tests/unit/cli/test_run_banner.py
M	tests/unit/cli/test_run_bootstrap_helpers.py
M	tests/unit/cli/test_run_names.py
A	tests/unit/cli/test_runs_report_since.py
M	tests/unit/cli/test_skills_package_cmd.py
A	tests/unit/cli/test_startup_banner_blockart.py
M	tests/unit/cli/test_startup_splash_regression.py
A	tests/unit/cli/test_status_text_states.py
A	tests/unit/cli/test_task_complete_cmd.py
A	tests/unit/cli/test_templates_show_raw.py
A	tests/unit/cli/test_trace_follow.py
A	tests/unit/cli/test_trace_follow_ledger_join.py
A	tests/unit/cli/test_trace_follow_slice3.py
A	tests/unit/cli/test_trust_cmd.py
A	tests/unit/cli/test_undo_cmd.py
A	tests/unit/cli/test_workflow_invalid_utf8.py
A	tests/unit/cli/test_worktree_gc_outcome.py
M	tests/unit/compliance/test_ai_bom.py
A	tests/unit/compliance/test_ai_rmf_pack.py
A	tests/unit/compliance/test_article50_pack.py
A	tests/unit/compliance/test_controls_coverage.py
A	tests/unit/compliance/test_controls_registry.py
A	tests/unit/compliance/test_cosai_map.py
A	tests/unit/compliance/test_cosai_mcp_map.py
A	tests/unit/compliance/test_decision_record.py
A	tests/unit/compliance/test_finos_aigf_mapping.py
A	tests/unit/compliance/test_iso42001_map.py
M	tests/unit/compliance/test_owasp_maps.py
A	tests/unit/compliance/test_policy_input_kinds.py
M	tests/unit/conftest.py
A	tests/unit/core/agents/test_manager_relay_spawn.py
A	tests/unit/core/agents/test_reap_merge_quality_gates.py
A	tests/unit/core/agents/test_spawn_prompt_budget.py
A	tests/unit/core/git/test_skip_worktree_claude_md_hygiene.py
A	tests/unit/core/govern/test_agent_presence.py
A	tests/unit/core/govern/test_apply.py
A	tests/unit/core/govern/test_audit_report_anchor.py
A	tests/unit/core/govern/test_audit_report_suppressed_findings.py
A	tests/unit/core/govern/test_audit_watch.py
A	tests/unit/core/govern/test_cluster_inventory.py
A	tests/unit/core/govern/test_compliance_checks.py
A	tests/unit/core/govern/test_derivation_rules.py
A	tests/unit/core/govern/test_duplication_audit.py
A	tests/unit/core/govern/test_freshness_gate.py
A	tests/unit/core/govern/test_govern_audit_targets.py
A	tests/unit/core/govern/test_identity_join.py
A	tests/unit/core/govern/test_inventory_freshness.py
A	tests/unit/core/govern/test_lane_registry.py
A	tests/unit/core/govern/test_models.py
A	tests/unit/core/govern/test_observation_envelope.py
A	tests/unit/core/govern/test_observation_store.py
A	tests/unit/core/govern/test_plan_artifact_is_applicable.py
A	tests/unit/core/govern/test_policy_layers.py
A	tests/unit/core/govern/test_probe_records.py
A	tests/unit/core/govern/test_probe_runtime.py
A	tests/unit/core/govern/test_reconcile_apply.py
A	tests/unit/core/govern/test_reconcile_diff.py
A	tests/unit/core/govern/test_reconcile_receipts.py
A	tests/unit/core/govern/test_reconcile_restore.py
A	tests/unit/core/govern/test_reconciliation_lanes.py
A	tests/unit/core/govern/test_remediation.py
A	tests/unit/core/govern/test_selector.py
A	tests/unit/core/govern/test_suppress.py
A	tests/unit/core/observability/test_trace_export_orchestrated_run.py
A	tests/unit/core/observability/test_trace_export_worker_hops.py
A	tests/unit/core/observability/test_trust_record.py
A	tests/unit/core/observability/test_trust_record_kid.py
A	tests/unit/core/payments/__init__.py
A	tests/unit/core/payments/test_adapters.py
A	tests/unit/core/payments/test_audit_events.py
A	tests/unit/core/payments/test_canonical.py
A	tests/unit/core/payments/test_cli.py
A	tests/unit/core/payments/test_enforce.py
A	tests/unit/core/payments/test_enforce_property.py
A	tests/unit/core/payments/test_mandate.py
A	tests/unit/core/payments/test_verify.py
A	tests/unit/core/quality/__init__.py
A	tests/unit/core/quality/test_gate_pipeline.py
A	tests/unit/core/replay/test_conduct_aggregate.py
A	tests/unit/core/replay/test_conduct_fold.py
A	tests/unit/core/replay/test_conduct_scope.py
A	tests/unit/core/replay/test_diagnose.py
A	tests/unit/core/replay/test_diagnose_cli.py
A	tests/unit/core/replay/test_diagnosis_receipt.py
M	tests/unit/core/replay/test_fork.py
A	tests/unit/core/replay/test_journal_event_count_cache.py
A	tests/unit/core/replay/test_journal_identity.py
A	tests/unit/core/replay/test_journal_resume.py
A	tests/unit/core/replay/test_journal_tail_repair.py
A	tests/unit/core/replay/test_journal_unauthenticated_fields.py
A	tests/unit/core/replay/test_journal_undecodable.py
A	tests/unit/core/replay/test_journal_verify_mutation_kill.py
A	tests/unit/core/replay/test_key_scheme.py
A	tests/unit/core/replay/test_plan_graph_fold.py
A	tests/unit/core/replay/test_read_paths.py
A	tests/unit/core/replay/test_rederive.py
A	tests/unit/core/replay/test_scorecard_serialization.py
A	tests/unit/core/replay/test_scorecard_validation.py
A	tests/unit/core/replay/test_trajectory_row_fidelity.py
A	tests/unit/core/routing/test_model_registry.py
A	tests/unit/core/routing/test_model_registry_dispatch_wiring.py
A	tests/unit/core/routing/test_task_tier.py
A	tests/unit/core/routing/test_task_tier_policy.py
A	tests/unit/core/security/__init__.py
A	tests/unit/core/security/engagement/__init__.py
A	tests/unit/core/security/engagement/test_scope_predicate.py
A	tests/unit/core/security/test_authzen.py
A	tests/unit/core/security/test_change_receipt.py
A	tests/unit/core/security/test_environment_digest.py
A	tests/unit/core/security/test_key_custody_boundary.py
A	tests/unit/core/security/test_session_revocation.py
M	tests/unit/core/skills/test_catalog.py
M	tests/unit/core/skills/test_catalog_enforcement.py
A	tests/unit/core/skills/test_catalog_fetcher.py
A	tests/unit/core/skills/test_catalog_fetcher_cache.py
A	tests/unit/core/skills/test_catalog_install_trust_gate.py
M	tests/unit/core/skills/test_catalog_transparency.py
M	tests/unit/core/skills/test_packaging.py
A	tests/unit/core/tasks/test_blob_artifact.py
A	tests/unit/core/tasks/test_dependency_unblock_cascade.py
A	tests/unit/core/tasks/test_finding_artifact.py
A	tests/unit/core/tasks/test_zero_yield_planning_task.py
A	tests/unit/core/test_finding_verify.py
A	tests/unit/core/test_init_redirects.py
A	tests/unit/core/test_registry_duplicate_guard.py
A	tests/unit/core_reachability_allowlist.txt
A	tests/unit/cost/test_adapter_model_call_wiring.py
A	tests/unit/cost/test_budget_halt_receipt.py
A	tests/unit/cost/test_cost_archive_without_metrics_dir.py
A	tests/unit/cost/test_cost_missing_metrics_dir.py
M	tests/unit/cost/test_cost_scheduling.py
M	tests/unit/cost/test_cost_scheduling_cli.py
M	tests/unit/cost/test_cost_tracker_paths.py
M	tests/unit/cost/test_dispatch_knob_matrix.py
A	tests/unit/cost/test_model_call_cli_no_mock.py
A	tests/unit/cost/test_model_call_durability.py
A	tests/unit/cost/test_model_call_ledger.py
A	tests/unit/cost/test_model_call_ledger_cli.py
A	tests/unit/cost/test_principal_attribution.py
A	tests/unit/datasources/__init__.py
A	tests/unit/datasources/test_canonical.py
A	tests/unit/datasources/test_cli.py
A	tests/unit/datasources/test_engine_readonly.py
A	tests/unit/datasources/test_query_driver.py
A	tests/unit/datasources/test_receipt.py
A	tests/unit/datasources/test_receipt_hashes.py
A	tests/unit/datasources/test_schema_snapshot.py
A	tests/unit/datasources/test_service.py
M	tests/unit/devops/test_trend_scan.py
M	tests/unit/doctor/test_report.py
A	tests/unit/endpoints/test_endpoints_cli.py
M	tests/unit/endpoints/test_local_fleet_example.py
M	tests/unit/errors/test_hints.py
A	tests/unit/errors/test_hints_name_real_commands.py
A	tests/unit/eval/bench/__init__.py
A	tests/unit/eval/bench/test_bench.py
A	tests/unit/eval/bench/test_bench_attestation.py
A	tests/unit/eval/bench/test_bench_ci.py
A	tests/unit/eval/bench/test_bench_cost_budget.py
A	tests/unit/eval/bench/test_bench_cost_per_verdict.py
A	tests/unit/eval/bench/test_bundle_rates.py
A	tests/unit/eval/bench/test_bundle_signature.py
A	tests/unit/eval/bench/test_gate_evasion_baseline.py
A	tests/unit/eval/bench/test_gate_evasion_suite.py
A	tests/unit/eval/bench/test_goal_drift_suite.py
A	tests/unit/eval/bench/test_harness_fingerprint.py
A	tests/unit/eval/bench/test_intent_calibration.py
A	tests/unit/eval/bench/test_leakage_suite.py
A	tests/unit/eval/bench/test_reliability.py
A	tests/unit/eval/bench/test_rotation_contamination.py
A	tests/unit/eval/bench/test_scorecard_signature.py
A	tests/unit/eval/bench/test_suite_measurement_controls.py
A	tests/unit/eval/bench/test_suite_protocol.py
A	tests/unit/eval/bench/test_tool_surface_risk_suite.py
A	tests/unit/eval/test_collusion.py
A	tests/unit/eval/test_collusion_bundle_signature.py
A	tests/unit/eval/test_collusion_edge_evidence.py
A	tests/unit/eval/test_collusion_suite_separation.py
D	tests/unit/eval/test_glitchtip_ingester.py
A	tests/unit/eval/test_incident_corpus_location.py
M	tests/unit/eval/test_incident_synthesizer.py
A	tests/unit/eval/test_model_drift.py
M	tests/unit/eval/test_pentest_scorer.py
A	tests/unit/eval/test_self_conformance_bench_suite.py
A	tests/unit/eval/test_trajectory_receipt.py
A	tests/unit/eval/test_trajectory_receipt_cli.py
A	tests/unit/eval/test_trajectory_receipt_projection.py
A	tests/unit/evidence/test_output_diff.py
A	tests/unit/evidence/test_render_receipt.py
A	tests/unit/examples/__init__.py
A	tests/unit/examples/test_file_heading_gate_demo.py
A	tests/unit/examples/test_intent_calibration_demo.py
A	tests/unit/examples/test_mcp_task_wire_demo.py
A	tests/unit/examples/test_quality_gate_seed_example.py
A	tests/unit/examples/test_render_pairs_demo.py
A	tests/unit/examples/test_snapshot_worktree_demo.py
A	tests/unit/examples/test_workflow_stop_example.py
M	tests/unit/fleet/test_aggregator.py
M	tests/unit/fleet/test_bulk.py
M	tests/unit/fleet/test_cost_rollup.py
M	tests/unit/fleet/test_directory_registry.py
M	tests/unit/fleet/test_fleet_context.py
A	tests/unit/git/test_merge_tree_probe.py
M	tests/unit/git/test_snapshot.py
A	tests/unit/git/test_worktree_copy_exclude.py
M	tests/unit/identity/spiffe/test_binding.py
M	tests/unit/identity/spiffe/test_card_field.py
M	tests/unit/identity/spiffe/test_cli.py
A	tests/unit/identity/test_access_review.py
A	tests/unit/identity/test_agent_identity_path_traversal.py
A	tests/unit/identity/test_agent_identity_record_binding.py
A	tests/unit/identity/test_agent_principal.py
A	tests/unit/identity/test_agent_registry.py
M	tests/unit/identity/test_delegation.py
A	tests/unit/identity/test_delegation_mint_hop.py
A	tests/unit/identity/test_delegation_narrowing.py
A	tests/unit/identity/test_delegation_scope_allowed_files.py
A	tests/unit/identity/test_delegation_spawn_wiring.py
A	tests/unit/identity/test_delegation_verdict.py
A	tests/unit/identity/test_export_verifier_cli.py
A	tests/unit/identity/test_grant_sweep.py
M	tests/unit/identity/test_grants.py
A	tests/unit/identity/test_grants_sweep.py
M	tests/unit/identity/test_http_signing.py
M	tests/unit/identity/test_keydir_and_delegation_cli.py
A	tests/unit/identity/test_no_duplicate_identity_basename.py
A	tests/unit/identity/test_principal_provisioning.py
M	tests/unit/interop/test_a2a_v1_cli.py
M	tests/unit/interop/test_a2a_v1_conformance.py
M	tests/unit/interop/test_a2a_v1_emit_multitenant.py
M	tests/unit/lifecycle/test_hook_filter.py
A	tests/unit/lifecycle/test_lifecycle_hooks.py
A	tests/unit/lineage/fixtures/foreign_attestation_unverifiable.json
A	tests/unit/lineage/test_activity.py
A	tests/unit/lineage/test_artifact_attempt.py
A	tests/unit/lineage/test_artifact_attempt_determinism.py
A	tests/unit/lineage/test_artifact_events.py
A	tests/unit/lineage/test_artifact_fanout_replay.py
A	tests/unit/lineage/test_artifact_health.py
A	tests/unit/lineage/test_artifact_record.py
A	tests/unit/lineage/test_artifact_uri.py
A	tests/unit/lineage/test_artifact_uri_backcompat.py
A	tests/unit/lineage/test_artifact_uri_boundaries.py
M	tests/unit/lineage/test_cli.py
A	tests/unit/lineage/test_coverage_record_anchor.py
A	tests/unit/lineage/test_dependency.py
M	tests/unit/lineage/test_entry.py
A	tests/unit/lineage/test_figure_grounding.py
A	tests/unit/lineage/test_foreign_attestation_contract.py
M	tests/unit/lineage/test_gate.py
A	tests/unit/lineage/test_identity_reuse.py
A	tests/unit/lineage/test_merge_provenance.py
A	tests/unit/lineage/test_prov_export.py
M	tests/unit/lineage/test_provenance.py
A	tests/unit/lineage/test_run_branch_provenance.py
A	tests/unit/lineage/test_run_graph.py
A	tests/unit/lineage/test_run_graph_receipt.py
A	tests/unit/lineage/test_sensitivity.py
A	tests/unit/lineage/test_sensitivity_cli.py
A	tests/unit/lineage/test_sensitivity_sources.py
R090	tests/unit/lineage/test_recorder.py -> tests/unit/lineage/test_signed_write.py
A	tests/unit/lineage/test_signed_write_golden.py
A	tests/unit/lineage/test_signer_custody.py
M	tests/unit/lineage/test_spine.py
M	tests/unit/lineage/test_spine_cli.py
M	tests/unit/lineage/test_spine_deprecations.py
M	tests/unit/lineage/test_store.py
M	tests/unit/lineage/test_tips.py
A	tests/unit/mcp/test_advertised_schema_parity.py
M	tests/unit/mcp/test_capability_card.py
M	tests/unit/mcp/test_claim_update_tools.py
M	tests/unit/mcp/test_cost_meter.py
M	tests/unit/mcp/test_lineage_resource.py
M	tests/unit/mcp/test_oauth_discovery.py
A	tests/unit/mcp/test_prompt_registration.py
M	tests/unit/mcp/test_prompts.py
A	tests/unit/mcp/test_run_progress_notifications.py
A	tests/unit/mcp/test_sdk2_legacy_tasks.py
A	tests/unit/mcp/test_skill_index_resource.py
A	tests/unit/mcp/test_structured_tool_results.py
A	tests/unit/mcp/test_tool_host_effect_descriptions.py
A	tests/unit/mcp/test_tool_surface.py
A	tests/unit/mcp/test_tool_surface_consolidation.py
M	tests/unit/mcp/test_tool_tiering.py
A	tests/unit/mcp/test_tool_timeout_enforcement.py
M	tests/unit/memory/test_compaction_tiers.py
M	tests/unit/memory/test_memory_chain.py
M	tests/unit/memory/test_memory_chain_cli.py
A	tests/unit/notifications/test_registry_provenance.py
M	tests/unit/observability/test_error_capture.py
A	tests/unit/observability/test_gate.py
A	tests/unit/observability/test_guard_registry.py
A	tests/unit/observability/test_log_search_order.py
A	tests/unit/observability/test_log_timestamps.py
A	tests/unit/observability/test_otlp_ingest_idempotence.py
A	tests/unit/observability/test_otlp_ingest_receipt.py
A	tests/unit/observability/test_prometheus_import_fallback.py
A	tests/unit/observability/test_render_trends.py
A	tests/unit/observability/test_repository_flow.py
A	tests/unit/observability/test_repository_flow_series.py
M	tests/unit/observability/test_sidechannel.py
A	tests/unit/observability/test_stagnation.py
M	tests/unit/observability/test_ticket_bundle.py
M	tests/unit/observability/test_trace_store.py
A	tests/unit/odata/__init__.py
A	tests/unit/odata/fake_service.py
A	tests/unit/odata/test_fake_service.py
A	tests/unit/odata/test_odata_poll.py
A	tests/unit/odata/test_odata_writeback.py
M	tests/unit/orchestration/test_approval_gate_dark_paths.py
A	tests/unit/orchestration/test_approval_gate_missing_worktree.py
A	tests/unit/orchestration/test_approval_gate_path_containment.py
A	tests/unit/orchestration/test_claim_journal.py
M	tests/unit/orchestration/test_commit_completion.py
M	tests/unit/orchestration/test_consensus_relay.py
M	tests/unit/orchestration/test_failure_taxonomy.py
A	tests/unit/orchestration/test_issue_claim.py
A	tests/unit/orchestration/test_mesh_coordinator.py
M	tests/unit/orchestration/test_mission_digest.py
M	tests/unit/orchestration/test_missions_projection.py
A	tests/unit/orchestration/test_orchestrator_quiescence_closed.py
M	tests/unit/orchestration/test_orchestrator_standalone_methods.py
M	tests/unit/orchestration/test_orchestrator_tick_methods.py
A	tests/unit/orchestration/test_plan_graph_digest.py
A	tests/unit/orchestration/test_plan_graph_full.py
A	tests/unit/planning/test_plan_rendering.py
A	tests/unit/plugins/__init__.py
A	tests/unit/plugins/test_background_hooks.py
M	tests/unit/preview/test_manager.py
M	tests/unit/preview/test_tunnel_bridge.py
M	tests/unit/protocols/acp/test_acp_client.py
A	tests/unit/protocols/acp/test_acp_v1_review_regressions.py
A	tests/unit/protocols/acp/test_acp_v1_runner_regressions.py
M	tests/unit/protocols/acp/test_handlers.py
A	tests/unit/protocols/acp/test_pr2_projection_load_auth.py
M	tests/unit/protocols/acp/test_schema.py
M	tests/unit/protocols/acp/test_session.py
A	tests/unit/protocols/acp/test_session_journal_symlink.py
M	tests/unit/protocols/acp/test_transport.py
A	tests/unit/protocols/mcp/test_agent_plugins_mcp_register.py
M	tests/unit/protocols/mcp/test_stateless_core.py
M	tests/unit/protocols/mcp/test_stateless_core_journal.py
M	tests/unit/protocols/mcp/test_stateless_migration.py
M	tests/unit/protocols/mcp/test_tasks_extension.py
M	tests/unit/protocols/mcp_catalog/test_fetcher.py
A	tests/unit/protocols/mcp_catalog/test_fetcher_conditional.py
A	tests/unit/protocols/mcp_catalog/test_fetcher_ssrf.py
M	tests/unit/protocols/mcp_catalog/test_service.py
A	tests/unit/protocols/volunteer/test_aggregate.py
A	tests/unit/protocols/volunteer/test_receipt.py
A	tests/unit/protocols/volunteer/test_submission.py
A	tests/unit/protocols/volunteer/test_verdict.py
M	tests/unit/quality/review_pipeline/test_ast_chunker_edges.py
A	tests/unit/quality/review_pipeline/test_contour.py
A	tests/unit/quality/review_pipeline/test_ruleset.py
M	tests/unit/quality/review_pipeline/test_runner.py
A	tests/unit/quality/review_pipeline/test_runner_ruleset.py
M	tests/unit/quality/review_pipeline/test_verdict.py
M	tests/unit/quality/test_adjudication.py
A	tests/unit/quality/test_cross_task_collusion_gate.py
A	tests/unit/quality/test_default_openrouter_models.py
A	tests/unit/quality/test_dlp_seed_cache_policy.py
M	tests/unit/quality/test_empirical_confidence.py
A	tests/unit/quality/test_finding_disposition.py
A	tests/unit/quality/test_finding_resolver.py
A	tests/unit/quality/test_gate_command_not_found.py
A	tests/unit/quality/test_review_outage_guard.py
A	tests/unit/quality/test_test_expansion_index.py
A	tests/unit/quality/test_verifier_ladder.py
A	tests/unit/review/test_annotation_anchor.py
A	tests/unit/review/test_annotation_anchor_cmd.py
M	tests/unit/review/test_review_receipt.py
A	tests/unit/review/test_review_receipt_chain.py
A	tests/unit/review/test_review_receipt_scope_binding.py
A	tests/unit/review/test_review_scope.py
M	tests/unit/review_responder/test_gh_client.py
A	tests/unit/routes/test_plans.py
M	tests/unit/routes/test_rate_limit_429_headers.py
A	tests/unit/routes/test_scim.py
A	tests/unit/routes/test_scim_write.py
A	tests/unit/routing/test_escalation_ladder.py
A	tests/unit/routing/test_escalation_ladder_patch_authorization.py
A	tests/unit/routing/test_escalation_ladder_retry.py
A	tests/unit/routing/test_outbound_coverage.py
A	tests/unit/run_actor/test_sync_bridge_reaches_actor.py
A	tests/unit/run_actor/test_terminal_guard.py
A	tests/unit/sandbox/conftest.py
M	tests/unit/sandbox/test_backend_protocol.py
M	tests/unit/sandbox/test_docker_backend_unit.py
A	tests/unit/sandbox/test_explicit_attach.py
A	tests/unit/sandbox/test_fork_race.py
A	tests/unit/sandbox/test_isolation_attestation.py
A	tests/unit/sandbox/test_leaked_lane_sweep.py
A	tests/unit/sandbox/test_libkrun_monitor.py
A	tests/unit/sandbox/test_microvm_backend.py
M	tests/unit/sandbox/test_playwright_runner.py
M	tests/unit/sandbox/test_pool_cmd.py
M	tests/unit/sandbox/test_registry.py
A	tests/unit/sandbox/test_resource_lease.py
A	tests/unit/sandbox/test_sandbox_cli.py
A	tests/unit/sandbox/test_selection_receipt.py
A	tests/unit/sandbox/test_vmmonitor_canonical.py
A	tests/unit/scripts/test_auditor_conformance_vectors.py
A	tests/unit/scripts/test_build_copr_srpm.py
M	tests/unit/scripts/test_bump_version.py
A	tests/unit/scripts/test_check_branch_ruleset_audit.py
A	tests/unit/scripts/test_check_compatibility.py
A	tests/unit/scripts/test_check_data_freshness.py
A	tests/unit/scripts/test_check_empty_test_modules.py
A	tests/unit/scripts/test_check_required_contexts.py
A	tests/unit/scripts/test_check_test_collection.py
A	tests/unit/scripts/test_check_test_count_drop.py
A	tests/unit/scripts/test_check_unreachable_controls.py
A	tests/unit/scripts/test_check_workflow_heredocs.py
A	tests/unit/scripts/test_ci_affected_set_shared.py
A	tests/unit/scripts/test_ci_establishes_origin_head.py
A	tests/unit/scripts/test_copr_build_watch.py
A	tests/unit/scripts/test_generate_earn_only_acceptance_rate.py
A	tests/unit/scripts/test_issue_shelf.py
A	tests/unit/scripts/test_plan_affected_tests.py
A	tests/unit/scripts/test_pr_label_metadata.py
A	tests/unit/scripts/test_pr_publication.py
M	tests/unit/scripts/test_pr_text_hygiene.py
A	tests/unit/scripts/test_queue_hygiene.py
A	tests/unit/scripts/test_quorum_check.py
A	tests/unit/scripts/test_quorum_request_reviews.py
A	tests/unit/scripts/test_refresh_test_shard_durations.py
D	tests/unit/scripts/test_render_sonar_tracker.py
D	tests/unit/scripts/test_review_sonar_hotspots.py
A	tests/unit/scripts/test_roster_terms.py
A	tests/unit/scripts/test_rotate_release_notes.py
A	tests/unit/scripts/test_rpm_install_smoke.py
A	tests/unit/scripts/test_run_file_process_cleanup.py
A	tests/unit/scripts/test_run_tests_affected_base_pinned.py
A	tests/unit/scripts/test_run_tests_affected_gate.py
A	tests/unit/scripts/test_run_tests_crash_reporting.py
A	tests/unit/scripts/test_run_tests_empty_affected_report.py
M	tests/unit/scripts/test_run_tests_sharding.py
A	tests/unit/scripts/test_run_tests_zero_test_outcomes.py
A	tests/unit/scripts/test_toggle_branch_protection_audit_marker.py
A	tests/unit/scripts/test_verify_carry_head.py
M	tests/unit/sdd/test_validator.py
A	tests/unit/security/fixtures/compliance_policy_catalogue.json
A	tests/unit/security/test_agent_manifest_export.py
A	tests/unit/security/test_approval_decision_records.py
A	tests/unit/security/test_audit_embedded_anchor.py
A	tests/unit/security/test_audit_pack_hmac_tail_digest.py
A	tests/unit/security/test_audit_pack_mutation_kill.py
A	tests/unit/security/test_audit_pack_staged_write.py
A	tests/unit/security/test_audit_pack_tail_digest.py
A	tests/unit/security/test_audit_segment_freshness.py
A	tests/unit/security/test_auto_approve_control_plane_writes.py
A	tests/unit/security/test_bridge_decision_exclusivity.py
A	tests/unit/security/test_capability_delta.py
A	tests/unit/security/test_capability_delta_recording.py
A	tests/unit/security/test_compliance_policies_mutation_kill.py
A	tests/unit/security/test_core_vendor_sdk_imports.py
A	tests/unit/security/test_eddsa_agent_identity_jwt.py
A	tests/unit/security/test_evidenced_posture.py
A	tests/unit/security/test_external_secret_store_backend.py
A	tests/unit/security/test_filelock_posix_regression.py
A	tests/unit/security/test_governance_coverage.py
A	tests/unit/security/test_governance_receipt_verdict.py
A	tests/unit/security/test_grant_precondition_redecision.py
A	tests/unit/security/test_identity_spawn_anchor.py
A	tests/unit/security/test_intent_authorization_experiment.py
A	tests/unit/security/test_jwt_algorithm_is_honoured.py
A	tests/unit/security/test_key_derivation.py
R081	tests/security/test_lineage_adversarial.py -> tests/unit/security/test_lineage_adversarial.py
A	tests/unit/security/test_lineage_toolcall_gate.py
A	tests/unit/security/test_luhn_shared.py
A	tests/unit/security/test_mcp_capability_drift.py
A	tests/unit/security/test_mcp_path_and_artifact_identity.py
A	tests/unit/security/test_merge_file_scope_gate.py
A	tests/unit/security/test_native_toolcall_evidence.py
A	tests/unit/security/test_pii_placeholder_value_scope.py
A	tests/unit/security/test_policy_engine_mutation_kill.py
A	tests/unit/security/test_receipt_chain_head_atomicity.py
A	tests/unit/security/test_redactor_home_collapse.py
A	tests/unit/security/test_result_receipt_bundle.py
A	tests/unit/security/test_revocation_propagation.py
A	tests/unit/security/test_run_attestation_receipt.py
A	tests/unit/security/test_run_closure.py
A	tests/unit/security/test_secret_rotation_pipeline.py
A	tests/unit/security/test_secret_store_registry.py
A	tests/unit/security/test_surface_grant_delta.py
A	tests/unit/security/test_tenanting_containment.py
A	tests/unit/security/test_tenanting_validation.py
A	tests/unit/security/test_token_binding.py
A	tests/unit/security/test_toolcall_effect_verifier.py
A	tests/unit/security/test_toolcall_identity.py
A	tests/unit/security/test_toolcall_interlock.py
A	tests/unit/security/test_toolcall_interlock_benchmark.py
M	tests/unit/security/test_url_allowlist.py
A	tests/unit/skills/test_agent_plugins_install.py
M	tests/unit/skills/test_helpfulness.py
M	tests/unit/skills/test_injector_activation_log.py
M	tests/unit/skills/test_lifecycle_install.py
M	tests/unit/skills/test_lint.py
M	tests/unit/skills/test_loader.py
A	tests/unit/skills/test_loader_docs.py
A	tests/unit/skills/test_loader_quarantine.py
A	tests/unit/skills/test_path_containment_sites.py
A	tests/unit/skills/test_plugin_cross_source_collision.py
A	tests/unit/skills/test_plugin_install_provenance.py
M	tests/unit/skills/test_plugin_source.py
A	tests/unit/skills/test_selection_rules.py
A	tests/unit/skills/test_skill_name_containment.py
M	tests/unit/storage/test_sink_protocol.py
A	tests/unit/storage/test_soc2_evidence_export.py
M	tests/unit/substrate/test_desktop_register_cmd.py
M	tests/unit/substrate/test_host_registry.py
D	tests/unit/sweep/conftest.py
D	tests/unit/sweep/fixtures/issues_search.json
D	tests/unit/sweep/fixtures/issues_search_widen.json
D	tests/unit/sweep/fixtures/sonar_sarif_hotspots.json
D	tests/unit/sweep/test_doctor_sonar_sweep_cli.py
D	tests/unit/sweep/test_sonar_findings.py
D	tests/unit/sweep/test_sonar_sarif.py
A	tests/unit/tasks/data/figure_tokenizer_vectors.json
A	tests/unit/tasks/test_artifact_completion.py
A	tests/unit/tasks/test_artifact_contract.py
A	tests/unit/tasks/test_artifact_declared_criteria.py
A	tests/unit/tasks/test_artifact_spec_declaration.py
M	tests/unit/tasks/test_auto_spawn_guard.py
M	tests/unit/tasks/test_backlog_parser_dag.py
M	tests/unit/tasks/test_claim_conflict_retry.py
A	tests/unit/tasks/test_completion_record.py
A	tests/unit/tasks/test_decomposition_guard.py
A	tests/unit/tasks/test_failed_dependency_propagation.py
A	tests/unit/tasks/test_figure_tokenizer.py
M	tests/unit/tasks/test_lifecycle_fsm.py
M	tests/unit/tasks/test_lifecycle_helpers.py
M	tests/unit/tasks/test_models_serialization.py
A	tests/unit/tasks/test_quarantined_task_skip.py
A	tests/unit/tasks/test_report_bundle.py
A	tests/unit/tasks/test_stop_req_lifecycle.py
A	tests/unit/tasks/test_stop_req_store.py
A	tests/unit/tasks/test_store_claim.py
A	tests/unit/tasks/test_stranded_task_sse_publication.py
A	tests/unit/tasks/test_task_lifecycle.py
A	tests/unit/tenant_scope/__init__.py
A	tests/unit/tenant_scope/conftest.py
A	tests/unit/tenant_scope/test_bare_task_claim.py
A	tests/unit/tenant_scope/test_fixture_releases_its_app.py
A	tests/unit/tenant_scope/test_principal_tenant_gate.py
A	tests/unit/tenant_scope/test_scoped_cost.py
A	tests/unit/tenant_scope/test_scoped_reads_and_batch.py
A	tests/unit/tenant_scope/test_tenant_error_responses.py
A	tests/unit/tenant_scope/test_tenant_selection.py
A	tests/unit/test_a2a_agntcy_ads.py
A	tests/unit/test_a2a_auth_attempt_limits.py
A	tests/unit/test_a2a_capability_card_route.py
A	tests/unit/test_a2a_cli.py
A	tests/unit/test_a2a_jsonrpc_protocol.py
A	tests/unit/test_a2a_jsonrpc_route.py
A	tests/unit/test_a2a_jsonrpc_states.py
A	tests/unit/test_a2a_persistence.py
A	tests/unit/test_a2a_publish.py
A	tests/unit/test_a2a_receipt.py
A	tests/unit/test_a2a_receipt_caller.py
A	tests/unit/test_a2a_route_receipt.py
A	tests/unit/test_a2a_server_auth.py
A	tests/unit/test_a2a_v1_wire.py
A	tests/unit/test_absence_verified_signal.py
A	tests/unit/test_acceptance_evidence.py
A	tests/unit/test_access_log_labels.py
M	tests/unit/test_action_cache.py
A	tests/unit/test_actionlint_action_upgrade_yaml.py
M	tests/unit/test_activity_boundary.py
M	tests/unit/test_activity_cmd.py
M	tests/unit/test_activity_data_ops.py
M	tests/unit/test_activity_modalities.py
D	tests/unit/test_activity_summary.py
D	tests/unit/test_activity_summary_poller.py
D	tests/unit/test_activity_tracker.py
A	tests/unit/test_adapter_admission.py
M	tests/unit/test_adapter_agy.py
M	tests/unit/test_adapter_aider.py
M	tests/unit/test_adapter_amp.py
M	tests/unit/test_adapter_auggie.py
M	tests/unit/test_adapter_canary.py
M	tests/unit/test_adapter_claude.py
M	tests/unit/test_adapter_cline.py
M	tests/unit/test_adapter_clm.py
M	tests/unit/test_adapter_codex.py
M	tests/unit/test_adapter_conformance.py
M	tests/unit/test_adapter_consistency.py
M	tests/unit/test_adapter_contract.py
M	tests/unit/test_adapter_contract_check.py
A	tests/unit/test_adapter_contract_drift_workflow_yaml.py
M	tests/unit/test_adapter_cursor.py
A	tests/unit/test_adapter_fatal_message.py
A	tests/unit/test_adapter_garak.py
M	tests/unit/test_adapter_gemini.py
M	tests/unit/test_adapter_generic.py
A	tests/unit/test_adapter_goose.py
M	tests/unit/test_adapter_gptme.py
M	tests/unit/test_adapter_hermes.py
M	tests/unit/test_adapter_iac.py
M	tests/unit/test_adapter_inference.py
A	tests/unit/test_adapter_inference_unregistered_fallback.py
A	tests/unit/test_adapter_kilo.py
M	tests/unit/test_adapter_kimi.py
M	tests/unit/test_adapter_kiro.py
M	tests/unit/test_adapter_letta_code.py
M	tests/unit/test_adapter_manager.py
M	tests/unit/test_adapter_mistral.py
A	tests/unit/test_adapter_model_default.py
A	tests/unit/test_adapter_muse.py
M	tests/unit/test_adapter_non_claude.py
M	tests/unit/test_adapter_ollama.py
A	tests/unit/test_adapter_openclaw.py
M	tests/unit/test_adapter_opencode.py
M	tests/unit/test_adapter_pi.py
M	tests/unit/test_adapter_plugin_sdk.py
A	tests/unit/test_adapter_plugin_template.py
M	tests/unit/test_adapter_q_dev.py
M	tests/unit/test_adapter_qwen.py
M	tests/unit/test_adapter_security_floor.py
A	tests/unit/test_adapter_selection_allowlists.py
M	tests/unit/test_adapter_timeouts.py
A	tests/unit/test_adapter_verification_data_in_wheel.py
A	tests/unit/test_adapters_invoke.py
A	tests/unit/test_administrative_runs.py
M	tests/unit/test_admission.py
A	tests/unit/test_admission_check_cmd.py
A	tests/unit/test_admission_hardening.py
A	tests/unit/test_adopt_cmd.py
A	tests/unit/test_adopters_page.py
M	tests/unit/test_agency_loader.py
M	tests/unit/test_agency_provider.py
M	tests/unit/test_agent_card_keystore.py
M	tests/unit/test_agent_card_signer.py
A	tests/unit/test_agent_card_utf16_vector.py
A	tests/unit/test_agent_catalog_provenance.py
M	tests/unit/test_agent_checkpoint.py
M	tests/unit/test_agent_discovery.py
A	tests/unit/test_agent_discovery_registry.py
M	tests/unit/test_agent_identity.py
M	tests/unit/test_agent_identity_card.py
M	tests/unit/test_agent_identity_jwt.py
M	tests/unit/test_agent_identity_v1_migration.py
M	tests/unit/test_agent_lifecycle.py
A	tests/unit/test_agent_lifecycle_satisfied_base.py
A	tests/unit/test_agent_liveness_tuning_is_configurable.py
A	tests/unit/test_agent_log_layout_resolution.py
A	tests/unit/test_agent_manifest_bot_hold.py
A	tests/unit/test_agent_manifest_spawn_export.py
M	tests/unit/test_agent_mutation_gate.py
A	tests/unit/test_agent_task_credential.py
A	tests/unit/test_agent_template_server_urls.py
A	tests/unit/test_agent_worktree_git.py
A	tests/unit/test_agents_cmd_match.py
A	tests/unit/test_agents_discover_harness_flag.py
M	tests/unit/test_agents_md_cmd.py
A	tests/unit/test_agents_md_default_branch_4578.py
A	tests/unit/test_agents_md_default_branch_on_queue_ref.py
M	tests/unit/test_agents_md_generator.py
A	tests/unit/test_agents_md_mirror_guards.py
M	tests/unit/test_aggregator.py
A	tests/unit/test_anchored_read.py
A	tests/unit/test_anchored_write.py
M	tests/unit/test_api_compat_checker.py
M	tests/unit/test_api_v1_routing.py
D	tests/unit/test_api_warmup.py
M	tests/unit/test_app_factory_isolation.py
M	tests/unit/test_approval.py
A	tests/unit/test_approval_argument_retention.py
M	tests/unit/test_approval_cli.py
M	tests/unit/test_approval_gate_classifier_wiring.py
A	tests/unit/test_approval_gate_dispatch_wiring.py
A	tests/unit/test_approval_gate_janitor_polarity.py
M	tests/unit/test_approval_gate_outer_fail_closed.py
A	tests/unit/test_approval_gate_refusal_recording.py
A	tests/unit/test_approval_gate_taint_wiring.py
M	tests/unit/test_approval_gates.py
M	tests/unit/test_approval_hook.py
A	tests/unit/test_approval_panel_message.py
M	tests/unit/test_approval_queue.py
A	tests/unit/test_approval_queue_audit.py
A	tests/unit/test_approval_queue_cross_process.py
A	tests/unit/test_area_steward_workflow_yaml.py
A	tests/unit/test_artefact_stall_clock_fanout.py
A	tests/unit/test_artifact_cli_route_parity.py
M	tests/unit/test_artifacts_cmd.py
M	tests/unit/test_ast_symbol_graph.py
M	tests/unit/test_atomic_write.py
A	tests/unit/test_atomic_writers_are_centralised.py
A	tests/unit/test_attachment_spawn_wiring.py
M	tests/unit/test_audit.py
M	tests/unit/test_audit_adversarial.py
A	tests/unit/test_audit_append_hotpath.py
A	tests/unit/test_audit_chain_capability_profile.py
A	tests/unit/test_audit_chain_crossprocess.py
A	tests/unit/test_audit_chain_crossprocess_axes.py
A	tests/unit/test_audit_chain_migration.py
M	tests/unit/test_audit_chain_process_reap.py
A	tests/unit/test_audit_chain_stall_verdict.py
A	tests/unit/test_audit_chain_verifier_tier.py
M	tests/unit/test_audit_export.py
M	tests/unit/test_audit_integrity.py
A	tests/unit/test_audit_log_chain_verifier_invariants.py
M	tests/unit/test_audit_multitenant.py
M	tests/unit/test_audit_query_archived_segments.py
M	tests/unit/test_audit_receipt.py
M	tests/unit/test_audit_receipt_cmd.py
A	tests/unit/test_audit_receipt_conformance.py
A	tests/unit/test_audit_receipt_format_vectors.py
A	tests/unit/test_audit_receipt_verifier.py
A	tests/unit/test_audit_tear_detection.py
A	tests/unit/test_audit_tile_verification.py
A	tests/unit/test_audit_verify_receipt_cmd.py
A	tests/unit/test_audit_verify_summary_panel.py
A	tests/unit/test_auditor_fixture_spellcheck_scope.py
M	tests/unit/test_auth.py
A	tests/unit/test_auth_attempt_limits.py
A	tests/unit/test_auth_cmd_status_logout.py
M	tests/unit/test_auth_middleware.py
A	tests/unit/test_auth_middleware_agent_route_permissions.py
A	tests/unit/test_auth_middleware_claim_next_scope.py
A	tests/unit/test_auth_middleware_cluster_secret_route_permissions.py
M	tests/unit/test_auth_middleware_defaults.py
A	tests/unit/test_auth_middleware_empty_task_scope.py
A	tests/unit/test_auth_middleware_identity_record_binding.py
A	tests/unit/test_auth_middleware_log_sanitization.py
A	tests/unit/test_auth_middleware_task_scope_indirect.py
A	tests/unit/test_auth_middleware_task_scope_routes.py
A	tests/unit/test_auth_middleware_versioned_mirror_permissions.py
M	tests/unit/test_auth_rate_limiter.py
A	tests/unit/test_authority_envelope_producer.py
A	tests/unit/test_authority_envelope_verifier.py
M	tests/unit/test_auto_approve.py
M	tests/unit/test_auto_commit_on_complete.py
D	tests/unit/test_auto_distillation.py
A	tests/unit/test_auto_release_tagging.py
M	tests/unit/test_auto_release_workflow_yaml.py
M	tests/unit/test_autoheal_workflow_yaml.py
A	tests/unit/test_automation_bridge.py
A	tests/unit/test_automation_bridge_route.py
A	tests/unit/test_automation_platforms.py
M	tests/unit/test_autosync_drift_workflows_yaml.py
M	tests/unit/test_away_summary.py
M	tests/unit/test_badge.py
A	tests/unit/test_batch_agent_reap.py
A	tests/unit/test_batch_agent_reap_worktree.py
A	tests/unit/test_batch_agent_unchanged.py
M	tests/unit/test_batch_api.py
M	tests/unit/test_batch_execution_mode.py
A	tests/unit/test_batch_ledger.py
A	tests/unit/test_batch_receipt.py
A	tests/unit/test_behavior_probe_gate.py
A	tests/unit/test_bench_abstention_scoring.py
A	tests/unit/test_bench_audit_chain.py
A	tests/unit/test_bench_ev_brier_scoring.py
A	tests/unit/test_bench_receipt_refusal.py
A	tests/unit/test_bench_results_survive_a_crash.py
M	tests/unit/test_benchmark_charts.py
M	tests/unit/test_benchmark_public_site.py
D	tests/unit/test_bernstein_ci_fix_workflow_yaml.py
M	tests/unit/test_bernstein_pr_review_workflow_yaml.py
A	tests/unit/test_blast_radius_run_gate.py
A	tests/unit/test_blocking_ask.py
M	tests/unit/test_bootstrap.py
A	tests/unit/test_bot_pull_request_tokens_yaml.py
A	tests/unit/test_bounded_waits_use_monotonic.py
M	tests/unit/test_branch_protection_audit_workflow_yaml.py
A	tests/unit/test_brand_assets.py
A	tests/unit/test_browser_activity_cmd.py
A	tests/unit/test_browser_check.py
A	tests/unit/test_browser_driver.py
A	tests/unit/test_browser_driver_conformance.py
M	tests/unit/test_browser_rendering.py
A	tests/unit/test_browser_worker.py
M	tests/unit/test_budget_countdown_formatter.py
M	tests/unit/test_budget_killswitch.py
A	tests/unit/test_budget_violation_tick_wiring.py
A	tests/unit/test_bulletin_age_bounding.py
A	tests/unit/test_cache_recall_report.py
M	tests/unit/test_cache_token_tracker.py
M	tests/unit/test_caching_adapter.py
M	tests/unit/test_calibration.py
M	tests/unit/test_canary.py
A	tests/unit/test_canary_proposal_run_link.py
A	tests/unit/test_canary_propose_branch.py
M	tests/unit/test_canary_real_run.py
A	tests/unit/test_cancel_stop_mode_route.py
A	tests/unit/test_canonicalize_jcs_key_order.py
A	tests/unit/test_canonicalize_jcs_numbers.py
A	tests/unit/test_capability_contract_doc.py
A	tests/unit/test_capability_contract_doc_drift.py
M	tests/unit/test_capability_matrix.py
A	tests/unit/test_capability_surfaces.py
A	tests/unit/test_capability_token_audit_anchor.py
A	tests/unit/test_capability_tokens.py
M	tests/unit/test_capacity_wake.py
A	tests/unit/test_carry_analysis_coverage_workflow_yaml.py
A	tests/unit/test_carry_workflow_yaml.py
A	tests/unit/test_cas_gc.py
M	tests/unit/test_cas_store.py
D	tests/unit/test_cascading_token_counter.py
A	tests/unit/test_cast_alias_form.py
A	tests/unit/test_catalog_cache_persistence.py
A	tests/unit/test_catalog_configured_entries.py
M	tests/unit/test_catalog_discover.py
A	tests/unit/test_catalog_skills_and_agents_bridge.py
A	tests/unit/test_catalog_source_spec.py
A	tests/unit/test_chain_checkpoint.py
A	tests/unit/test_chain_checkpoint_pointer.py
M	tests/unit/test_chaos.py
A	tests/unit/test_chaos_doc_code_pointers.py
A	tests/unit/test_check_bom.py
A	tests/unit/test_check_docs_requirements_pins.py
A	tests/unit/test_check_docs_requirements_staleness.py
M	tests/unit/test_check_runs.py
A	tests/unit/test_checkpoint_anchor.py
A	tests/unit/test_checkpoint_observations.py
M	tests/unit/test_checkpoint_retry.py
M	tests/unit/test_checkpoint_retry_wiring.py
A	tests/unit/test_checkpoint_witness.py
M	tests/unit/test_ci_close_issues_workflow_yaml.py
M	tests/unit/test_ci_coverage_workflow_yaml.py
A	tests/unit/test_ci_docs_only_guard_yaml.py
M	tests/unit/test_ci_fix.py
A	tests/unit/test_ci_gate_evasion_workflow_yaml.py
A	tests/unit/test_ci_gate_stub_workflow_yaml.py
A	tests/unit/test_ci_post_merge_cadence_workflow_yaml.py
A	tests/unit/test_ci_proto_drift.py
A	tests/unit/test_ci_shard_fanout_yaml.py
M	tests/unit/test_ci_weekly_digest.py
A	tests/unit/test_ci_weekly_digest_workflow_yaml.py
A	tests/unit/test_cifuzz_weekly_workflow_yaml.py
M	tests/unit/test_circuit_breaker.py
A	tests/unit/test_claim_admission_controller.py
A	tests/unit/test_claim_admission_routes.py
M	tests/unit/test_claim_dependency_property.py
A	tests/unit/test_claude_hook_url_uses_run_port.py
A	tests/unit/test_cleanup_keeps_evidence.py
A	tests/unit/test_clearance_gate_hardening.py
A	tests/unit/test_cli_adapter_usage.py
M	tests/unit/test_cli_cache_cmd.py
A	tests/unit/test_cli_command_registration.py
M	tests/unit/test_cli_decomposition.py
M	tests/unit/test_cli_demo.py
M	tests/unit/test_cli_errors.py
M	tests/unit/test_cli_run_params.py
A	tests/unit/test_cli_server_route_parity.py
A	tests/unit/test_cli_server_url.py
M	tests/unit/test_cli_stop.py
M	tests/unit/test_cloud_cmd.py
D	tests/unit/test_cloud_cost_export.py
D	tests/unit/test_cloudflare_agents_adapter.py
D	tests/unit/test_cloudflare_sandbox.py
A	tests/unit/test_cluster_claims_surface.py
A	tests/unit/test_cluster_concurrent_registration.py
A	tests/unit/test_cluster_health_batch.py
A	tests/unit/test_cluster_heartbeat_health.py
A	tests/unit/test_cluster_mutation_durability.py
A	tests/unit/test_cluster_node_task_recovery.py
A	tests/unit/test_cluster_registry_sqlite.py
A	tests/unit/test_cluster_sqlite_migration.py
A	tests/unit/test_cluster_tunnel_e2e_workflow_yaml.py
A	tests/unit/test_cluster_upgrade_durability.py
A	tests/unit/test_cluster_worker_join_auth.py
A	tests/unit/test_co_change_neighbours.py
A	tests/unit/test_codeql_sanitizer_model.py
A	tests/unit/test_codeql_workflow_yaml.py
M	tests/unit/test_codex_cloudflare.py
A	tests/unit/test_codex_worktree_gitdir_writable.py
A	tests/unit/test_collapse_duplicate_commands.py
A	tests/unit/test_command_deadlines.py
M	tests/unit/test_command_hook_fixture_harness.py
M	tests/unit/test_command_hook_harness.py
A	tests/unit/test_commit_identity_workflow_yaml.py
M	tests/unit/test_commit_stats.py
M	tests/unit/test_compaction_cmd.py
M	tests/unit/test_compaction_receipt.py
M	tests/unit/test_comparative_benchmark.py
M	tests/unit/test_compare_cmd.py
A	tests/unit/test_completion_absence_coverage.py
M	tests/unit/test_completion_contract_api.py
M	tests/unit/test_completion_template_include.py
M	tests/unit/test_complexity_advisor.py
A	tests/unit/test_compliance_assertion_classes.py
A	tests/unit/test_compliance_coverage.py
A	tests/unit/test_compliance_module_reachability.py
A	tests/unit/test_compliance_oscal.py
M	tests/unit/test_computer_use_lineage.py
A	tests/unit/test_config_explain_cmd.py
M	tests/unit/test_config_fuzz.py
A	tests/unit/test_config_layer_validation.py
M	tests/unit/test_config_path_cmd.py
M	tests/unit/test_conflict_resolution.py
M	tests/unit/test_conformance_windows_projection.py
A	tests/unit/test_conftest_markers_are_registered.py
A	tests/unit/test_constraint_manifest.py
M	tests/unit/test_context_capsule.py
M	tests/unit/test_context_cmd.py
M	tests/unit/test_context_compression.py
A	tests/unit/test_context_extractors.py
A	tests/unit/test_context_files_attachment.py
A	tests/unit/test_context_manifest.py
A	tests/unit/test_context_policy.py
A	tests/unit/test_context_segment_prompt_cmd.py
A	tests/unit/test_context_staleness.py
A	tests/unit/test_context_staleness_workflow_yaml.py
M	tests/unit/test_context_tokens.py
M	tests/unit/test_contextual_help.py
M	tests/unit/test_contract_drift_autofix_workflow_yaml.py
A	tests/unit/test_contributor_recognition.py
A	tests/unit/test_controller_state_persistence.py
A	tests/unit/test_convergence_guard_idle_floor.py
A	tests/unit/test_convergence_guard_sample_floor.py
M	tests/unit/test_coordination.py
A	tests/unit/test_core_canonicalization.py
A	tests/unit/test_core_has_no_directory_vendor_sdk.py
A	tests/unit/test_core_reachability.py
A	tests/unit/test_correction_miner.py
A	tests/unit/test_cost_anomaly_lifecycle_regressions.py
A	tests/unit/test_cost_anomaly_wiring.py
M	tests/unit/test_cost_comparison.py
M	tests/unit/test_cost_engine.py
M	tests/unit/test_cost_envelope.py
M	tests/unit/test_cost_estimation.py
M	tests/unit/test_cost_history.py
M	tests/unit/test_cost_price_model_usage.py
M	tests/unit/test_cost_tracker.py
M	tests/unit/test_council_runner.py
M	tests/unit/test_coverage_ratchet.py
A	tests/unit/test_coverage_ratchet_workflow_yaml.py
M	tests/unit/test_coverage_thresholds.py
M	tests/unit/test_crash_recovery.py
A	tests/unit/test_create_pull_request_action_upgrade_yaml.py
M	tests/unit/test_creative_pipeline.py
A	tests/unit/test_crew_ingest.py
M	tests/unit/test_cross_model_verifier.py
M	tests/unit/test_cross_platform_ci.py
M	tests/unit/test_cross_tenant_isolation.py
M	tests/unit/test_custom_metrics.py
D	tests/unit/test_d1_analytics.py
A	tests/unit/test_daemon_default_command.py
M	tests/unit/test_dashboard.py
A	tests/unit/test_dashboard_activity_no_reprint.py
A	tests/unit/test_dashboard_approval_panel.py
A	tests/unit/test_dashboard_auth_guard.py
A	tests/unit/test_dashboard_capacity_denominator.py
A	tests/unit/test_dashboard_cluster_view.py
D	tests/unit/test_dashboard_external_scripts.py
A	tests/unit/test_dashboard_model_label.py
A	tests/unit/test_dashboard_poll_during_teardown.py
A	tests/unit/test_dashboard_poll_lifecycle.py
D	tests/unit/test_dashboard_responsive.py
A	tests/unit/test_dashboard_server_resolution.py
M	tests/unit/test_debug_bundle.py
M	tests/unit/test_decision_graph.py
A	tests/unit/test_decision_records.py
A	tests/unit/test_decomposition_emitter.py
A	tests/unit/test_decomposition_proposal_schema.py
A	tests/unit/test_deep_research_source_manifest.py
A	tests/unit/test_delegation_verify_token_cmd.py
A	tests/unit/test_demo_compose.py
A	tests/unit/test_demo_edge_csp.py
A	tests/unit/test_demo_receipt_fixture.py
A	tests/unit/test_demo_supervisor.py
A	tests/unit/test_demo_update_script.py
M	tests/unit/test_dep_audit_gate.py
D	tests/unit/test_dep_resolver.py
M	tests/unit/test_dep_validator.py
A	tests/unit/test_dependabot_auto_merge_workflow_yaml.py
M	tests/unit/test_dependency_graph.py
M	tests/unit/test_dependency_scan.py
A	tests/unit/test_desktop_sandbox_driver.py
A	tests/unit/test_detached_run_visibility.py
A	tests/unit/test_development_container_health.py
A	tests/unit/test_diagnose_signals.py
M	tests/unit/test_diff_enhanced.py
M	tests/unit/test_diff_folding.py
A	tests/unit/test_diff_paths.py
M	tests/unit/test_diff_render.py
A	tests/unit/test_diff_text_ignores_attributes.py
M	tests/unit/test_direct_channels.py
A	tests/unit/test_directory_bridge.py
A	tests/unit/test_directory_registry.py
M	tests/unit/test_disk_retention.py
M	tests/unit/test_distribution_manifests.py
M	tests/unit/test_dlp_scanner.py
M	tests/unit/test_dlq_retry_integration.py
A	tests/unit/test_dns_guard.py
A	tests/unit/test_docs_capability_reachability.py
A	tests/unit/test_docs_dependency_group.py
A	tests/unit/test_docs_drift_deleted_sources.py
A	tests/unit/test_docs_drift_workflow_yaml.py
A	tests/unit/test_docs_examples_links.py
A	tests/unit/test_docs_mkdocs_site_url.py
A	tests/unit/test_docs_mkdocs_social_cards_offline.py
A	tests/unit/test_docs_observability_snapshot_workflow_yaml.py
A	tests/unit/test_docs_prose_cli_drift.py
M	tests/unit/test_docs_url_hygiene.py
M	tests/unit/test_doctor.py
A	tests/unit/test_doctor_audit_lock_checks.py
A	tests/unit/test_doctor_leaked_lanes.py
A	tests/unit/test_doctor_otel_export.py
A	tests/unit/test_doctor_pr5_fixes.py
A	tests/unit/test_doctor_secrets_single_row.py
A	tests/unit/test_doctor_unattended_parity.py
M	tests/unit/test_drain.py
M	tests/unit/test_drain_merge.py
M	tests/unit/test_dry_run.py
M	tests/unit/test_dry_run_cmd.py
A	tests/unit/test_dry_run_seed_preview.py
M	tests/unit/test_dual_approval.py
M	tests/unit/test_duration_predictor.py
A	tests/unit/test_engagement_library.py
A	tests/unit/test_engagement_mandate.py
M	tests/unit/test_env_isolation.py
A	tests/unit/test_env_template_tracked.py
M	tests/unit/test_escalation_receipt.py
A	tests/unit/test_eval_clean_run.py
A	tests/unit/test_eval_clean_run_equivalence.py
A	tests/unit/test_eval_clean_run_wiring.py
A	tests/unit/test_eval_confidence_sequence.py
M	tests/unit/test_eval_gate_cli.py
M	tests/unit/test_eval_gate_receipt.py
M	tests/unit/test_eval_judge.py
A	tests/unit/test_eval_judge_wrapper.py
M	tests/unit/test_eval_smoke_fixtures.py
A	tests/unit/test_eval_weekly_workflow_yaml.py
M	tests/unit/test_event_journal.py
M	tests/unit/test_events_feed.py
M	tests/unit/test_events_receipts.py
M	tests/unit/test_events_state_isolation.py
M	tests/unit/test_events_triggers.py
A	tests/unit/test_events_verify_cmd.py
M	tests/unit/test_events_webhook_template.py
A	tests/unit/test_evidence_envelope_format_vectors.py
M	tests/unit/test_evidence_pack.py
M	tests/unit/test_evolution.py
A	tests/unit/test_evolution_admission.py
A	tests/unit/test_evolution_applicator_admission.py
A	tests/unit/test_evolution_breaker_partial_apply.py
A	tests/unit/test_evolution_change_contract_replay.py
R100	tests/test_evolution_e2e.py -> tests/unit/test_evolution_e2e.py
M	tests/unit/test_evolution_governance_integration.py
M	tests/unit/test_evolution_integration.py
M	tests/unit/test_evolution_loop.py
A	tests/unit/test_evolution_rollback_durable.py
A	tests/unit/test_evolution_sandbox_env.py
A	tests/unit/test_evolution_types_contract.py
A	tests/unit/test_evolution_upgrade_executor_admission.py
M	tests/unit/test_evolve_report.py
A	tests/unit/test_example_quality_gate_plugin.py
A	tests/unit/test_exec_restart_refuses_inside_pytest.py
A	tests/unit/test_executor_admission_policy.py
A	tests/unit/test_external_policy_audit_chain.py
M	tests/unit/test_external_policy_hook.py
M	tests/unit/test_failure_reduction.py
M	tests/unit/test_fair_scheduler.py
M	tests/unit/test_fair_scheduling.py
M	tests/unit/test_fast_path.py
A	tests/unit/test_feature_matrix_drift.py
M	tests/unit/test_file_discovery.py
M	tests/unit/test_file_health.py
M	tests/unit/test_file_locks.py
M	tests/unit/test_file_overlap.py
M	tests/unit/test_fingerprint.py
A	tests/unit/test_first_run_keybinding_overrides.py
A	tests/unit/test_first_spawn_wait_narration.py
M	tests/unit/test_flaky_detector.py
M	tests/unit/test_fleet_route.py
A	tests/unit/test_fold_benchmark_subcommands.py
A	tests/unit/test_fold_subcommands.py
M	tests/unit/test_formal_verification.py
M	tests/unit/test_format_release_notes_utm.py
A	tests/unit/test_gate_env.py
A	tests/unit/test_gate_inconclusive.py
M	tests/unit/test_gate_negative.py
M	tests/unit/test_gate_plugins.py
A	tests/unit/test_gate_repair.py
M	tests/unit/test_gate_runner.py
A	tests/unit/test_gate_scope_preservation.py
A	tests/unit/test_gen_agents_md_split.py
A	tests/unit/test_gen_agents_md_supersession.py
M	tests/unit/test_generic_webhook.py
M	tests/unit/test_git_basic.py
M	tests/unit/test_git_context.py
M	tests/unit/test_git_hygiene.py
M	tests/unit/test_git_ops.py
M	tests/unit/test_git_pr.py
M	tests/unit/test_github.py
M	tests/unit/test_github_app.py
M	tests/unit/test_github_app_v2.py
A	tests/unit/test_github_push_trigger_governance.py
M	tests/unit/test_gitignore_packaging_guard.py
M	tests/unit/test_gitlab_mapper.py
M	tests/unit/test_gitlab_property.py
M	tests/unit/test_gitlab_slash_commands.py
D	tests/unit/test_gitlab_trigger.py
A	tests/unit/test_gitlab_trigger_governance.py
A	tests/unit/test_glob_subsumption.py
M	tests/unit/test_golden_suite.py
A	tests/unit/test_govern_audit_suppress.py
A	tests/unit/test_govern_cmd.py
A	tests/unit/test_govern_discover.py
A	tests/unit/test_govern_findings.py
A	tests/unit/test_govern_inventory_cmd.py
A	tests/unit/test_govern_proposal.py
A	tests/unit/test_govern_reconcile_explain.py
A	tests/unit/test_governance_alias_cmd.py
A	tests/unit/test_governance_coverage_route.py
A	tests/unit/test_governance_coverage_table.py
A	tests/unit/test_governance_verify_receipt_route.py
A	tests/unit/test_gpt_researcher_synthesiser.py
M	tests/unit/test_gradients.py
D	tests/unit/test_graduated_access.py
A	tests/unit/test_graduation_derivation.py
A	tests/unit/test_grafana_compose_metrics.py
M	tests/unit/test_grafana_dashboard.py
M	tests/unit/test_grafana_route.py
A	tests/unit/test_grant_bound_checkpoint.py
A	tests/unit/test_grant_bound_suspension.py
M	tests/unit/test_graph_cmd_tasks.py
A	tests/unit/test_graph_trace_ingest.py
A	tests/unit/test_graphify_code_graph.py
A	tests/unit/test_grpc_cluster_auth.py
A	tests/unit/test_grpc_gencode_protobuf_floor.py
M	tests/unit/test_grpc_server.py
M	tests/unit/test_guardrail_pipeline.py
M	tests/unit/test_guardrails_sandbox_scope.py
A	tests/unit/test_gui_assets_no_sourcemap.py
A	tests/unit/test_gui_build_sha.py
M	tests/unit/test_gui_cli.py
A	tests/unit/test_gui_local_auth_seed.py
A	tests/unit/test_gui_monitor_mode.py
M	tests/unit/test_gui_pwa.py
M	tests/unit/test_gui_smoke_findings.py
M	tests/unit/test_handoff_ring_buffer.py
A	tests/unit/test_hard_stop_count.py
A	tests/unit/test_hard_stop_group_reap.py
A	tests/unit/test_hardware_attestation.py
A	tests/unit/test_harness_local_discovery.py
D	tests/unit/test_harness_policy.py
A	tests/unit/test_heartbeat_escalation_receipt.py
A	tests/unit/test_heartbeat_liveness_gate.py
A	tests/unit/test_heartbeat_log_only_cap.py
A	tests/unit/test_heartbeat_phase_field.py
A	tests/unit/test_heartbeat_signal_layouts.py
A	tests/unit/test_heartbeat_stall_checkpoint.py
A	tests/unit/test_heartbeat_stall_verdict_audit.py
A	tests/unit/test_heartbeat_terminal_escalation.py
A	tests/unit/test_help_lists_start.py
A	tests/unit/test_help_screen_palette_key.py
A	tests/unit/test_hoeffding_confidence_sequence.py
A	tests/unit/test_homebrew_dispatch_ordering_yaml.py
A	tests/unit/test_homebrew_formula.py
M	tests/unit/test_hook_dedup.py
M	tests/unit/test_hook_exit_codes.py
M	tests/unit/test_hook_gate_cli.py
M	tests/unit/test_hook_json_contract.py
M	tests/unit/test_hook_lifecycle_events.py
M	tests/unit/test_hook_protocol.py
M	tests/unit/test_hook_timing.py
M	tests/unit/test_hooks_injection.py
A	tests/unit/test_host_isolation_config.py
A	tests/unit/test_host_module_start_path.py
A	tests/unit/test_hosted_inference_ingest.py
M	tests/unit/test_hot_reload.py
A	tests/unit/test_hygiene_keeps_human_work.py
A	tests/unit/test_hygiene_keeps_late_work.py
A	tests/unit/test_hygiene_keeps_repositories_and_branches.py
A	tests/unit/test_hygiene_keeps_results_and_tickets.py
A	tests/unit/test_hygiene_keeps_work_git_does_not_show.py
A	tests/unit/test_hygiene_keeps_work_in_clones.py
A	tests/unit/test_hygiene_keeps_work_in_submodules.py
A	tests/unit/test_hygiene_keeps_work_in_worktrees.py
A	tests/unit/test_hygiene_keeps_worktrees_of_others.py
A	tests/unit/test_hygiene_preserves_stashes.py
A	tests/unit/test_hypothesis_profile_registrations_agree.py
M	tests/unit/test_idle_agent_recycling.py
M	tests/unit/test_idle_detection.py
M	tests/unit/test_idle_detection_integration.py
A	tests/unit/test_idle_help_no_broken_seed_edit.py
A	tests/unit/test_image_cmd.py
M	tests/unit/test_image_provenance.py
A	tests/unit/test_impact_consolidation.py
M	tests/unit/test_incident.py
M	tests/unit/test_incident_synthesizer.py
M	tests/unit/test_incident_timeline.py
M	tests/unit/test_incremental_merge.py
A	tests/unit/test_ingest_adapter_contract.py
M	tests/unit/test_init_wizard_cmd.py
A	tests/unit/test_insights.py
A	tests/unit/test_instruction_provenance.py
M	tests/unit/test_instrumentation_capture.py
A	tests/unit/test_integrations_index.py
M	tests/unit/test_intent_capsule.py
A	tests/unit/test_intent_capsule_hardening.py
M	tests/unit/test_intent_cmd.py
M	tests/unit/test_interactive_tasks.py
M	tests/unit/test_invariants.py
A	tests/unit/test_inventory_render.py
M	tests/unit/test_ip_allowlist.py
A	tests/unit/test_isolated_process.py
M	tests/unit/test_issue_2178_default_branch_ambiguity.py
A	tests/unit/test_issue_2756_default_branch_surfacing.py
A	tests/unit/test_issue_2785_dryrun_seed_validation.py
A	tests/unit/test_issue_2794_detached_auth.py
A	tests/unit/test_issue_3013_free_route_banner_pricing.py
A	tests/unit/test_issue_3166_unconfigured_subsystem_status.py
A	tests/unit/test_issue_3255_plan_only_honors_plan_file.py
A	tests/unit/test_issue_4360_status_agent_count_agreement.py
A	tests/unit/test_issue_5777_parallel_temp_root.py
A	tests/unit/test_issue_6126_missing_adapter_fails_fast.py
M	tests/unit/test_issue_decompose_workflow_yaml.py
A	tests/unit/test_issue_to_pr_cmd.py
M	tests/unit/test_janitor.py
M	tests/unit/test_janitor_alive_exit.py
A	tests/unit/test_janitor_orphan_autocompletion.py
A	tests/unit/test_janitor_test_path_resolution.py
A	tests/unit/test_journal_derived_read_set.py
M	tests/unit/test_journal_export.py
A	tests/unit/test_journal_export_unauthenticated_fields.py
M	tests/unit/test_journal_spine_seal.py
M	tests/unit/test_json_logging.py
A	tests/unit/test_kill_requests_tick.py
M	tests/unit/test_kill_switch.py
M	tests/unit/test_knowledge_graph.py
M	tests/unit/test_ledger_cmd.py
M	tests/unit/test_lessons.py
M	tests/unit/test_lifecycle_hooks.py
A	tests/unit/test_lifecycle_notification_kinds.py
A	tests/unit/test_lineage_baggage_filter.py
M	tests/unit/test_lineage_c2pa.py
M	tests/unit/test_lineage_kms_adapters.py
A	tests/unit/test_lineage_plan_render.py
M	tests/unit/test_lineage_regulatory_verify.py
A	tests/unit/test_lineage_seal_only_verify.py
M	tests/unit/test_lineage_v2_store.py
M	tests/unit/test_live_visuals.py
M	tests/unit/test_llm.py
A	tests/unit/test_llm_cli_launch.py
A	tests/unit/test_load_hmac_key_single_source.py
M	tests/unit/test_load_test.py
A	tests/unit/test_loaded_extension_set.py
A	tests/unit/test_lock_dependency_cohorts.py
M	tests/unit/test_log_redact.py
A	tests/unit/test_log_safe.py
M	tests/unit/test_main_sha_marker_workflow_yaml.py
M	tests/unit/test_maintenance_cmd.py
M	tests/unit/test_man_page.py
M	tests/unit/test_manager.py
M	tests/unit/test_manager_parsing.py
A	tests/unit/test_manager_write_boundary.py
M	tests/unit/test_mandate_cmd.py
M	tests/unit/test_manifest.py
A	tests/unit/test_masked_failure_report.py
A	tests/unit/test_mcp_administrative_runs.py
A	tests/unit/test_mcp_approval_containment.py
M	tests/unit/test_mcp_client.py
M	tests/unit/test_mcp_cmd.py
A	tests/unit/test_mcp_completion_surface.py
M	tests/unit/test_mcp_discovery.py
M	tests/unit/test_mcp_fake_lab.py
M	tests/unit/test_mcp_gateway.py
A	tests/unit/test_mcp_gateway_x402.py
M	tests/unit/test_mcp_input_validation.py
A	tests/unit/test_mcp_isolation_chain.py
M	tests/unit/test_mcp_manager.py
M	tests/unit/test_mcp_protocol_test.py
M	tests/unit/test_mcp_pull_worker_loop.py
A	tests/unit/test_mcp_registry_ordering_yaml.py
A	tests/unit/test_mcp_remote_hardening.py
M	tests/unit/test_mcp_remote_transport.py
R071	tests/unit/test_mcp_task_handle_tool.py -> tests/unit/test_mcp_run_status_tool.py
M	tests/unit/test_mcp_server.py
M	tests/unit/test_mcp_signing.py
M	tests/unit/test_mcp_skill_bridge.py
M	tests/unit/test_mcp_tasks.py
A	tests/unit/test_memory_guard_scope.py
M	tests/unit/test_memory_integrity.py
A	tests/unit/test_merge_preview_gate.py
A	tests/unit/test_merge_queue_gate_coverage_yaml.py
A	tests/unit/test_merge_queue_ruleset_spec.py
A	tests/unit/test_merge_queue_runbook_docs.py
A	tests/unit/test_merge_receipt_cli.py
A	tests/unit/test_mergeback_failure_2792.py
A	tests/unit/test_merkle_post_seal_appends.py
M	tests/unit/test_metric_collector.py
M	tests/unit/test_metrics.py
M	tests/unit/test_metrics_batching.py
M	tests/unit/test_mock_adapter.py
A	tests/unit/test_model_rate_longest_match.py
M	tests/unit/test_multi_cell.py
M	tests/unit/test_multi_tenant.py
M	tests/unit/test_multimodal.py
M	tests/unit/test_multimodal_attestation.py
A	tests/unit/test_mutation_fixed_workflow_yaml.py
M	tests/unit/test_mutation_setup.py
A	tests/unit/test_mutation_timeout_probe_isolation.py
A	tests/unit/test_mutmut_critical_baseline_timeout.py
A	tests/unit/test_mutmut_critical_mutant_timeout.py
A	tests/unit/test_mutmut_critical_sampling.py
A	tests/unit/test_naming_policy_docs.py
A	tests/unit/test_nested_agents_context.py
A	tests/unit/test_new_tasks_no_cycle_warning.py
A	tests/unit/test_nightly_deep_tests_workflow_yaml.py
A	tests/unit/test_nist_ai_100_2_crosswalk.py
A	tests/unit/test_nist_ai_rmf_mapping.py
A	tests/unit/test_no_adapter_fail_fast_before_plan.py
A	tests/unit/test_no_autocomplete_with_uncommitted_work.py
M	tests/unit/test_no_network_guard.py
A	tests/unit/test_no_plan_after_spawn_diagnosis.py
A	tests/unit/test_no_tracked_scratch_output.py
A	tests/unit/test_node_heartbeat_restart_and_limits.py
A	tests/unit/test_non_interactive_task_progress.py
M	tests/unit/test_notebook_traces.py
A	tests/unit/test_observability_schema_registry.py
M	tests/unit/test_observability_signals.py
M	tests/unit/test_observability_tasks_by_id.py
A	tests/unit/test_ocsf_projection.py
A	tests/unit/test_one_run_loop.py
A	tests/unit/test_openapi_snapshot_drift.py
M	tests/unit/test_openclaw_bridge.py
A	tests/unit/test_openlineage_export.py
M	tests/unit/test_operator.py
A	tests/unit/test_orchestration_reachability.py
A	tests/unit/test_orchestration_test_followup.py
M	tests/unit/test_orchestrator.py
M	tests/unit/test_orchestrator_batch_ingest.py
A	tests/unit/test_orchestrator_evolve_env.py
M	tests/unit/test_orchestrator_evolve_upgrade_tasks.py
A	tests/unit/test_orchestrator_idle_adapter.py
A	tests/unit/test_orchestrator_inline_goal_gate_config.py
A	tests/unit/test_orchestrator_liveness_false_positives.py
A	tests/unit/test_orchestrator_liveness_verdict.py
A	tests/unit/test_orchestrator_planning_window.py
A	tests/unit/test_orchestrator_resource_cleanup.py
A	tests/unit/test_orphan_completion_payload.py
A	tests/unit/test_orphan_refetches_task_live.py
A	tests/unit/test_orphan_scan_helper.py
A	tests/unit/test_orphan_security_modules.py
A	tests/unit/test_otel_bridge.py
M	tests/unit/test_otel_projection.py
A	tests/unit/test_otlp_ingest.py
M	tests/unit/test_output_styles.py
M	tests/unit/test_owasp_asi_detectors.py
A	tests/unit/test_packaged_readme_renders_off_repo.py
A	tests/unit/test_packaging_dependency_contract.py
A	tests/unit/test_parallel_admission.py
M	tests/unit/test_parallel_runner.py
D	tests/unit/test_pareto_frontier.py
M	tests/unit/test_path_containment.py
A	tests/unit/test_path_scope.py
M	tests/unit/test_payment_mandates.py
D	tests/unit/test_peak_hour_router.py
A	tests/unit/test_permission_delegation_capability.py
M	tests/unit/test_permission_denied_hook.py
M	tests/unit/test_permission_policy.py
A	tests/unit/test_permission_rules_enforcement.py
M	tests/unit/test_permissions.py
M	tests/unit/test_phase_gate_lineage.py
A	tests/unit/test_pii_gate_blocks_regulated_data.py
M	tests/unit/test_pii_output_gate.py
A	tests/unit/test_pipeline_cmd_honesty.py
A	tests/unit/test_pipeline_sweep.py
M	tests/unit/test_plan_approval.py
M	tests/unit/test_plan_builder.py
M	tests/unit/test_plan_cmd.py
M	tests/unit/test_plan_compile_cmd.py
M	tests/unit/test_plan_diff.py
M	tests/unit/test_plan_explain.py
M	tests/unit/test_plan_loader.py
A	tests/unit/test_plan_rendering_field_sensitivity.py
M	tests/unit/test_plan_schema.py
A	tests/unit/test_plan_signal_contract.py
A	tests/unit/test_plan_signals_end_to_end.py
A	tests/unit/test_plan_templates_in_wheel.py
M	tests/unit/test_plan_validate.py
M	tests/unit/test_planner.py
M	tests/unit/test_platform_compat.py
M	tests/unit/test_platform_process_tree.py
M	tests/unit/test_platform_win_process_branch.py
A	tests/unit/test_playwright_driver.py
A	tests/unit/test_plugin_catalog.py
D	tests/unit/test_plugin_hotreload.py
M	tests/unit/test_plugin_installer.py
A	tests/unit/test_plugin_pin_manifest.py
M	tests/unit/test_plugin_trust.py
M	tests/unit/test_plugins.py
M	tests/unit/test_policy.py
M	tests/unit/test_policy_engine.py
A	tests/unit/test_policy_engine_unavailable.py
M	tests/unit/test_policy_limits.py
A	tests/unit/test_pool_reconciliation.py
M	tests/unit/test_post_artifact_tool_schema.py
A	tests/unit/test_post_ci_dispatcher_workflow_yaml.py
M	tests/unit/test_post_ci_dispatcher_yaml.py
A	tests/unit/test_post_tool_redaction_is_wired.py
A	tests/unit/test_pr_cmd_issue_link.py
A	tests/unit/test_pr_description_from_change.py
M	tests/unit/test_pr_gen.py
M	tests/unit/test_pr_gen_evidence.py
M	tests/unit/test_pr_gen_evidence_live.py
A	tests/unit/test_pr_goal_and_run_identity.py
A	tests/unit/test_pr_write_boundary_workflow_yaml.py
A	tests/unit/test_predictions_route_non_finite_query.py
M	tests/unit/test_predictive_alerts.py
A	tests/unit/test_prefect_bridge.py
M	tests/unit/test_preflight.py
M	tests/unit/test_priority_aging.py
M	tests/unit/test_proactive_compaction.py
M	tests/unit/test_profiler.py
M	tests/unit/test_programbench.py
A	tests/unit/test_project_pulse.py
M	tests/unit/test_prompt_token_analysis.py
A	tests/unit/test_protected_change_review.py
A	tests/unit/test_protected_paths.py
M	tests/unit/test_provenance_end_to_end.py
M	tests/unit/test_provider_latency.py
M	tests/unit/test_provider_state_capture.py
M	tests/unit/test_provider_state_journal.py
A	tests/unit/test_ps_child_liveness.py
A	tests/unit/test_ps_live_scan.py
A	tests/unit/test_publish_homebrew_workflow_yaml.py
A	tests/unit/test_publish_required_check.py
A	tests/unit/test_publish_workflow_yaml.py
A	tests/unit/test_published_urls_manifest.py
A	tests/unit/test_pull_request_workflow_concurrency_yaml.py
A	tests/unit/test_pyright_excludes.py
A	tests/unit/test_qa_role_prompt_toolchain.py
M	tests/unit/test_quality_gate_regressions.py
A	tests/unit/test_quality_gate_template.py
M	tests/unit/test_quality_gates.py
M	tests/unit/test_quality_gates_v2.py
M	tests/unit/test_quarantine.py
M	tests/unit/test_queue_depth_tracking.py
A	tests/unit/test_quickstart_exit_status.py
A	tests/unit/test_quickstart_poll.py
A	tests/unit/test_quiescence_remote_claims.py
A	tests/unit/test_quiescence_restart_loop.py
A	tests/unit/test_quorum_rerun_workflow_yaml.py
A	tests/unit/test_quorum_workflow_yaml.py
A	tests/unit/test_rag_memo_invalidation.py
M	tests/unit/test_rate_limit_tracker.py
A	tests/unit/test_read_set_admission.py
A	tests/unit/test_read_set_receipt.py
A	tests/unit/test_readme_adapter_counts.py
M	tests/unit/test_readme_api_coverage.py
A	tests/unit/test_readme_front_page_surfaces.py
A	tests/unit/test_readme_l10n_cmd.py
A	tests/unit/test_readonly_writer_token.py
A	tests/unit/test_reap_none_pid_session.py
M	tests/unit/test_recap.py
M	tests/unit/test_recap_endpoint.py
A	tests/unit/test_receipt_key_chain.py
A	tests/unit/test_receipt_reference_docs_drift.py
A	tests/unit/test_receipt_single_protocol_definitions.py
A	tests/unit/test_receipt_verify_single_protocol.py
A	tests/unit/test_recipe_fire_contract.py
A	tests/unit/test_recipe_fire_submission.py
A	tests/unit/test_recipe_lineage_retention.py
M	tests/unit/test_recipe_registry.py
A	tests/unit/test_recipe_registry_hardening.py
M	tests/unit/test_recipes_cmd.py
M	tests/unit/test_recipes_register_cli.py
M	tests/unit/test_reconcile_release_workflow_yaml.py
M	tests/unit/test_recovery_receipt.py
M	tests/unit/test_refinement_loop.py
M	tests/unit/test_regen_contract_drift.py
A	tests/unit/test_registry_shards.py
M	tests/unit/test_regression_orchestrator.py
A	tests/unit/test_regulator_retention_csv.py
M	tests/unit/test_release_attestation_workflow.py
A	tests/unit/test_release_bump_add_paths.py
M	tests/unit/test_release_entrypoint_docs.py
A	tests/unit/test_release_followup_dispatch_yaml.py
A	tests/unit/test_release_major_minor_workflow_yaml.py
M	tests/unit/test_release_notes.py
A	tests/unit/test_release_stale_claims.py
A	tests/unit/test_remote_bridge_contract.py
A	tests/unit/test_remote_diff_ingest.py
A	tests/unit/test_render_docker_mcp_catalog.py
A	tests/unit/test_render_mailbox_section.py
A	tests/unit/test_render_probe_driver.py
M	tests/unit/test_renderer.py
A	tests/unit/test_rendezvous_wait_graph.py
M	tests/unit/test_replay.py
A	tests/unit/test_replay_as_json_failure_paths.py
M	tests/unit/test_replay_cmd.py
A	tests/unit/test_replay_debug.py
A	tests/unit/test_replay_debug_cli.py
A	tests/unit/test_replay_divergence.py
M	tests/unit/test_replay_gateway.py
M	tests/unit/test_replay_gateway_fifo_order.py
M	tests/unit/test_replay_journal_cli.py
A	tests/unit/test_replay_rederive_cli.py
A	tests/unit/test_replay_refuse_on_miss.py
M	tests/unit/test_replay_verify_cli.py
A	tests/unit/test_replay_verify_unauthenticated_fields.py
M	tests/unit/test_repo_analyzer.py
A	tests/unit/test_repo_root_mcp_bridge.py
A	tests/unit/test_repo_seed_gate_commands.py
A	tests/unit/test_report_environment_waits.py
M	tests/unit/test_required_check_canary_workflow_yaml.py
M	tests/unit/test_research_worker.py
M	tests/unit/test_researcher.py
M	tests/unit/test_resource_limits.py
M	tests/unit/test_resume_cmd.py
A	tests/unit/test_resume_worktree_adoption.py
M	tests/unit/test_retrospective.py
M	tests/unit/test_retry_consolidation.py
A	tests/unit/test_retry_dispatch_tier.py
A	tests/unit/test_retry_exhaustion_bookkeeping.py
M	tests/unit/test_retry_or_fail_task.py
A	tests/unit/test_retry_provider_model_payloads.py
A	tests/unit/test_retry_unblocks_dependents.py
M	tests/unit/test_review_board_live_cycle.py
M	tests/unit/test_review_board_projection.py
M	tests/unit/test_review_board_route.py
D	tests/unit/test_review_bot_ack_workflow_yaml.py
A	tests/unit/test_review_diff_fork_point.py
A	tests/unit/test_review_pipeline_contour_cmd.py
M	tests/unit/test_review_projection.py
M	tests/unit/test_review_receipt_cmd.py
M	tests/unit/test_roadmap_runtime.py
M	tests/unit/test_role_adapter_policy.py
A	tests/unit/test_role_adapter_policy_runtime.py
A	tests/unit/test_role_policy_cli_routing.py
A	tests/unit/test_root_logging_restored_between_tests.py
M	tests/unit/test_route_decision.py
M	tests/unit/test_route_graphql.py
M	tests/unit/test_route_input_validation.py
A	tests/unit/test_route_table.py
A	tests/unit/test_routes_approvals.py
A	tests/unit/test_routes_replay_path_containment.py
M	tests/unit/test_routine_bridge.py
A	tests/unit/test_routine_cooldown_and_dedup.py
M	tests/unit/test_routine_provisioner.py
M	tests/unit/test_routine_tools.py
D	tests/unit/test_routine_trigger.py
M	tests/unit/test_rule_enforcer.py
A	tests/unit/test_rules_file_refused_at_start.py
M	tests/unit/test_run_archive.py
M	tests/unit/test_run_artifacts.py
A	tests/unit/test_run_benchmark_graph_validation.py
M	tests/unit/test_run_changelog.py
A	tests/unit/test_run_closure_owner.py
M	tests/unit/test_run_cmd_track_b.py
A	tests/unit/test_run_config_overlay.py
M	tests/unit/test_run_export.py
A	tests/unit/test_run_fresh_flag.py
A	tests/unit/test_run_from_plan_yaml_tasks.py
A	tests/unit/test_run_graph_cmd.py
A	tests/unit/test_run_hash_profile.py
A	tests/unit/test_run_helpers.py
A	tests/unit/test_run_not_terminal_while_retry_pending.py
A	tests/unit/test_run_outcome_reaches_every_branch.py
A	tests/unit/test_run_quiescence.py
A	tests/unit/test_run_receipt.py
A	tests/unit/test_run_receipt_cose.py
A	tests/unit/test_run_receipt_format_vectors.py
M	tests/unit/test_run_report.py
A	tests/unit/test_run_scorecard.py
M	tests/unit/test_run_service_supervisor.py
A	tests/unit/test_run_stall_terminal_state.py
M	tests/unit/test_run_summary_issue_953.py
A	tests/unit/test_run_tests_scheduler.py
A	tests/unit/test_run_tests_selection.py
A	tests/unit/test_run_wait_flag.py
A	tests/unit/test_runnable_activity_modalities.py
A	tests/unit/test_runs_cmd.py
A	tests/unit/test_runs_report.py
A	tests/unit/test_runs_report_journal_fields.py
M	tests/unit/test_saml_xxe.py
M	tests/unit/test_sandbox.py
M	tests/unit/test_sandbox_eval.py
A	tests/unit/test_sandbox_eval_mutation_kill.py
M	tests/unit/test_sanitize.py
M	tests/unit/test_sbom.py
A	tests/unit/test_sbom_workflow_yaml.py
M	tests/unit/test_scaffold_cmd.py
A	tests/unit/test_scanner_conformance_harness.py
A	tests/unit/test_scanner_finding.py
A	tests/unit/test_scanner_registry.py
A	tests/unit/test_scenario_artifact_spec.py
M	tests/unit/test_scenario_library.py
A	tests/unit/test_scenario_library_layered.py
A	tests/unit/test_scenario_run_cmd.py
A	tests/unit/test_scenarios_in_wheel.py
A	tests/unit/test_schedule_cmd.py
A	tests/unit/test_schedule_fire_chain_anchor.py
M	tests/unit/test_schedule_fire_record.py
M	tests/unit/test_schedule_store.py
M	tests/unit/test_schedule_supervisor.py
A	tests/unit/test_schedule_supervisor_hardening.py
A	tests/unit/test_schema_ids.py
A	tests/unit/test_scope_timeout_tuning_is_configurable.py
A	tests/unit/test_scorecard_artifact.py
A	tests/unit/test_scorecard_skips_scanner_fixtures.py
M	tests/unit/test_sdk_generator.py
A	tests/unit/test_seal_anchor.py
A	tests/unit/test_seal_cmd.py
A	tests/unit/test_security_controls_are_wired.py
A	tests/unit/test_security_md.py
D	tests/unit/test_security_posture.py
M	tests/unit/test_seed.py
A	tests/unit/test_seed_admission_policy.py
A	tests/unit/test_seed_launch_policy.py
A	tests/unit/test_seed_name_suggestions.py
M	tests/unit/test_seed_parser_mutation_kill.py
A	tests/unit/test_seed_preflight_dedup.py
M	tests/unit/test_self_create_subtask.py
A	tests/unit/test_self_hosted_runner_scope.py
M	tests/unit/test_self_update_cmd.py
M	tests/unit/test_server.py
R095	tests/test_server.py -> tests/unit/test_server_completion_signals.py
M	tests/unit/test_server_launch.py
A	tests/unit/test_server_orphan_watchdog.py
A	tests/unit/test_server_seed_selection.py
M	tests/unit/test_server_supervisor.py
A	tests/unit/test_server_supervisor_new.py
A	tests/unit/test_session_fork_leak.py
D	tests/unit/test_session_rename.py
M	tests/unit/test_session_resume.py
D	tests/unit/test_session_tags.py
A	tests/unit/test_shard_ring.py
D	tests/unit/test_shell_completions.py
A	tests/unit/test_shipped_compose_cli_commands.py
A	tests/unit/test_shipped_shell_cli_invocations.py
A	tests/unit/test_shipped_tree_imports_only_shipped_code.py
A	tests/unit/test_showback_canonical.py
M	tests/unit/test_sigstore_attestation.py
M	tests/unit/test_simulate_cli.py
M	tests/unit/test_simulate_predictor.py
M	tests/unit/test_single_recorder_guard.py
M	tests/unit/test_skill_md.py
M	tests/unit/test_skills_injector.py
M	tests/unit/test_sla_receipt.py
A	tests/unit/test_sla_receipt_log_sanitization.py
M	tests/unit/test_sla_store.py
A	tests/unit/test_slack_and_workflow_run_trigger_governance.py
M	tests/unit/test_slack_routes.py
M	tests/unit/test_slo.py
M	tests/unit/test_slo_extended.py
A	tests/unit/test_smoke_webui_unconfirmed.py
A	tests/unit/test_soc2_evidence_weekly_workflow_yaml.py
A	tests/unit/test_socket_guard_isolation.py
M	tests/unit/test_sonar_final_style_hygiene.py
M	tests/unit/test_sonar_redundant_handlers.py
M	tests/unit/test_sonar_regex_concision.py
M	tests/unit/test_sonar_return_type_mismatches.py
M	tests/unit/test_sonar_s1172_unused_parameters.py
D	tests/unit/test_sonar_scan_workflow_yaml.py
A	tests/unit/test_sovereign_hardening.py
M	tests/unit/test_sovereign_spawn_gate.py
A	tests/unit/test_spa_bundle_freshness_workflow_yaml.py
A	tests/unit/test_spawn_pgid_stamp.py
M	tests/unit/test_spawn_prompt.py
A	tests/unit/test_spawn_prompt_age_bounding.py
M	tests/unit/test_spawner.py
A	tests/unit/test_spawner_adapter_admission.py
A	tests/unit/test_spawner_adapter_identity_cache.py
M	tests/unit/test_spawner_agent_token.py
A	tests/unit/test_spawner_capability_routing.py
A	tests/unit/test_spawner_explicit_container_runtime.py
A	tests/unit/test_spawner_host_isolation.py
M	tests/unit/test_spawner_merge_queue_wiring.py
M	tests/unit/test_spawner_openclaw_bridge.py
A	tests/unit/test_spawner_persistent_agent_wiring.py
M	tests/unit/test_spawner_sandbox.py
M	tests/unit/test_spawner_sandbox_session.py
A	tests/unit/test_spawner_server_url.py
A	tests/unit/test_spawner_task_identity.py
M	tests/unit/test_spec_pipeline.py
M	tests/unit/test_spend_forecast.py
M	tests/unit/test_sqlite_memory_store.py
A	tests/unit/test_sqlite_node_store.py
M	tests/unit/test_sse.py
M	tests/unit/test_sse_events.py
A	tests/unit/test_stale_completion_claim.py
M	tests/unit/test_stalled_manager.py
M	tests/unit/test_standard_lifecycle_events.py
A	tests/unit/test_startup_task_count_consistency.py
A	tests/unit/test_static_analysis_extended_workflow_yaml.py
A	tests/unit/test_status_agent_counts.py
A	tests/unit/test_status_dashboard_task_rows.py
M	tests/unit/test_status_route_ui_payload.py
A	tests/unit/test_steer_receipt_gate.py
M	tests/unit/test_steering.py
A	tests/unit/test_stop_cmd_watchdog_reap.py
A	tests/unit/test_stop_reaper.py
A	tests/unit/test_stop_reaper_processes.py
A	tests/unit/test_stop_reaper_tick_hook.py
M	tests/unit/test_store.py
M	tests/unit/test_store_postgres.py
M	tests/unit/test_subagent_delegation.py
A	tests/unit/test_suite_git_isolation.py
A	tests/unit/test_summary_card_isolation_downgrade_determinism.py
A	tests/unit/test_supervisor_aggregator.py
M	tests/unit/test_supervisor_receipt.py
A	tests/unit/test_suspension_downgrade_reason.py
M	tests/unit/test_swarm_migration.py
A	tests/unit/test_swarm_migration_checkpoint_wiring.py
A	tests/unit/test_system_description.py
A	tests/unit/test_tailscale_example.py
M	tests/unit/test_task_affinity_hints.py
M	tests/unit/test_task_artifacts_routes.py
M	tests/unit/test_task_batching.py
A	tests/unit/test_task_body.py
A	tests/unit/test_task_change_set.py
M	tests/unit/test_task_claim_receipt_route.py
A	tests/unit/test_task_claim_repo_identity.py
A	tests/unit/test_task_claim_role_binding.py
M	tests/unit/test_task_completion.py
A	tests/unit/test_task_context_pack_assembly.py
M	tests/unit/test_task_create_bounds.py
A	tests/unit/test_task_crud_dependency_cycle.py
M	tests/unit/test_task_crud_log_sanitization.py
M	tests/unit/test_task_detail_route.py
A	tests/unit/test_task_graph_cycle_break.py
A	tests/unit/test_task_graph_overlap_cycle.py
M	tests/unit/test_task_hook_rejection.py
M	tests/unit/test_task_lifecycle.py
A	tests/unit/test_task_lifecycle_checkpoint.py
M	tests/unit/test_task_mailbox.py
M	tests/unit/test_task_mailbox_routes.py
A	tests/unit/test_task_notification_surface.py
A	tests/unit/test_task_pack.py
A	tests/unit/test_task_release_receipt.py
A	tests/unit/test_task_release_requeue.py
A	tests/unit/test_task_routing_hint_persistence.py
A	tests/unit/test_task_server_url_resolution.py
M	tests/unit/test_task_splitter.py
M	tests/unit/test_task_store.py
M	tests/unit/test_task_store_property.py
M	tests/unit/test_task_suspension.py
M	tests/unit/test_team_hub.py
A	tests/unit/test_telemetry_export_otel_cmd.py
A	tests/unit/test_telemetry_verify_span_cmd.py
A	tests/unit/test_template_catalog_integrity.py
A	tests/unit/test_templates_use_cmd.py
M	tests/unit/test_tenant_isolation_verify.py
A	tests/unit/test_tenant_scope_dashboard_readers.py
A	tests/unit/test_tenant_scoped_readers.py
M	tests/unit/test_test_impact.py
A	tests/unit/test_test_impact_alias_edges.py
M	tests/unit/test_test_impact_core.py
A	tests/unit/test_test_to_source_map.py
A	tests/unit/test_third_party_name_hygiene.py
M	tests/unit/test_thread_projection.py
A	tests/unit/test_thread_stream_route.py
M	tests/unit/test_tick_budget.py
M	tests/unit/test_tick_pipeline.py
M	tests/unit/test_ticket_import.py
A	tests/unit/test_tiles.py
M	tests/unit/test_timeout_behavior.py
M	tests/unit/test_token_analyzer.py
M	tests/unit/test_token_estimation.py
M	tests/unit/test_token_monitor.py
A	tests/unit/test_token_orphans.py
D	tests/unit/test_token_waste_report.py
A	tests/unit/test_tool_coverage_record.py
D	tests/unit/test_tool_masking.py
A	tests/unit/test_trace_conformance.py
M	tests/unit/test_trace_projection_cmd.py
M	tests/unit/test_traces.py
M	tests/unit/test_transcript_overlay.py
M	tests/unit/test_trigger_manager.py
A	tests/unit/test_trigger_source_registry.py
A	tests/unit/test_trivy_fs_skips_scanner_fixture_targets.py
A	tests/unit/test_trufflehog_workflow_yaml.py
A	tests/unit/test_trunk_health_slo.py
A	tests/unit/test_trunk_health_slo_workflow_yaml.py
A	tests/unit/test_trust_record_conformance.py
A	tests/unit/test_trust_record_format_vectors.py
A	tests/unit/test_trust_record_vectors_spellcheck_scope.py
A	tests/unit/test_trusted_main_workflow_yaml.py
M	tests/unit/test_tui.py
M	tests/unit/test_tui_accessibility.py
A	tests/unit/test_tui_app_notifications.py
M	tests/unit/test_tui_event_stream.py
A	tests/unit/test_tui_pane_scrolling.py
M	tests/unit/test_tui_progress_bar.py
A	tests/unit/test_tui_render_freshness.py
M	tests/unit/test_tui_task_search.py
M	tests/unit/test_tui_themes.py
M	tests/unit/test_tui_worktree_status.py
M	tests/unit/test_tunnels.py
A	tests/unit/test_typecheck_ts_workflow_yaml.py
A	tests/unit/test_typos_action_upgrade_yaml.py
A	tests/unit/test_unchanged_task_names_merge.py
A	tests/unit/test_unchanged_task_not_done.py
A	tests/unit/test_unpriced_model_warning_dedup_5337.py
A	tests/unit/test_unreleased_notes_rotation.py
A	tests/unit/test_update_advisory.py
M	tests/unit/test_upgrade_executor.py
A	tests/unit/test_upgrade_targets.py
M	tests/unit/test_usage_provisioning.py
A	tests/unit/test_utf16_key_ordering_vector.py
A	tests/unit/test_uv_no_sync_isolation.py
M	tests/unit/test_verbosity.py
A	tests/unit/test_verification_exit_codes.py
A	tests/unit/test_verification_scope.py
A	tests/unit/test_verify_coverage_cmd.py
A	tests/unit/test_verify_dispatcher.py
A	tests/unit/test_verify_ladder_cmd.py
A	tests/unit/test_verify_result_field_shape_collisions.py
A	tests/unit/test_verify_run_receipt_cmd.py
A	tests/unit/test_voice_extra.py
A	tests/unit/test_volunteer_browser.py
A	tests/unit/test_volunteer_claim.py
A	tests/unit/test_volunteer_conformance.py
A	tests/unit/test_volunteer_documents.py
M	tests/unit/test_vuln_disclosure.py
A	tests/unit/test_wait_for_pypi_visibility.py
M	tests/unit/test_wal.py
M	tests/unit/test_wal_recovery_retry.py
M	tests/unit/test_wal_replay.py
M	tests/unit/test_watchdog.py
M	tests/unit/test_web_api_enhancements.py
A	tests/unit/test_web_node_floor.py
M	tests/unit/test_webhook_route.py
A	tests/unit/test_webhook_sink_status_proof.py
A	tests/unit/test_websocket_admission.py
M	tests/unit/test_websocket_route.py
A	tests/unit/test_webui_contrast.py
A	tests/unit/test_webui_no_external_assets.py
A	tests/unit/test_webui_render_binding.py
A	tests/unit/test_webui_render_capture.py
A	tests/unit/test_webui_syd_tokens.py
M	tests/unit/test_well_known.py
A	tests/unit/test_whole_tree_guards_are_marked.py
M	tests/unit/test_wiki_cmd.py
M	tests/unit/test_wiki_renderer.py
M	tests/unit/test_work_ledger.py
M	tests/unit/test_worker.py
A	tests/unit/test_worker_access_proxy_headers.py
A	tests/unit/test_worker_adapter_allowlist.py
A	tests/unit/test_worker_cmd_base_sync.py
A	tests/unit/test_worker_cmd_heartbeat_backoff.py
A	tests/unit/test_worker_cmd_model.py
A	tests/unit/test_worker_cmd_preflight.py
A	tests/unit/test_worker_cmd_reporting.py
A	tests/unit/test_worker_cmd_requeue.py
M	tests/unit/test_worker_cmd_spawn.py
M	tests/unit/test_worker_contracts.py
A	tests/unit/test_worker_heartbeat_refresh.py
A	tests/unit/test_worker_path_containment.py
D	tests/unit/test_workers_ai_provider.py
A	tests/unit/test_workflow_checkpoints.py
A	tests/unit/test_workflow_cmd.py
A	tests/unit/test_workflow_command_loop_checkpoints.py
M	tests/unit/test_workflow_dsl.py
A	tests/unit/test_workflow_extra_conflicts_yaml.py
A	tests/unit/test_workflow_goal_binding.py
M	tests/unit/test_workflow_importer.py
M	tests/unit/test_workflow_spec.py
M	tests/unit/test_workflow_topology_report.py
M	tests/unit/test_workflow_uv_installers_yaml.py
M	tests/unit/test_workspace.py
A	tests/unit/test_workspace_trust_execution_gate.py
M	tests/unit/test_worktree.py
M	tests/unit/test_worktree_claude_md.py
A	tests/unit/test_worktree_create_leak.py
M	tests/unit/test_worktree_features.py
A	tests/unit/test_worktree_gitignore.py
M	tests/unit/test_worktree_isolation.py
M	tests/unit/test_worktree_isolation_windows.py
R076	tests/test_worktree.py -> tests/unit/test_worktree_lifecycle.py
M	tests/unit/test_worktree_salvage.py
A	tests/unit/test_worktree_session_id_containment.py
M	tests/unit/test_worktree_shutdown.py
M	tests/unit/test_worktree_symlinks.py
M	tests/unit/test_worktrees_cmd.py
A	tests/unit/test_wrap_up_cmd.py
A	tests/unit/test_x402_cli.py
A	tests/unit/test_x402_settlement.py
A	tests/unit/trackers/test_event_catalogue.py
M	tests/unit/trackers/test_registry.py
M	tests/unit/trackers/test_webhook_receiver.py
A	tests/unit/volunteer/__init__.py
A	tests/unit/volunteer/test_adapter_selection.py
A	tests/unit/volunteer/test_autopilot_loop.py
A	tests/unit/volunteer/test_bernstein_own_manifest.py
A	tests/unit/volunteer/test_claim.py
A	tests/unit/volunteer/test_clean_room.py
A	tests/unit/volunteer/test_clean_room_verify.py
A	tests/unit/volunteer/test_consent.py
A	tests/unit/volunteer/test_federation.py
A	tests/unit/volunteer/test_hub_app.py
A	tests/unit/volunteer/test_hub_app_cors.py
A	tests/unit/volunteer/test_hub_board_api.py
A	tests/unit/volunteer/test_issue_sanitize.py
A	tests/unit/volunteer/test_issue_sanitize_thread.py
A	tests/unit/volunteer/test_lease_store.py
A	tests/unit/volunteer/test_project_card.py
A	tests/unit/volunteer/test_response_limits.py
A	tests/unit/volunteer/test_runner.py
A	tests/unit/volunteer/test_task_board.py
A	tests/unit/volunteer/test_task_finish.py
A	tests/unit/volunteer/test_volunteer_budget.py
A	tests/unit/volunteer/test_volunteer_cli.py
A	tests/unit/volunteer/test_volunteer_manifest.py
A	tests/unit/volunteer/test_volunteer_profile.py
A	tests/unit/volunteer/test_volunteer_registry.py
A	tests/unit/volunteer/test_volunteer_sandbox_profile.py
A	tests/unit/volunteer/test_volunteer_submission.py
A	tests/unit/volunteer/test_volunteer_verification_check_run.py
A	tests/unit/volunteer/test_wall_clock.py
A	tests/unit/volunteer/test_worker_card.py
A	tools/sync_design.py
M	tools/verify_audit_dsse.py
M	tools/verify_audit_receipt.py
M	typos.toml
A	unreachable_controls_allowlist.txt
M	uv.lock
M	verify_cli/bernstein_verify/verify.py
A	verify_cli/bernstein_verify_envelope/README.md
A	verify_cli/bernstein_verify_envelope/__init__.py
A	verify_cli/bernstein_verify_envelope/__main__.py
A	verify_cli/bernstein_verify_envelope/pyproject.toml
A	verify_cli/bernstein_verify_envelope/verify.py
A	verify_cli/bernstein_verify_receipt/README.md
A	verify_cli/bernstein_verify_receipt/__init__.py
A	verify_cli/bernstein_verify_receipt/__main__.py
A	verify_cli/bernstein_verify_receipt/pyproject.toml
A	verify_cli/bernstein_verify_receipt/verify.py
M	verify_cli/pyproject.toml
A	verify_cli/tests/test_article50_pack.py
M	verify_cli/tests/test_cli.py
M	verify_cli/tests/test_no_bernstein_install.py
A	verify_cli/tests/test_no_bernstein_install_receipt.py
A	verify_cli/tests/test_receipt_verify.py
M	verify_cli/tests/test_regulator_packs.py
M	verify_cli/tests/test_verify.py
M	vulture_whitelist.py
M	web/README.md
M	web/index.html
M	web/package-lock.json
M	web/package.json
A	web/public/favicon-16.png
A	web/public/favicon-180.png
A	web/public/favicon-32.png
A	web/public/favicon-512.png
A	web/public/favicon.ico
A	web/public/favicon.svg
A	web/public/icon-192.png
M	web/src/App.tsx
M	web/src/components/AppShell.tsx
A	web/src/components/AuthTokenPrompt.tsx
A	web/src/components/BrandMark.tsx
M	web/src/components/CommandPalette.tsx
A	web/src/components/MonitorModeBanner.tsx
A	web/src/components/NavGlyphs.tsx
A	web/src/components/ReadOnlyBanner.tsx
M	web/src/components/SteeringControls.tsx
M	web/src/components/ThemeProvider.tsx
M	web/src/components/artifacts/ArtifactCard.tsx
M	web/src/components/artifacts/TaskArtifactsPanel.tsx
M	web/src/components/deps/TaskDepsPanel.tsx
M	web/src/components/diff/DiffFileList.tsx
M	web/src/components/diff/DiffFileView.tsx
M	web/src/components/diff/DiffHeader.tsx
M	web/src/components/diff/DiffStates.tsx
M	web/src/components/diff/TaskDiffPanel.tsx
M	web/src/components/diff/highlight.ts
M	web/src/components/diff/useTaskDiff.ts
M	web/src/components/gates/GateCountsHeader.tsx
M	web/src/components/gates/GateRow.tsx
M	web/src/components/gates/GateStatusIcon.tsx
M	web/src/components/gates/TaskGatesPanel.tsx
A	web/src/components/governance/ReceiptVerification.tsx
A	web/src/components/icons.tsx
M	web/src/components/logs/LogEmptyState.tsx
M	web/src/components/logs/LogFollowControl.tsx
M	web/src/components/logs/LogKeyboardHelp.tsx
M	web/src/components/logs/LogLine.tsx
M	web/src/components/logs/LogList.tsx
M	web/src/components/logs/LogPauseControl.tsx
M	web/src/components/logs/LogSearchBar.tsx
M	web/src/components/logs/LogToolbar.tsx
M	web/src/components/logs/TaskLogsPanel.tsx
M	web/src/components/logs/ansi.ts
M	web/src/components/logs/types.ts
M	web/src/components/logs/useTaskLogStream.ts
A	web/src/components/steer/SteerPanel.tsx
A	web/src/components/syd/SydIcon.tsx
A	web/src/components/syd/syd-icons.ts
A	web/src/components/tasks/CreateTaskDialog.tsx
A	web/src/components/theme.ts
M	web/src/components/trace/TraceEventCard.tsx
M	web/src/components/trace/useTaskTrace.ts
A	web/src/fonts/OFL.txt
A	web/src/fonts/README.md
A	web/src/fonts/inter-latin-wght-normal.woff2
A	web/src/fonts/jetbrains-mono-v24-latin-ext.woff2
A	web/src/fonts/jetbrains-mono-v24-latin.woff2
M	web/src/index.css
M	web/src/lib/api.ts
A	web/src/lib/connection.ts
A	web/src/lib/guiMeta.ts
M	web/src/lib/motion.ts
M	web/src/lib/pwa.ts
A	web/src/lib/readOnly.ts
M	web/src/lib/sse.ts
M	web/src/lib/states.tsx
A	web/src/lib/type-scale.d.ts
A	web/src/lib/type-scale.js
A	web/src/lib/useDrawerFocus.ts
A	web/src/lib/useMobileNav.ts
M	web/src/routes/Agents.tsx
M	web/src/routes/Approvals.tsx
M	web/src/routes/Audit.tsx
M	web/src/routes/Costs.tsx
M	web/src/routes/Fleet.tsx
A	web/src/routes/Governance.tsx
M	web/src/routes/Missions.tsx
M	web/src/routes/Settings.tsx
M	web/src/routes/Tasks.tsx
A	web/src/routes/Vocabulary.tsx
A	web/src/routes/governance-coverage.fixture.json
A	web/src/routes/governance-not-covered.json
A	web/src/styles/syd-tokens.css
M	web/tailwind.config.js
A	web/test/auth-token-prompt.test.mjs
A	web/test/components/AppShellNav.test.tsx
A	web/test/components/AppShellRecovery.test.tsx
A	web/test/components/AuthTokenPrompt.test.tsx
A	web/test/components/CommandPaletteVisibility.test.tsx
A	web/test/components/LogSearchVisibility.test.tsx
A	web/test/components/MobileInspection.test.tsx
A	web/test/components/MonitorModeBanner.test.tsx
A	web/test/components/ReadOnlyDemo.test.tsx
A	web/test/components/Vocabulary.test.tsx
A	web/test/css-theme.test.mjs
A	web/test/governance-route.test.mjs
A	web/test/gui-meta.test.mjs
A	web/test/log-ansi.test.mjs
A	web/test/pwa.test.mjs
A	web/test/sse.test.mjs
A	web/test/theme-bootstrap.test.mjs
A	web/test/vocabulary-route.test.mjs
M	web/vite.config.ts
```

### Appendix B — base paths absent at target with content gone (195)

```text
.coderabbit.yaml
.github/FUNDING.yml
.github/ISSUE_TEMPLATE/evolve-candidate.md
.github/workflows/bernstein-ci-fix.yml
.github/workflows/cifuzz-pr.yml
.github/workflows/code-review-bots-ci.yml
.github/workflows/eval-nightly.yml
.github/workflows/flake-quarantine.yml
.github/workflows/glitchtip-ingester.yml
.github/workflows/glitchtip-insights.yml
.github/workflows/labeler.yml
.github/workflows/main-red-guard.yml
.github/workflows/notify-other-failures.yml
.github/workflows/pr-size.yml
.github/workflows/pr-text-hygiene.yml
.github/workflows/pre-merge-autosync.yml
.github/workflows/release-please.yml
.github/workflows/review-bot-ack.yml
.github/workflows/review-bot-sweep.yml
.github/workflows/sbom-upload.yml
.github/workflows/soc2-evidence-nightly.yml
.github/workflows/sonar-code-scanning.yml
.github/workflows/sonar-hotspot-review.yml
.github/workflows/sonar-pr-comment.yml
.github/workflows/sonar-scan.yml
.github/workflows/telegram-notify.yml
.github/workflows/trend-scan.yml
.github/workflows/trunk-andon-gate.yml
.semgrep/baseline.yml
.sourcery.yaml
docs/_internal/ci/workflow-health-2026-05-20.md
docs/_internal/mcp/server-audit-2026.md
docs/_internal/operations/sonar-hotspot-review-1785.json
docs/assets/architecture.svg
docs/assets/banner_one_command_1536x1024.png
docs/assets/demo-runner.sh
docs/assets/demo.tape
docs/assets/icon.jpeg
docs/assets/in-action-small.gif
docs/assets/loading.gif
docs/assets/logo_square.png
docs/assets/logo_square_200.png
docs/assets/reddit-feedback.png
docs/assets/tui-banner.png
docs/assets/tui-loading.png
docs/assets/tui.svg
docs/assets/web-dashboard.png
docs/blog/cobol-modernization.md
docs/blog/multi-agent-benchmark.md
docs/blog/self-evolution-30-days.md
docs/blog/ten-agents-one-release.md
docs/blog/v1.9-four-commands-last-mile.md
docs/blog/zero-llm-coordination.md
docs/demo/demo-runner.sh
docs/demo/demo.gif
docs/demo/demo.tape
docs/demo/screenshot-pr-comment.svg
docs/observability/glitchtip-insights.md
docs/observability/sonar.md
docs/operations/glitchtip-ingester.md
docs/operations/glitchtip-setup.md
docs/operations/review-bot-ack.md
docs/operations/sonar-sweeper.md
docs/security/security-acknowledgments.md
packages/vscode/webview-ui/package-lock.json
packages/vscode/webview-ui/package.json
packages/vscode/webview-ui/vite.config.ts
packaging/npm/.npmrc
plans/templates/cli-tool.yaml
plans/templates/fullstack.yaml
plans/templates/library.yaml
plans/templates/refactor.yaml
plans/templates/rest-api.yaml
release-please-config.json
release-please-manifest.json
scripts/archive/apply_dependency_fixes.py
scripts/archive/convert_tickets_to_v1.py
scripts/archive/create_p0_issues.py
scripts/archive/gen_tickets_030426.py
scripts/archive/verify_decomposition.py
scripts/render_sonar_tracker.py
scripts/review_bot_ack.py
scripts/review_bot_sweep.py
scripts/review_sonar_hotspots.py
scripts/scrape_glitchtip_events.py
scripts/sweep_sonar_findings.py
sonar-project.properties
src/bernstein/adapters/cloudflare_agents.py
src/bernstein/bridges/cloudflare_sandbox.py
src/bernstein/cli/api_warmup.py
src/bernstein/cli/commands/consensus_cmd.py
src/bernstein/cli/commands/doctor/dt.py
src/bernstein/cli/commands/doctor/glitchtip.py
src/bernstein/cli/commands/doctor_sonar_cmd.py
src/bernstein/core/agents/agent_identity.py
src/bernstein/core/agents/harness_policy.py
src/bernstein/core/agents/tool_masking.py
src/bernstein/core/autoheal/cost_guard.py
src/bernstein/core/autoheal/flake_detector.py
src/bernstein/core/autoheal/provenance.py
src/bernstein/core/cost/cloud_cost_export.py
src/bernstein/core/cost/d1_analytics.py
src/bernstein/core/cost/pareto_frontier.py
src/bernstein/core/cost/peak_hour_router.py
src/bernstein/core/observability/glitchtip_insights.py
src/bernstein/core/observability/sonar.py
src/bernstein/core/orchestration/activity_summary_poller.py
src/bernstein/core/orchestration/orchestrator_backlog.py
src/bernstein/core/orchestration/workload_prediction.py
src/bernstein/core/plugins_core/dep_resolver.py
src/bernstein/core/plugins_core/plugin_hotreload.py
src/bernstein/core/plugins_core/team_hub_loader.py
src/bernstein/core/routing/cloudflare_ai.py
src/bernstein/core/security/agent_identity.py
src/bernstein/core/security/graduated_access.py
src/bernstein/core/tokens/auto_distillation.py
src/bernstein/core/tokens/cascading_token_counter.py
src/bernstein/core/tokens/token_waste_report.py
src/bernstein/core/trigger_sources/github.py
src/bernstein/core/trigger_sources/gitlab.py
src/bernstein/core/trigger_sources/routine.py
src/bernstein/dashboard/__init__.py
src/bernstein/dashboard/static/alpinejs-3.14.8.min.js
src/bernstein/dashboard/static/tailwind-3.4.17.min.js
src/bernstein/dashboard/templates/index.html
src/bernstein/evolution/cycle_helpers.py
src/bernstein/evolution/cycle_runner.py
src/bernstein/gui/static/assets/index-CEZ7xEfT.css
src/bernstein/gui/static/assets/index-sv8fZeO-.js
src/bernstein/gui/static/assets/index-sv8fZeO-.js.map
src/bernstein/tui/activity_tracker.py
src/bernstein/tui/output_styles.py
src/bernstein/tui/session_rename.py
src/bernstein/tui/session_tags.py
tests/contract/contracts/continue_dev.yaml
tests/contract/contracts/crush.yaml
tests/fixtures/glitchtip/event_with_secret.json
tests/fixtures/glitchtip/event_with_stacktrace.json
tests/fixtures/glitchtip/issues_empty.json
tests/fixtures/glitchtip/issues_page1.json
tests/fixtures/glitchtip/issues_page2.json
tests/fixtures/glitchtip/issues_single.json
tests/fixtures/glitchtip/issues_with_probes.json
tests/observability/test_gate.py
tests/plugins/test_background_hooks.py
tests/security/test_lineage_adversarial.py
tests/test_server.py
tests/test_worktree.py
tests/unit/autoheal/test_cost_guard.py
tests/unit/autoheal/test_flake_detector.py
tests/unit/autoheal/test_provenance.py
tests/unit/cli/doctor/test_glitchtip.py
tests/unit/cli/doctor/test_sonar.py
tests/unit/eval/test_glitchtip_ingester.py
tests/unit/lineage/test_recorder.py
tests/unit/scripts/test_render_sonar_tracker.py
tests/unit/scripts/test_review_sonar_hotspots.py
tests/unit/sweep/conftest.py
tests/unit/sweep/fixtures/issues_search.json
tests/unit/sweep/fixtures/issues_search_widen.json
tests/unit/sweep/fixtures/sonar_sarif_hotspots.json
tests/unit/sweep/test_doctor_sonar_sweep_cli.py
tests/unit/sweep/test_sonar_findings.py
tests/unit/sweep/test_sonar_sarif.py
tests/unit/test_activity_summary.py
tests/unit/test_activity_summary_poller.py
tests/unit/test_activity_tracker.py
tests/unit/test_api_warmup.py
tests/unit/test_auto_distillation.py
tests/unit/test_bernstein_ci_fix_workflow_yaml.py
tests/unit/test_cascading_token_counter.py
tests/unit/test_cloud_cost_export.py
tests/unit/test_cloudflare_agents_adapter.py
tests/unit/test_cloudflare_sandbox.py
tests/unit/test_d1_analytics.py
tests/unit/test_dashboard_external_scripts.py
tests/unit/test_dashboard_responsive.py
tests/unit/test_dep_resolver.py
tests/unit/test_gitlab_trigger.py
tests/unit/test_graduated_access.py
tests/unit/test_harness_policy.py
tests/unit/test_mcp_task_handle_tool.py
tests/unit/test_pareto_frontier.py
tests/unit/test_peak_hour_router.py
tests/unit/test_plugin_hotreload.py
tests/unit/test_review_bot_ack_workflow_yaml.py
tests/unit/test_routine_trigger.py
tests/unit/test_security_posture.py
tests/unit/test_session_rename.py
tests/unit/test_session_tags.py
tests/unit/test_shell_completions.py
tests/unit/test_sonar_scan_workflow_yaml.py
tests/unit/test_token_waste_report.py
tests/unit/test_tool_masking.py
tests/unit/test_workers_ai_provider.py
```

### Appendix C — exact-content moves by blob hash (4)

```text
tests/observability/__init__.py	docs/release-notes/fragments/.gitkeep	ambiguous
tests/security/__init__.py	src/bernstein/core/payments/__init__.py	ambiguous
tests/test_evolution_e2e.py	tests/unit/test_evolution_e2e.py
tests/unit/sweep/__init__.py	src/bernstein/eval/cases/gate_evasion/empty_file_deletion/empty_module.py	ambiguous
```
# References

[1] [Bernstein upstream — sipyourdrink-ltd/bernstein](https://github.com/sipyourdrink-ltd/bernstein). Available at: https://github.com/sipyourdrink-ltd/bernstein. Accessed on: 2027-01-01.
[2] [0002 — Upstream Bernstein comparison across milestones](0002-upstream-bernstein-comparison-across-milestones.md). Repository-local research record, foundation/research/0002-upstream-bernstein-comparison-across-milestones.md.
