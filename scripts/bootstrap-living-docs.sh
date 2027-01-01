#!/usr/bin/env bash
#
# bootstrap-living-docs.sh — install/refresh/verify Living Docs for this
# Bernstein workspace from the single pin in .agents/living-docs.version.
# Adapted from camillanapoles/arena-pattern (see foundation/adr/0001):
# the Living Docs bundle is foundation/ (LIVING_DOCS_BUNDLE), NOT docs/ —
# docs/ is Bernstein's MkDocs site in this repository.
#
# What it does (idempotent):
#   1. Verifies the vendored skill corpus under .agents/skills/ (plural).
#      --refresh-skills re-vendors it from the pinned upstream tag
#      (excluding upstream tests/ fixtures, which no harness loads).
#   2. Materialises governance hooks as upstream
#      `living-docs manage install hooks` does: .living-docs/hooks/*,
#      SessionStart/PostToolUse wiring in .claude/settings.json
#      (LIVING_DOCS_BUNDLE=foundation), the
#      `foundation/**/index.md merge=union` line in .gitattributes, and
#      `core.hooksPath=.githooks`. Without the binary it copies the
#      identical vendored hook scripts and merges settings the same way.
#      This repo's .githooks/pre-commit is a COMPOSITE (living-docs gate
#      plus delegation to the pre-commit framework shim); the bootstrap
#      never overwrites it. CLAUDE.md is a generated regular file in this
#      repo (not a symlink): the bootstrap leaves it untouched.
#   3. Installs the pinned `living-docs` binary onto PATH (never committed)
#      via the first channel that works: sha256-verified release asset,
#      npm package, or Cargo build from the pinned source. --skip-binary
#      skips this step.
#   4. Verifies the bundle: full `living-docs check foundation` when the
#      binary is available, else the advisory
#      `scripts/check-bundle-fallback.py foundation`.
#
# Flags: --dry-run (print the plan, change nothing, no network),
#        --skip-binary, --refresh-skills, -h/--help.
# Env:   LIVING_DOCS_BIN_DIR (default ~/.local/bin),
#        LIVING_DOCS_BUNDLE (default foundation).
#
# Rationale: foundation/adr/0001 (bundle placement) and foundation/adr/0002
# (fail-open enforcement). Restricted environments (e.g. sandboxes blocking
# the release-asset host) are expected: every network step degrades to a
# clear notice and the harness remains fully usable offline.
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# Living Docs bundle root (the decision-memory tree). Bernstein's docs/
# is the MkDocs site, so the bundle lives at foundation/ by default;
# override with LIVING_DOCS_BUNDLE only if the bundle ever moves.
BUNDLE="${LIVING_DOCS_BUNDLE:-foundation}"

DRY_RUN=0
SKIP_BINARY=0
REFRESH_SKILLS=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --skip-binary) SKIP_BINARY=1 ;;
    --refresh-skills) REFRESH_SKILLS=1 ;;
    -h|--help) sed -n '2,32p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "bootstrap: unknown flag: $arg (try --help)" >&2; exit 2 ;;
  esac
done

PIN_FILE=".agents/living-docs.version"
[ -f "$PIN_FILE" ] || { echo "bootstrap: pin file not found: $PIN_FILE" >&2; exit 2; }
TAG="$(head -n 1 "$PIN_FILE" | tr -d '[:space:]')"
VERSION="${TAG#v}"
BIN_DIR="${LIVING_DOCS_BIN_DIR:-$HOME/.local/bin}"
SKILLS=(living-docs living-docs-drift okf-knowledge-format research-artifacts)

note() { printf 'bootstrap: %s\n' "$*"; }
warn() { printf 'bootstrap: WARNING: %s\n' "$*" >&2; }
plan() { if [ "$DRY_RUN" = 1 ]; then printf '[dry-run] %s\n' "$*"; else printf 'bootstrap: %s\n' "$*"; fi; }
run() { if [ "$DRY_RUN" = 1 ]; then plan "would run: $*"; else "$@"; fi; }

