#!/usr/bin/env bash
# verify-gsd.sh — pin-vs-installed matrix for the Living Docs lib + five GSD tools (ADR 0005/0006).
#
# Reads the single-home pins under .agents/ and compares each against
# the installed artifact in this environment (main carries both libs in
# the same pattern: single-home pin, bootstrap script, this matrix):
#   Core    .claude/gsd-core/VERSION            (project-local install)
#   Path    .claude/skills/gsd-path/VERSION     (project-local install)
#   Pi      $PI_PREFIX/bin/gsd --version        (default ~/.local/gsd-pi)
#   Atlas   $ATLAS_PREFIX/bin/gsd-atlas --version (default ~/.local/gsd-atlas)
#   Browser $BROWSER_PREFIX/bin/gsd-browser --version (default ~/.local/gsd-browser)
#   Living Docs binary on PATH, ~/.local/bin, or target/release
#
# Statuses: OK (installed == pin) · MISSING (not installed — on-demand
# doctrine: warning only) · MISMATCH (installed but wrong version: fail)
# · DEGRADED (Browser wrapper present, native binary missing: fail unless
# GSD_ALLOW_BROWSER_WRAPPER=1). Exit 1 iff any MISMATCH/DEGRADED.
# Install with scripts/bootstrap-gsd.sh. See foundation/research/0001.
set -u

cd "$(dirname "$0")/.." || exit 2
PI_PREFIX="${PI_PREFIX:-$HOME/.local/gsd-pi}"
ATLAS_PREFIX="${ATLAS_PREFIX:-$HOME/.local/gsd-atlas}"
BROWSER_PREFIX="${BROWSER_PREFIX:-$HOME/.local/gsd-browser}"
ALLOW_WRAPPER="${GSD_ALLOW_BROWSER_WRAPPER:-0}"

fail=0
pin_of() { head -n 1 ".agents/$1.version" 2>/dev/null | tr -d '[:space:]'; }

disp() { case "$1" in gsd-*) printf '%s' "${1#gsd-}" ;; *) printf '%s' "$1" ;; esac; }
hint() { if [ "$1" = "living-docs" ]; then printf 'scripts/bootstrap-living-docs.sh'; else printf 'scripts/bootstrap-gsd.sh'; fi; }
report() { # tool pin installed status
  printf '  %-8s pin=%-18s installed=%-24s %s\n' "$(disp "$1")" "$2" "$3" "$4"
}

check_file() { # tool pinfile-path
  local tool="$1" path="$2" pin have
  pin="$(pin_of "$tool")"; pin="${pin#v}"
  if [ -f "$path" ]; then
    have="$(tr -d '[:space:]' < "$path")"
    if [ "$have" = "$pin" ]; then report "$tool" "$pin" "$have" "OK";
    else report "$tool" "$pin" "$have" "MISMATCH"; fail=1; fi
  else
    report "$tool" "$pin" "-" "MISSING (install on demand: $(hint "$tool"))"
  fi
}

check_cli() { # tool bin-path
  local tool="$1" bin="$2" pin out
  pin="$(pin_of "$tool")"; pin="${pin#v}"
  if [ -x "$bin" ]; then
    out="$("$bin" --version 2>&1 | head -n 1)"
    case "$out" in
      *"$pin"*) report "$tool" "$pin" "$out" "OK" ;;
      *"native binary is missing"*)
        if [ "$ALLOW_WRAPPER" = "1" ]; then
          report "$tool" "$pin" "wrapper-only" "DEGRADED (allowed by env)"
        else
          report "$tool" "$pin" "wrapper-only" "DEGRADED (native binary missing)"; fail=1
        fi ;;
      *) report "$tool" "$pin" "$out" "MISMATCH"; fail=1 ;;
    esac
  else
    report "$tool" "$pin" "-" "MISSING (install on demand: $(hint "$tool"))"
  fi
}

LD_BIN=""
if command -v living-docs >/dev/null 2>&1; then LD_BIN="$(command -v living-docs)";
elif [ -x "$HOME/.local/bin/living-docs" ]; then LD_BIN="$HOME/.local/bin/living-docs";
elif [ -x "target/release/living-docs" ]; then LD_BIN="target/release/living-docs"; fi

echo "Lib pin-vs-installed matrix (Living Docs + GSD x5, ADR 0005/0006):"
check_file gsd-core  ".claude/gsd-core/VERSION"
check_cli  gsd-pi    "$PI_PREFIX/bin/gsd"
check_file gsd-path  ".claude/skills/gsd-path/VERSION"
check_cli  gsd-atlas "$ATLAS_PREFIX/bin/gsd-atlas"
check_cli  gsd-browser "$BROWSER_PREFIX/bin/gsd-browser"
check_cli  living-docs "${LD_BIN:-/nonexistent/living-docs}"

if [ "$fail" = 1 ]; then
  echo "verify-gsd: FAIL — fix mismatches/degradation (re-run scripts/bootstrap-gsd.sh at the pins) or set GSD_ALLOW_BROWSER_WRAPPER=1 where the sandbox egress is a known cause."
  exit 1
fi
echo "verify-gsd: OK — every present install matches its pin."
exit 0
