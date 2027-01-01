#!/usr/bin/env bash
#
# bootstrap-gsd.sh — install every adopted GSD project at the version pinned
# in its single-home pin file under .agents/ (bump there, never here):
#   gsd-core.version   -> official installer, project-local (ADR 0003)
#   gsd-pi.version     -> pinned npm prefix install (ADR 0003)
#   gsd-path.version   -> official installer, project-local skills (ADR 0004)
#   gsd-atlas.version  -> pinned npm prefix install + `gsd-atlas init`
#   gsd-browser.version-> pinned npm install (native binary via postinstall)
#
# Per project (idempotent; --dry-run prints the plan, changes nothing):
#   Core:    npx @opengsd/gsd-core@<pin> --<runtime> --local, default claude;
#            repeat --core-runtime <name> for pi/codex/opencode/...
#   Pi:      npm prefix install; full postinstall first (downloads a native
#            browser binary), automatic --ignore-scripts fallback + warning.
#   Path:    npx @opengsd/gsd-path@<pin> --claude --local (16 skills into
#            the project runtime dir; Python >= 3.9 needed at runtime).
#   Atlas:   npm prefix install, then `gsd-atlas init` (user-scope MCP /
#            hooks / skills registration for detected hosts). Indexing
#            (build / resident host) requires Node >= 24.16.
#   Browser: npm prefix install; the postinstall downloads the native
#            binary (sha256-verified). Where release downloads are blocked
#            it falls back to the wrapper-only install + warning, unless
#            --browser-full is given (then failure is fatal).
#
# Generated install trees and GSD workflow state are gitignored (see
# .gitignore); re-running regenerates them from the pins. Each install is
# verified against its pin (payload VERSION file or `--version` output).
#
# Flags: --dry-run, --skip-core, --skip-pi, --skip-path, --skip-atlas,
#        --skip-browser, --core-runtime <name> (repeatable),
#        --pi-prefix <dir>, --atlas-prefix <dir>, --browser-prefix <dir>,
#        --pi-full, --browser-full.
# Env:   PI_PREFIX, ATLAS_PREFIX, BROWSER_PREFIX (defaults ~/.local/<tool>).
#
# Requires: Node.js + npm/npx. Declared engines: Core >= 24, Pi >= 22.19,
# Atlas >= 24.16 (indexing), Path installer >= 18.17, Browser >= 16.
# Older Nodes often still run the installers (observed); prefer declared.
#
# Adapted from camillanapoles/arena-pattern for this Bernstein workspace:
# bundle references point at foundation/, and the GSD Path payload
# VERSION location is whatever the pinned installer actually writes
# (verified at install time — see foundation/research/0001).
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

DRY_RUN=0
SKIP_CORE=0; SKIP_PI=0; SKIP_PATH=0; SKIP_ATLAS=0; SKIP_BROWSER=0
PI_FULL=0; BROWSER_FULL=0
CORE_RUNTIMES=(claude)
PI_PREFIX="${PI_PREFIX:-$HOME/.local/gsd-pi}"
ATLAS_PREFIX="${ATLAS_PREFIX:-$HOME/.local/gsd-atlas}"
BROWSER_PREFIX="${BROWSER_PREFIX:-$HOME/.local/gsd-browser}"

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-core) SKIP_CORE=1 ;;
    --skip-pi) SKIP_PI=1 ;;
    --skip-path) SKIP_PATH=1 ;;
    --skip-atlas) SKIP_ATLAS=1 ;;
    --skip-browser) SKIP_BROWSER=1 ;;
    --pi-full) PI_FULL=1 ;;
    --browser-full) BROWSER_FULL=1 ;;
    --core-runtime)
      [ $# -ge 2 ] || { echo "bootstrap-gsd: --core-runtime needs a value" >&2; exit 2; }
      if [ "${CORE_RUNTIMES[*]}" = "claude" ] && [ "${#CORE_RUNTIMES[@]}" = 1 ]; then
        CORE_RUNTIMES=("$2")
      else
        CORE_RUNTIMES+=("$2")
      fi
      shift ;;
    --pi-prefix)
      [ $# -ge 2 ] || { echo "bootstrap-gsd: --pi-prefix needs a value" >&2; exit 2; }
      PI_PREFIX="$2"; shift ;;
    --atlas-prefix)
      [ $# -ge 2 ] || { echo "bootstrap-gsd: --atlas-prefix needs a value" >&2; exit 2; }
      ATLAS_PREFIX="$2"; shift ;;
    --browser-prefix)
      [ $# -ge 2 ] || { echo "bootstrap-gsd: --browser-prefix needs a value" >&2; exit 2; }
      BROWSER_PREFIX="$2"; shift ;;
    -h|--help) sed -n '2,32p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "bootstrap-gsd: unknown flag: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

read_pin() { # $1 = pin file -> PIN_TAG / PIN_VER
  PIN_TAG="$(head -n 1 "$1" | tr -d '[:space:]')"
  PIN_VER="${PIN_TAG#v}"
}