resolve_bin() {
  if command -v living-docs >/dev/null 2>&1; then command -v living-docs;
  elif [ -x "$BIN_DIR/living-docs" ]; then printf '%s' "$BIN_DIR/living-docs";
  elif [ -x "$ROOT/target/release/living-docs" ]; then printf '%s' "$ROOT/target/release/living-docs";
  fi
}

asset_triple() {
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) printf 'x86_64-unknown-linux-gnu' ;;
    Linux-aarch64|Linux-arm64) printf 'aarch64-unknown-linux-gnu' ;;
    Darwin-arm64) printf 'aarch64-apple-darwin' ;;
    Darwin-x86_64) printf 'x86_64-apple-darwin' ;;
    *) return 1 ;;
  esac
}

# --- 0. plan ---------------------------------------------------------------
note "pin: $TAG (from $PIN_FILE); repo: $ROOT"
if [ "$DRY_RUN" = 1 ]; then
  plan "no files will be changed and no network will be used"
fi

# --- 1. vendored corpus ------------------------------------------------------
missing=0
for s in "${SKILLS[@]}"; do
  if [ ! -f ".agents/skills/$s/SKILL.md" ]; then
    warn "vendored skill missing: .agents/skills/$s/SKILL.md"
    missing=1
  fi
done
if [ "$missing" = 1 ] && [ "$REFRESH_SKILLS" = 0 ]; then
  warn "run with --refresh-skills to re-vendor the corpus from tag $TAG"
fi

if [ "$REFRESH_SKILLS" = 1 ]; then
  TMP_CLONE="$(mktemp -d)"
  trap 'rm -rf "$TMP_CLONE"' EXIT
  plan "cloning pinned source $TAG into a temp dir"
  if [ "$DRY_RUN" = 0 ]; then
    git clone --quiet --depth 1 --branch "$TAG" \
      https://github.com/ejklock/living-docs-skill.git "$TMP_CLONE/upstream"
    for s in "${SKILLS[@]}"; do
      rm -rf ".agents/skills/$s"
      cp -R "$TMP_CLONE/upstream/skills/$s" ".agents/skills/$s"
      rm -rf ".agents/skills/$s/tests"
    done
    note "re-vendored .agents/skills from $TAG (upstream tests/ excluded)"
    note "review with: git status --porcelain .agents/skills"
  fi
fi

# --- 2. binary (needed before hooks so the canonical installer can run) -----
BIN="$(resolve_bin)"
if [ -n "$BIN" ]; then
  note "living-docs binary already available: $BIN ($("$BIN" --version 2>/dev/null || echo 'version unknown'))"
elif [ "$SKIP_BINARY" = 1 ]; then
  warn "no binary and --skip-binary given: hooks will be copied from the vendored corpus; bundle falls back to the advisory checker"
elif [ "$DRY_RUN" = 1 ]; then
  plan "would install pinned binary $TAG into $BIN_DIR (release asset -> npm -> cargo)"
