#!/usr/bin/env python3
"""Advisory fallback checker for the foundation/ bundle (foundation/adr/0002).

Covers ONLY the mechanical subset that cannot drift from `living-docs check`
semantics: OKF frontmatter presence (type/title/description, no placeholder
values), index reachability from the bundle root, direct index listing per
directory, relative-link resolution, duplicate record numbers, and leftover
double-brace placeholders outside code spans.

This is NOT `living-docs check` and never replaces it: on any machine with
the pinned binary installed, `living-docs check foundation`
on bundle validity. This script exists so binary-less environments still get
a legible signal (orphans, dead links, unfilled templates) instead of none.

Usage: python3 scripts/check-bundle-fallback.py [BUNDLE_DIR]   (default: foundation)
Exit:  0 = no violations found (advisory pass), 1 = violations listed.
"""

import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlparse

PLACEHOLDER_RE = re.compile(r"\{\{[^}]*\}\}")
LINK_RE = re.compile(r"\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
NUMBER_RE = re.compile(r"^(\d{4})-")
FRONTMATTER_KEYS = ("type", "title", "description")


def strip_code(text: str) -> str:
    """Drop fenced blocks and inline code so placeholders mentioned *about*
    the format (e.g. in backticks) are not mistaken for unfilled ones."""
    text = re.sub(r"^```.*?^```", "", text, flags=re.S | re.M)
    return re.sub(r"`[^`]*`", "", text)


def parse_frontmatter(text: str):
    """Return (dict of top-level key->value, body) or (None, text)."""
    if not text.startswith("---\n") and not text.startswith("---\r\n"):
        return None, text
    lines = text.splitlines()
    for i in range(1, len(lines)):
        if lines[i].strip() == "---":
            fm = {}
            for line in lines[1:i]:
                m = re.match(r"^([A-Za-z_]+):\s*(.*)$", line)
                if m:
                    fm[m.group(1)] = m.group(2).strip().strip('"').strip("'")
            return fm, "\n".join(lines[i + 1 :])
    return None, text


def link_targets(text: str):
    for raw in LINK_RE.findall(text):
        parsed = urlparse(raw)
        if parsed.scheme or parsed.netloc or raw.startswith("#"):
            continue
        target = unquote(parsed.path)
        if target:
            yield target


def resolve(base_dir: Path, target: str) -> Path:
    return (base_dir / target).resolve()


def main() -> int:
    bundle = Path(sys.argv[1] if len(sys.argv) > 1 else "foundation")
    if not bundle.is_dir():
        print(f"fallback-check: bundle directory not found: {bundle}", file=sys.stderr)
        return 1

    violations = []
    files = sorted(bundle.rglob("*.md"))
    by_path = {f.resolve(): f for f in files}
    root_index = bundle / "index.md"

    # --- per-file checks -------------------------------------------------
    texts = {}
    for path in files:
        rel = path.relative_to(bundle)
        text = path.read_text(encoding="utf-8")
        texts[path.resolve()] = text
        is_root_index = path == root_index
        is_index = path.name == "index.md"
        fm, body = parse_frontmatter(text)

        if is_root_index:
            if not fm or "okf_version" not in fm:
                violations.append(f"{rel}: root index.md must carry okf_version frontmatter")
        elif is_index:
            if fm:
                violations.append(f"{rel}: non-root index.md must not carry frontmatter (OKF reserved listing)")
        else:
            if fm is None:
                violations.append(f"{rel}: missing frontmatter block")
                fm = {}
            for key in FRONTMATTER_KEYS:
                value = fm.get(key, "")
                if not value:
                    violations.append(f"{rel}: frontmatter lacks a non-empty '{key}:'")
                elif "{{" in value or (value.startswith("<") and value.endswith(">")):
                    violations.append(f"{rel}: frontmatter '{key}:' still holds a template placeholder")
            if "timestamp" not in fm:
                violations.append(f"{rel}: frontmatter lacks 'timestamp:'")
            # Canonical serialization sorts tags (record/canonical.rs):
            # an unsorted flow list fails the real check's round-trip.
            tags_raw = fm.get("tags", "")
            if tags_raw.startswith("[") and tags_raw.endswith("]"):
                tags = [t.strip().strip('"').strip("'") for t in tags_raw[1:-1].split(",") if t.strip()]
                if tags != sorted(tags):
                    violations.append(f"{rel}: frontmatter 'tags:' not in canonical sorted order: {tags}")

        for m in PLACEHOLDER_RE.finditer(strip_code(body)):
            violations.append(f"{rel}: unfilled placeholder {m.group(0)!r} in body")

    # --- link resolution ---------------------------------------------------
    links_from = {}
    for path in files:
        rel = path.relative_to(bundle)
        targets = []
        for target in link_targets(texts[path.resolve()]):
            dest = resolve(path.parent, target)
            targets.append(dest)
            if not dest.exists():
                violations.append(f"{rel}: broken relative link -> {target}")
        links_from[path.resolve()] = targets

    # --- reachability from the root index (indexed or it doesn't exist) ----
    visited = set()
    queue = [root_index.resolve()] if root_index.exists() else []
    if not queue:
        violations.append("index.md: bundle root index missing")
    while queue:
        current = queue.pop(0)
        if current in visited:
            continue
        visited.add(current)
        for dest in links_from.get(current, []):
            candidate = dest / "index.md" if dest.is_dir() else dest
            candidate = candidate.resolve()
            if candidate in by_path and candidate not in visited:
                queue.append(candidate)
    for path in files:
        if path.resolve() not in visited:
            violations.append(
                f"{path.relative_to(bundle)}: orphan — not reachable from {root_index.relative_to(bundle)}"
            )

    # --- each record listed by its own directory's index -------------------
    for path in files:
        if path.name == "index.md":
            continue
        index = path.parent / "index.md"
        listed = links_from.get(index.resolve(), [])
        if path.resolve() not in listed:
            violations.append(
                f"{path.relative_to(bundle)}: not linked from its directory index ({index.relative_to(bundle)})"
            )

    # --- duplicate record numbers per directory ----------------------------
    seen = {}
    for path in files:
        m = NUMBER_RE.match(path.name)
        if m:
            key = (str(path.parent), m.group(1))
            if key in seen:
                violations.append(
                    f"{path.relative_to(bundle)}: duplicate record number {m.group(1)} "
                    f"(already used by {seen[key]})"
                )
            seen[key] = path.name

    if violations:
        print(f"fallback-check: {len(violations)} advisory violation(s) in {bundle}/:")
        for v in violations:
            print(f"  - {v}")
        print("fallback-check: ADVISORY ONLY — `living-docs check` (pinned binary) is the authority.")
        return 1

    print(f"fallback-check: OK — {len(files)} files, no advisory violations in {bundle}/.")
    print(f"fallback-check: ADVISORY ONLY — run `living-docs check {bundle}` with the pinned binary for the full gate.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
