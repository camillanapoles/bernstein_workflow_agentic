---
type: Research
title: Upstream Bernstein comparison across milestones
description: Comparison of this workspace against upstream sipyourdrink-ltd/bernstein across release milestones, including the exact seeding moment from which this copy started appearing smaller.
status: Accepted
tags: [bernstein, comparison, milestones, upstream]
timestamp: 2027-01-01T00:00:00Z
---

# 0002. Upstream Bernstein comparison across milestones

## Question

How does this workspace compare with upstream
[sipyourdrink-ltd/bernstein](https://github.com/sipyourdrink-ltd/bernstein)
at each milestone (release tags and GitHub milestones), and at what
moment did this copy start appearing smaller than upstream — in GitHub
presence (history, disk usage) and in tracked-tree size? This note feeds
a future sync decision; it makes none.

## Method

On 2027-01-01: `gh repo view` and GitHub API reads for both repositories
(fork status, disk usage, commit counts via pagination Link headers,
milestones in all states, release counts); fetched upstream `main` and
all upstream tags into this clone (`git fetch` from the upstream URL);
computed per-tag tracked-tree metrics for every upstream tag from
`v3.7.1` to `v4.1.3` (39 tags) with `git ls-tree -r -l` — file count,
summed blob megabytes, and Python blob megabytes — plus commit counts
between consecutive tags; inspected the deletion sets at each size dip
with `git diff --name-status`. Local history is shallow-grafted at the
seed commit, so commit totals come from the API, not `rev-list`.

## Findings

| Finding | Evidence | Confidence |
|---|---|---|
| This workspace is **not a GitHub fork** of upstream (`isFork` false, no parent): it is an independent copy seeded at upstream commit `bcdc278` (`v3.7.1`, 2026-07-18). At the seed the tracked trees are identical by construction: 5,517 files, 67.79 MB, of which 44.37 MB Python. | `gh repo view` both repos; tree metrics at the seed commit | high |
| Upstream `main` is **3,326 commits ahead and 0 behind** the seed; this branch adds exactly 1 commit (the harness foundation, PR 1). Commit totals on `main` via API: this repo 3,748 (history up to the seed, on its `main`) vs upstream 7,074. | `git rev-list --left-right --count` after fetch; API pagination | high |
| Release milestones froze here at the seed: this repo carries 142 imported tags up to `v3.7.1` and **zero published releases**. Upstream carries 333 tags and 168 releases up to `v4.1.3` (2026-12-23), plus 42 further commits on `main` (HEAD 2026-12-29). | Tag listing both sides; releases API | high |
| GitHub milestones do not transfer with a copy: upstream has 28 (version milestones `v3.5.0` to `v4.1.0` closed with their issue counts, plus open `Docs, website and community` and `Unscheduled`); this repo has **none**. | Milestones API, state=all, both repos | high |
| The upstream tree grew at essentially every milestone after the seed (summary table below): 5,517 → 8,084 files and 67.79 MB → 94.14 MB by `v4.1.3` (Python 44.37 MB → 72.35 MB), reaching 8,161 files / 95.16 MB on current `main`. Our HEAD (seed + harness) is 5,603 files / 68.16 MB — the entire harness foundation adds only 86 files and 0.37 MB. | Per-tag `ls-tree` metrics, 39 tags | high |
| **When this copy started appearing smaller:** on GitHub's surface (disk usage 53.6 MB vs upstream 174.6 MB, commit and tag totals) the gap exists from the seeding moment itself — the import froze history and tags at `v3.7.1` (2026-07-18) while upstream kept growing, so every later milestone widened it. In tracked-tree terms, upstream passed even our current HEAD (harness included) in megabytes already at `v3.8.0` (69.13 MB > 68.16 MB) and in file count at `v3.9.0` (5,695 > 5,603 files). | Seed date and frozen totals; per-tag metrics vs HEAD metrics | high |
| Upstream itself only shrank in megabytes in three micro-dips, always while files still grew overall: `v3.8.4` removed the sonar/glitchtip/telegram observability stack (the only file-count dip, −16); `v3.15.0` removed the review-bot-ack subsystem and docs image assets (−2.17 MB); `v3.19.0` removed the github/gitlab/routine trigger sources and the old GUI JS bundle (−1.68 MB). It never shrank below the seed tree, let alone below this copy. | `git diff --name-status` deletion sets at each dip | high |

Selected milestones (tracked tree; our HEAD for contrast):

| Milestone | Files | Tracked MB | Python MB |
|---|---|---|---|
| `v3.7.1` (seed, both repos identical) | 5,517 | 67.79 | 44.37 |
| `v3.8.0` | 5,576 | 69.13 | 45.62 |
| `v3.9.0` | 5,695 | 71.13 | 47.01 |
| `v3.15.0` | 6,094 | 73.58 | 52.25 |
| `v3.19.0` | 6,637 | 76.79 | 57.84 |
| `v3.24.1` | 7,640 | 85.26 | 67.68 |
| `v4.0.0` | 7,810 | 87.67 | 69.29 |
| `v4.1.3` | 8,084 | 94.14 | 72.35 |
| upstream `main` HEAD | 8,161 | 95.16 | 73.29 |
| this workspace HEAD | 5,603 | 68.16 | 44.38 |

## Implications

- The tracked-tree gap today is +2,558 files / +27.00 MB / +28.91 MB of
  Python on upstream's side — entirely post-seed upstream growth
  (`v3.8.0` through `v4.1.3` and beyond), minus itself the three
  removal waves above. Our side adds only the harness foundation.
- A sync is not a clean fast-forward anymore: the seed ancestor matches,
  but our harness commit touches `ci.yml`, `.gitignore`, `README.md`,
  and the generated agent surfaces that 3,326 upstream commits also
  advanced. Syncing means a real merge with conflict resolution, plus
  manually recreating milestones/releases if parity is wanted — none of
  that metadata migrates by git alone.
- Whether to sync at all (and whether as a true fork from now on) is an
  expensive-to-reverse choice: it belongs in an ADR under a dedicated
  issue, not in this research note.

## Open Questions

- Should this workspace track upstream `main` continuously (new remote,
  periodic merge into the seed line), or stay a frozen snapshot plus
  harness layer? Decision pending with maintainers; candidate ADR via a
  follow-up issue in `foundation/issues/`.
- Are the two open upstream milestones (`Docs, website and community`,
  `Unscheduled`) worth recreating here, or is the local-first issue
  trail in `foundation/issues/` sufficient for harness work?

# References

[1] [Bernstein upstream — sipyourdrink-ltd/bernstein](https://github.com/sipyourdrink-ltd/bernstein). Available at: https://github.com/sipyourdrink-ltd/bernstein. Accessed on: 2027-01-01.
[2] [Upstream milestones](https://github.com/sipyourdrink-ltd/bernstein/milestones). Available at: https://github.com/sipyourdrink-ltd/bernstein/milestones. Accessed on: 2027-01-01.
[3] [Upstream releases](https://github.com/sipyourdrink-ltd/bernstein/releases). Available at: https://github.com/sipyourdrink-ltd/bernstein/releases. Accessed on: 2027-01-01.
