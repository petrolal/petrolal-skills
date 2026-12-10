#!/usr/bin/env bash
# Link the skills in this repo into the skill roots other agents read, so the
# same skills are reachable from Codex and Antigravity. Claude Code reads them
# through the plugin; this script is the best-effort export (ADR 0006).
#
#   scripts/install-local.sh                  # ~/.agents/skills and ~/.codex/skills
#   scripts/install-local.sh --dry-run        # show what would change, create nothing
#   scripts/install-local.sh --uninstall      # remove only links pointing back here
#   scripts/install-local.sh --targets agents
#   scripts/install-local.sh --targets agents,codex,gemini
#   scripts/install-local.sh --root /tmp/x   # override the root (single target only)
#
# Targets: agents = ~/.agents/skills, codex = ~/.codex/skills,
#          gemini = ~/.gemini/config/skills (Antigravity's global root).
#
# Claude Code is deliberately NOT a target. Its skills arrive through the plugin
# (or through ~/.claude/skills); doing both loads every skill twice.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGETS="agents,codex"
DRY=0
UNINSTALL=0
OVERRIDE_ROOT=""

usage() {
  cat <<'USAGE'
usage: install-local.sh [--dry-run] [--uninstall] [--targets a,b] [--root PATH]

  --targets LIST   agents, codex, gemini (default: agents,codex)
  --root PATH      override the destination root (one target only)
  --dry-run        print the plan, change nothing
  --uninstall      remove links that point back into this repo
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --targets)   TARGETS="${2:?--targets needs a value}"; shift 2 ;;
    --root)      OVERRIDE_ROOT="${2:?--root needs a value}"; shift 2 ;;
    --dry-run)   DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

target_path() {
  case "$1" in
    agents) echo "${OVERRIDE_ROOT:-$HOME/.agents/skills}" ;;
    codex)  echo "${OVERRIDE_ROOT:-$HOME/.codex/skills}" ;;
    gemini) echo "${OVERRIDE_ROOT:-$HOME/.gemini/config/skills}" ;;
    *) echo "unknown target: $1" >&2; exit 2 ;;
  esac
}

# --- discover skills ---------------------------------------------------------
mapfile -t SKILL_DIRS < <(find "$ROOT/skills" -type f -name SKILL.md -printf '%h\n' | sort)
if [ ${#SKILL_DIRS[@]} -eq 0 ]; then
  echo "no skills found under $ROOT/skills" >&2
  exit 1
fi

declare -A SRC
mapfile -t NAMES < <(
  for d in "${SKILL_DIRS[@]}"; do basename "$d"; done | sort
)
for d in "${SKILL_DIRS[@]}"; do
  n="$(basename "$d")"
  if [ -n "${SRC[$n]:-}" ]; then
    echo "error: two skills share the name '$n' (${SRC[$n]} and $d);" >&2
    echo "       the target roots are flat, so names must be unique" >&2
    exit 1
  fi
  SRC[$n]="$d"
done

# --- one target --------------------------------------------------------------
# A link is ours if its raw target is the repo dir, or it resolves to the same
# real path (which also catches a link whose target moved).
is_ours() {
  [ -L "$1" ] || return 1
  [ "$(readlink "$1")" = "$2" ] && return 0
  [ "$(readlink -f "$2" 2>/dev/null)" = "$(readlink -f "$1" 2>/dev/null)" ]
}

linked=0; removed=0; skipped=0

for t in ${TARGETS//,/ }; do
  dest="$(target_path "$t")"

  if [ "$UNINSTALL" = 1 ]; then
    [ -d "$dest" ] || continue
    for n in "${NAMES[@]}"; do
      lp="$dest/$n"
      if is_ours "$lp" "${SRC[$n]}"; then
        if [ "$DRY" = 1 ]; then
          echo "would remove  $lp"
        else
          rm "$lp"; echo "removed  $lp"
        fi
        removed=$((removed + 1))
      fi
    done
    continue
  fi

  if [ "$DRY" != 1 ]; then mkdir -p "$dest"; fi
  for n in "${NAMES[@]}"; do
    src="${SRC[$n]}"
    lp="$dest/$n"
    if [ -L "$lp" ]; then
      if is_ours "$lp" "$src"; then
        echo "ok            $lp"
      else
        echo "conflict      $lp -> $(readlink "$lp") (not this repo, left alone)" >&2
        skipped=$((skipped + 1))
      fi
      continue
    fi
    if [ -e "$lp" ]; then
      echo "conflict      $lp exists and is not a symlink (left alone)" >&2
      skipped=$((skipped + 1))
      continue
    fi
    if [ "$DRY" = 1 ]; then
      echo "would link    $lp -> $src"
    else
      ln -s "$src" "$lp"
      echo "linked        $lp -> $src"
    fi
    linked=$((linked + 1))
  done
done

# --- report ------------------------------------------------------------------
if [ "$UNINSTALL" = 1 ]; then
  printf '\n%d removed, %d not from this repo and left alone.\n' "$removed" "$skipped"
else
  printf '\n%d linked, %d skipped.%s\n' "$linked" "$skipped" \
    "$([ "$DRY" = 1 ] && echo ' (dry run, nothing changed)' || true)"
  cat <<'NOTE'

Skills only: hooks/hooks.json is read by Claude Code alone. Codex configures
hooks as TOML in ~/.codex/config.toml - see README, "Codex and Antigravity".

The skills linked here run without that guard: no skill may assume it is
protecting it once exported.
NOTE
fi
