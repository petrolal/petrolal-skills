# 0003 — Hooks are Claude-only; the guard script is portable by hand

`hooks/hooks.json` registers on plugin load and fires on every session. Only Claude Code reads it.
Codex has no `hooks.json` — its hooks are TOML in `~/.codex/config.toml`, keyed by tool name.
Antigravity, installed from a converted plugin, has no equivalent block.

## Decision

Keep `hooks/hooks.json` as the Claude-only registration, and keep the scripts it calls
harness-agnostic, so the *behaviour* is portable even though the *registration* is not.

`scripts/block-sensitive-files.sh` ports unchanged, because Codex hands it the same
`tool_input.command` JSON on stdin and treats exit 2 with a reason on stderr as a deny — exactly the
contract the script already implements. The README carries the TOML block that registers it.

## Invariants this creates

- Hook commands resolve through `${CLAUDE_PLUGIN_ROOT}`, never an absolute path. CI checks this.
- The Codex TOML in the README is documentation, not something this repo can install — keep the
  script path in it in step when the script moves.
- Installing the plugin **while** the same hook still sits in `~/.claude/settings.json` fires it
  twice per event: hooks have no prefix and registration is not deduplicated. Remove the
  `settings.json` copy after installing.

## Update, 2026-12-10

The asymmetry is worth stating plainly: the guard is Claude-only, the skills are not. Everything
`install-local.sh` exports runs in Codex and Antigravity **without** it, so no skill may be written on
the assumption that this hook is protecting it ([ADR 0006](./0006-claude-code-is-the-product.md)).
The README now carries that where the export is described.