else
  TMP_BIN="$(mktemp -d)"
  installed=""
  # Channel 1: sha256-verified release asset.
  if triple="$(asset_triple)"; then
    asset="living-docs-$triple"
    base="https://github.com/ejklock/living-docs-skill/releases/download/$TAG"
    if curl -fsSL -o "$TMP_BIN/$asset" "$base/$asset" \
       && curl -fsSL -o "$TMP_BIN/$asset.sha256" "$base/$asset.sha256" \
       && (cd "$TMP_BIN" && sha256sum -c "$asset.sha256" >/dev/null 2>&1 \
           || python3 -c "import hashlib,sys; exp=open(sys.argv[2]).read().split()[0]; act=hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest(); sys.exit(0 if exp==act else 1)" "$TMP_BIN/$asset" "$TMP_BIN/$asset.sha256"); then
      mkdir -p "$BIN_DIR"
      cp "$TMP_BIN/$asset" "$BIN_DIR/living-docs"
      chmod +x "$BIN_DIR/living-docs"
      installed="$BIN_DIR/living-docs"
      note "installed $installed from release asset $asset (sha256 verified)"
    else
      warn "release-asset channel failed (asset host unreachable here?)"
    fi
  fi
  # Channel 2: npm shim (downloads the same asset; needs Node >= 18).
  # The shim only fetches the real binary on first run, so a successful
  # npm install proves nothing in egress-restricted environments: probe
  # `--version` and treat a non-running shim as a failed channel
  # (observed in this workspace's sandbox, 2027-01-01 — the fetch fails
  # and the shim must not shadow the offline fallback).
  if [ -z "$installed" ] && command -v npm >/dev/null 2>&1; then
    if npm install -g "@ejklock/living-docs@$VERSION" >/dev/null 2>&1; then
      candidate="$(command -v living-docs || true)"
      if [ -n "$candidate" ] && "$candidate" --version >/dev/null 2>&1; then
        installed="$candidate"
        note "installed $installed via npm (@ejklock/living-docs@$VERSION, probe OK)"
      else
        warn "npm shim installed but does not run here (asset fetch blocked?) — removing it and falling through"
        npm uninstall -g "@ejklock/living-docs" >/dev/null 2>&1 || true
        [ -n "$candidate" ] && rm -f "$candidate"
        hash -r 2>/dev/null || true
      fi
    else
      warn "npm channel failed"
    fi
  fi
  # Channel 3: Cargo build from the pinned source (slow; needs a toolchain).
  if [ -z "$installed" ] && command -v cargo >/dev/null 2>&1; then
    TMP_SRC="$(mktemp -d)"
    if git clone --quiet --depth 1 --branch "$TAG" \
         https://github.com/ejklock/living-docs-skill.git "$TMP_SRC/upstream" \
       && cargo build --release --quiet --manifest-path "$TMP_SRC/upstream/cli/Cargo.toml"; then
      mkdir -p "$BIN_DIR"
      cp "$TMP_SRC/upstream/target/release/living-docs" "$BIN_DIR/living-docs" 2>/dev/null \
        || cp "$TMP_SRC/upstream/cli/../../target/release/living-docs" "$BIN_DIR/living-docs"
      chmod +x "$BIN_DIR/living-docs"
      installed="$BIN_DIR/living-docs"
      note "installed $installed via cargo build from $TAG"
    else
      warn "cargo channel failed"
    fi
    rm -rf "$TMP_SRC"
  fi
  rm -rf "$TMP_BIN"
  if [ -z "$installed" ]; then
    warn "no binary installed by any channel (asset -> npm -> cargo)."
    warn "continuing offline: vendored skills + advisory checker remain usable; CI gates with the real check."
    warn "to install later, re-run without --skip-binary on a machine with GitHub release access (or cargo)."
  else
    case ":$PATH:" in
      *":$BIN_DIR:"*) ;;
      *) warn "$BIN_DIR is not on PATH — add it, or the hooks will not find the binary" ;;
    esac
  fi
  BIN="$(resolve_bin)"
fi

# --- 3. hooks materialisation --------------------------------------------------
# Prefer the binary installer; if it fails at runtime (e.g. a shim whose
# asset fetch is blocked), fall back to the vendored corpus copy instead
# of aborting the bootstrap.
HOOKS_VIA_BIN=0
if [ -n "$BIN" ] && [ "$SKIP_BINARY" = 0 ]; then
  if [ "$DRY_RUN" = 1 ]; then
    plan "would run: $BIN manage install hooks --docs-dir $BUNDLE"
    HOOKS_VIA_BIN=1
  elif "$BIN" manage install hooks --docs-dir "$BUNDLE"; then
    note "hooks materialised via living-docs manage install hooks"
    HOOKS_VIA_BIN=1
  else
    warn "binary install-hooks failed — falling back to the vendored corpus copy"
  fi
