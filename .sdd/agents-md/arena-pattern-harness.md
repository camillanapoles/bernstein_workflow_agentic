# Arena-pattern harness foundation

This workspace carries the `arena-pattern` orchestration harness as its
foundation: Living Docs governance, the five pinned GSD tools, and the
lego-block PR gate, configured for Bernstein's surfaces. The decision
memory for the harness is the bundle at `foundation/` — not `docs/`,
which is Bernstein's MkDocs site. Read `foundation/constitution.md`
first, every session.

## Session ritual

1. Read `foundation/constitution.md` — scope and non-negotiables, the
   root of trace for harness work.
2. If the `living-docs` CLI is installed, run `living-docs read records
   --docs-dir foundation` (active records only) — never
   `foundation/index.md` directly as a substitute for the compiled view.
   Without the CLI, read `foundation/index.md` and the records on your
   topic.
3. Before editing or retiring a record, check who depends on it:
   `living-docs read records --links-to <TYPE/NNNN>` and `--impact
   <TYPE/NNNN>`. Before editing a code file: `living-docs read records
   --cites <PATH>`.
4. Load the skill for your task from `.agents/skills/` before authoring
   anything — the stub routes, `rules/` and `templates/` instruct.
5. Arm and verify the environment before relying on any tool: confirm
   `git config core.hooksPath` prints `.githooks` (else run
   `scripts/bootstrap-living-docs.sh`), then run
   `scripts/verify-gsd.sh` for the pin-vs-installed matrix. MISSING
   tools install on demand via the bootstraps; a MISMATCH means stop
   and re-bootstrap at the pin.

## Living Docs (bundle: `foundation/`)

Living Docs is a decision log with a gate. Write an ADR when a future
reader would pay to rediscover why you chose this over the alternatives
(expensive to reverse); otherwise put the choice in the active issue's
Decision section the moment you make it. When in doubt, it is an issue,
not an ADR. Memory mandate — method, insight, troubleshoot, and
anti-patterns each have exactly one home (map:
`foundation/context/glossary.md`); knowledge left only in chat does not
exist.

Hard rules: write only the body below the closing `---` of a record
(frontmatter and index rows are CLI-owned — `living-docs write new/set`,
`manage index`/`fmt`); edit in place, retire with Deprecated, never
delete; no structural change without its record and Mermaid diagram in
the same change; issues local-first in `foundation/issues/`; artifacts
in English.

## Skills — load before authoring

Vendored at the pin in `.agents/living-docs.version`; never edit in
place (refresh via `scripts/bootstrap-living-docs.sh --refresh-skills`).

- `living-docs` — the discipline: `.agents/skills/living-docs/SKILL.md`
- `okf-knowledge-format` — record format: `.agents/skills/okf-knowledge-format/SKILL.md`
- `research-artifacts` — research notes: `.agents/skills/research-artifacts/SKILL.md`
- `living-docs-drift` — doc-to-code drift reports: `.agents/skills/living-docs-drift/SKILL.md`

## GSD (execution workflow, auxiliary to Bernstein)

Five pinned tools — one pin file per tool under `.agents/` — installed
by `scripts/bootstrap-gsd.sh` (`--dry-run` first). Bernstein remains
this repo's orchestrator; GSD tools are auxiliary execution aids.
Sequential use: Atlas orients before touching code (record why if
unavailable); milestone-shaped work goes through Path gates (skip only
with a recorded reason); execute in Bernstein by default and GSD Core
for GSD-shaped milestones, Pi for standalone sessions — commit before
switching tools, one authority per state directory; UI-affecting
changes need Browser evidence referenced in the issue. Generated GSD
state is never committed; durable decisions land in `foundation/`.

## PR gate

PRs run `.github/workflows/pr-gate.yml`: a changed-only plan selects
the living-docs and gsd-pins lego blocks (sha256-cached from green
`main`, always re-verified against the pins), and one updated-in-place
comment carries the verdict. Never bypass the gate; automatic merge
only with the per-PR `automerge` label. Bump a pin → move its
`lib/<name>@<version>` tag in the same change.

## Bernstein surface rules for this harness

- The composite `.githooks/pre-commit` delegates to the pre-commit
  framework shim and then runs the doc-gate; never overwrite it from
  the vendored corpus and never bypass routinely with `--no-verify`.
- This section is authored here (`.sdd/agents-md/arena-pattern-harness.md`)
  and materialised by `bernstein agents-md sync`; never hand-edit the
  generated surfaces. Runtime state under `.sdd/` is never committed —
  these overlays are the sole, CI-carved-out exception.
- Bootstrap on a fresh clone: `scripts/bootstrap-living-docs.sh` and,
  when GSD is needed, `scripts/bootstrap-gsd.sh`; verify with
  `scripts/verify-gsd.sh` and `python3 scripts/check-bundle-fallback.py foundation`.