note() { printf 'bootstrap-gsd: %s\n' "$*"; }
warn() { printf 'bootstrap-gsd: WARNING: %s\n' "$*" >&2; }
plan() { if [ "$DRY_RUN" = 1 ]; then printf '[dry-run] %s\n' "$*"; else printf 'bootstrap-gsd: %s\n' "$*"; fi; }

command -v npx >/dev/null 2>&1 || { echo "bootstrap-gsd: npx not found — install Node.js >= 24 (see foundation/research/0001-arena-pattern-harness-survey.md)" >&2; exit 2; }
command -v npm >/dev/null 2>&1 || { echo "bootstrap-gsd: npm not found — install Node.js >= 24" >&2; exit 2; }
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
if [ "$NODE_MAJOR" -lt 24 ] 2>/dev/null; then
  warn "Node $(node --version 2>/dev/null) < 24: GSD Core declares >=24 and GSD Atlas indexing needs >=24.16 (installs observed working on 22; prefer declared versions)"
fi

# --- 1. GSD Core (official installer, project-local) -------------------------
if [ "$SKIP_CORE" = 0 ]; then
  read_pin .agents/gsd-core.version
  note "GSD Core pin: $PIN_TAG (package @opengsd/gsd-core@$PIN_VER)"
  for rt in "${CORE_RUNTIMES[@]}"; do
    plan "installing GSD Core $PIN_VER for runtime '$rt' (local): npx --yes @opengsd/gsd-core@$PIN_VER --$rt --local"
    if [ "$DRY_RUN" = 0 ]; then
      npx --yes "@opengsd/gsd-core@$PIN_VER" "--$rt" --local
    fi
  done
  if [ "$DRY_RUN" = 0 ]; then
    for rt in "${CORE_RUNTIMES[@]}"; do
      case "$rt" in
        claude)
          have="$(cat .claude/gsd-core/VERSION 2>/dev/null || echo '')"
          if [ "$have" = "$PIN_VER" ]; then
            note "verified GSD Core claude-local payload VERSION == $PIN_VER"
          else
            warn "GSD Core claude-local VERSION is '$have', expected '$PIN_VER' — check .claude/gsd-core/"
          fi ;;
        *) note "runtime '$rt' installed; manifest-based verification is runtime-specific, see foundation/research/0001-arena-pattern-harness-survey.md" ;;
      esac
    done
  fi
else
  note "skipping GSD Core (--skip-core)"
fi

# --- 2. GSD Pi (pinned npm prefix install) ------------------------------------
if [ "$SKIP_PI" = 0 ]; then
  read_pin .agents/gsd-pi.version
  note "GSD Pi pin: $PIN_TAG (package @opengsd/gsd-pi@$PIN_VER), prefix: $PI_PREFIX"
  plan "installing GSD Pi $PIN_VER: npm install -g --prefix $PI_PREFIX @opengsd/gsd-pi@$PIN_VER"
  if [ "$DRY_RUN" = 0 ]; then
    if ! npm install -g --prefix "$PI_PREFIX" --no-audit --no-fund "@opengsd/gsd-pi@$PIN_VER"; then
      if [ "$PI_FULL" = 1 ]; then
        echo "bootstrap-gsd: full GSD Pi install failed (--pi-full) — needs GitHub release access for its browser binary" >&2
        exit 1
      fi
      warn "full GSD Pi install failed (postinstall native-binary download blocked?) — retrying with --ignore-scripts (browser features degraded; see research 0003)"
      # A retry over the failed attempt leaves dist/bootstrap.js
      # non-executable (exit 126 on `gsd`): clean the package dir first.
      rm -rf "$PI_PREFIX/lib/node_modules/@opengsd/gsd-pi"
      npm install -g --prefix "$PI_PREFIX" --no-audit --no-fund --ignore-scripts "@opengsd/gsd-pi@$PIN_VER"
    fi
    [ -f "$PI_PREFIX/lib/node_modules/@opengsd/gsd-pi/dist/bootstrap.js" ] && \
      chmod +x "$PI_PREFIX/lib/node_modules/@opengsd/gsd-pi/dist/bootstrap.js" || true
    have="$("$PI_PREFIX/bin/gsd" --version 2>/dev/null | tail -n 1 | tr -d '[:space:]')"
    if [ "$have" = "$PIN_VER" ]; then
      note "verified: $PI_PREFIX/bin/gsd --version == $PIN_VER"
    else
      warn "gsd --version reported '$have', expected '$PIN_VER'"
      exit 1
    fi
    case ":$PATH:" in
      *":$PI_PREFIX/bin:"*) ;;
      *) warn "$PI_PREFIX/bin is not on PATH — add it to run 'gsd'" ;;
    esac
  fi
else
  note "skipping GSD Pi (--skip-pi)"
fi