fi
if [ "$HOOKS_VIA_BIN" = 0 ]; then
  plan "materialising hooks from vendored corpus (binary installer unavailable)"
  if [ "$DRY_RUN" = 0 ]; then
    mkdir -p .living-docs/hooks .githooks .claude
    cp .agents/skills/living-docs/hooks/session-context.sh .living-docs/hooks/session-context.sh
    cp .agents/skills/living-docs/hooks/decision-prompt.sh .living-docs/hooks/decision-prompt.sh
    # .githooks/pre-commit in this repo is a composite hook (living-docs
    # gate + pre-commit framework delegation, foundation/adr/0002): seed
    # it from the vendored corpus only when absent, never overwrite it.
    if [ ! -e .githooks/pre-commit ]; then
      cp .agents/skills/living-docs/hooks/pre-commit .githooks/pre-commit
    else
      note "keeping existing .githooks/pre-commit (composite hook)"
    fi
    chmod +x .living-docs/hooks/*.sh .githooks/pre-commit
    python3 - "$BUNDLE" <<'PY'
import json
import sys
from pathlib import Path

bundle = sys.argv[1] if len(sys.argv) > 1 else "foundation"

path = Path(".claude/settings.json")
settings = {}
if path.exists():
    settings = json.loads(path.read_text(encoding="utf-8") or "{}")
hooks = settings.setdefault("hooks", {})

def entry(script, matcher=None):
    e = {"hooks": [{"type": "command",
                    "command": f'LIVING_DOCS_BUNDLE={bundle} "$CLAUDE_PROJECT_DIR"/.living-docs/hooks/{script}'}]}
    if matcher:
        e = {"matcher": matcher, **e}
    return e

def strip(entries):
    out = []
    for e in entries or []:
        cmds = [h.get("command", "") for h in e.get("hooks", [])]
        if any(".living-docs/hooks/" in c for c in cmds):
            continue
        out.append(e)
    return out

hooks["SessionStart"] = strip(hooks.get("SessionStart")) + [entry("session-context.sh")]
hooks["PostToolUse"] = strip(hooks.get("PostToolUse")) + [entry("decision-prompt.sh", "Edit|Write")]
path.write_text(json.dumps(settings, indent=2) + "\n", encoding="utf-8")
print("bootstrap: wired .claude/settings.json (SessionStart + PostToolUse)")
PY
  fi
fi

# .gitattributes union line (upstream install hooks also maintains this).
ATTRIBUTES_LINE="$BUNDLE/**/index.md merge=union"
if [ -f .gitattributes ] && grep -qxF "$ATTRIBUTES_LINE" .gitattributes; then
  note ".gitattributes already carries the union line"
else
  plan "ensuring .gitattributes carries: $ATTRIBUTES_LINE"
  if [ "$DRY_RUN" = 0 ]; then
    if [ -s .gitattributes ] && [ -n "$(tail -c 1 .gitattributes)" ]; then printf '\n' >> .gitattributes; fi
    printf '%s\n' "$ATTRIBUTES_LINE" >> .gitattributes
  fi
fi

# CLAUDE.md -> AGENTS.md symlink (one home for the hard rules).
if [ -L CLAUDE.md ] || [ ! -e CLAUDE.md ]; then
  run ln -sfn AGENTS.md CLAUDE.md
else
  warn "CLAUDE.md exists as a regular file (generated by bernstein agents-md sync); leaving it untouched"
fi

# Arm the git hooks path (local git config; the session hook also does this).
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  run git config core.hooksPath .githooks
fi

# --- 4. verify ------------------------------------------------------------------
if [ "$DRY_RUN" = 1 ]; then
  BIN="$(resolve_bin)"
  if [ -n "$BIN" ]; then plan "would run: $BIN check $BUNDLE"; else plan "would run: python3 scripts/check-bundle-fallback.py $BUNDLE (no binary)"; fi
  note "dry-run complete — nothing was changed"
  exit 0
fi

if [ -n "$BIN" ] && "$BIN" --version >/dev/null 2>&1; then
  note "verifying bundle with the real gate: $BIN check $BUNDLE"
  exec "$BIN" check "$BUNDLE"
fi
[ -n "$BIN" ] && warn "resolved binary $BIN does not run here — falling back to the advisory checker"

warn "binary unavailable — verifying with the ADVISORY fallback checker (foundation/adr/0002)"
if command -v python3 >/dev/null 2>&1; then
  exec python3 scripts/check-bundle-fallback.py "$BUNDLE"
fi
warn "python3 also unavailable: bundle NOT verified. Install the pinned binary per foundation/adr/0001 and run: living-docs check $BUNDLE"
exit 0