# --- 3. GSD Path (official installer, project-local skills) -------------------
if [ "$SKIP_PATH" = 0 ]; then
  read_pin .agents/gsd-path.version
  note "GSD Path pin: $PIN_TAG (package @opengsd/gsd-path@$PIN_VER)"
  if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' \
      || warn "python3 < 3.9: GSD Path contracts/helpers need Python >= 3.9 at runtime"
  else
    warn "python3 not found: GSD Path needs Python >= 3.9 at runtime"
  fi
  plan "installing GSD Path $PIN_VER skills (claude, local): npx --yes @opengsd/gsd-path@$PIN_VER --claude --local"
  if [ "$DRY_RUN" = 0 ]; then
    npx --yes "@opengsd/gsd-path@$PIN_VER" --claude --local
    have="$(cat .claude/skills/path/VERSION 2>/dev/null || echo '')"
    if [ "$have" = "$PIN_VER" ]; then
      note "verified GSD Path claude-local VERSION == $PIN_VER (doctor in research 0004)"
    else
      warn "GSD Path VERSION is '$have', expected '$PIN_VER' — check .claude/skills/path/"
    fi
  fi
else
  note "skipping GSD Path (--skip-path)"
fi

# --- 4. GSD Atlas (pinned npm prefix install + init registration) -------------
if [ "$SKIP_ATLAS" = 0 ]; then
  read_pin .agents/gsd-atlas.version
  note "GSD Atlas pin: $PIN_TAG (package @opengsd/gsd-atlas@$PIN_VER), prefix: $ATLAS_PREFIX [ALPHA]"
  plan "installing GSD Atlas $PIN_VER: npm install -g --prefix $ATLAS_PREFIX @opengsd/gsd-atlas@$PIN_VER"
  if [ "$DRY_RUN" = 0 ]; then
    npm install -g --prefix "$ATLAS_PREFIX" --no-audit --no-fund "@opengsd/gsd-atlas@$PIN_VER"
    out="$("$ATLAS_PREFIX/bin/gsd-atlas" --version 2>&1 | head -n 1)"
    case "$out" in
      *"$PIN_VER"*) note "verified: gsd-atlas --version matches pin ($out)" ;;
      *) warn "gsd-atlas --version reported '$out', expected pin $PIN_VER"; exit 1 ;;
    esac
    plan "registering Atlas for detected hosts: $ATLAS_PREFIX/bin/gsd-atlas init (MCP + hooks + skills, user scope)"
    "$ATLAS_PREFIX/bin/gsd-atlas" init >/dev/null 2>&1 \
      || warn "gsd-atlas init failed or found no host — run 'gsd-atlas init --dry-run' to preview (see research 0005)"
    note "Atlas indexing (\`gsd-atlas build\`) requires Node >= 24.16 on the host that runs it"
    case ":$PATH:" in
      *":$ATLAS_PREFIX/bin:"*) ;;
      *) warn "$ATLAS_PREFIX/bin is not on PATH — add it to run 'gsd-atlas'" ;;
    esac
  fi
else
  note "skipping GSD Atlas (--skip-atlas)"
fi

# --- 5. GSD Browser (pinned npm install; native binary via postinstall) -------
if [ "$SKIP_BROWSER" = 0 ]; then
  read_pin .agents/gsd-browser.version
  note "GSD Browser pin: $PIN_TAG (package @opengsd/gsd-browser@$PIN_VER), prefix: $BROWSER_PREFIX"
  plan "installing GSD Browser $PIN_VER: npm install -g --prefix $BROWSER_PREFIX @opengsd/gsd-browser@$PIN_VER"
  if [ "$DRY_RUN" = 0 ]; then
    if ! npm install -g --prefix "$BROWSER_PREFIX" --no-audit --no-fund "@opengsd/gsd-browser@$PIN_VER"; then
      if [ "$BROWSER_FULL" = 1 ]; then
        echo "bootstrap-gsd: full GSD Browser install failed (--browser-full) — needs GitHub release access for the native binary" >&2
        exit 1
      fi
      warn "full GSD Browser install failed (native-binary download blocked?) — retrying with --ignore-scripts (wrapper only, binary missing; see research 0006)"
      rm -rf "$BROWSER_PREFIX/lib/node_modules/@opengsd/gsd-browser"
      npm install -g --prefix "$BROWSER_PREFIX" --no-audit --no-fund --ignore-scripts "@opengsd/gsd-browser@$PIN_VER"
    fi
    native="$BROWSER_PREFIX/lib/node_modules/@opengsd/gsd-browser/bin/gsd-browser-bin"
    if [ -x "$native" ]; then
      out="$("$BROWSER_PREFIX/bin/gsd-browser" --version 2>&1 | head -n 1)"
      case "$out" in
        *"$PIN_VER"*) note "verified: gsd-browser --version matches pin ($out)" ;;
        *) warn "gsd-browser --version reported '$out', expected pin $PIN_VER" ;;
      esac
    else
      warn "native gsd-browser binary missing (wrapper-only install) — re-run with release access, or see issue 0003"
      [ "$BROWSER_FULL" = 1 ] && exit 1 || true
    fi
    case ":$PATH:" in
      *":$BROWSER_PREFIX/bin:"*) ;;
      *) warn "$BROWSER_PREFIX/bin is not on PATH — add it to run 'gsd-browser'" ;;
    esac
  fi
else
  note "skipping GSD Browser (--skip-browser)"
fi

if [ "$DRY_RUN" = 1 ]; then
  note "dry-run complete — nothing was installed"
else
  note "done. Restart your runtime to pick up the GSD commands/skills, then see AGENTS.md."
fi
