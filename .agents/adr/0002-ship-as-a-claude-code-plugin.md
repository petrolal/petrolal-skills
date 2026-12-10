# 0002 — Ship as a Claude Code plugin; reach Codex and Antigravity through shared skill roots

This repo is simultaneously its own plugin (`.claude-plugin/plugin.json`) and its own marketplace
(`.claude-plugin/marketplace.json`, entry `source: "./"`), so `petrolal-skills@petrolal` installs
with one command and updates itself.

## The constraint: a bucketed repo vs single-path skill selection

Skills live in buckets (`engineering/` and `productivity/` promoted; `in-progress/`, `misc/`,
`deprecated/` not). A plugin must expose the promoted set only — and that set spans two folders.

- **Claude Code** takes `skills` as an **array of explicit skill-directory paths**, so listing the
  promoted skills one by one excludes everything else with no ambiguity, and a marketplace entry
  pointed at `./` makes the repo its own single-plugin marketplace.
- **Codex's** plugin manifest takes `skills` as a **single path string** and walks it recursively:
  there is no way to name two buckets, or to curate a subset. A flat directory of *symlinks* into the
  buckets does not survive its install either — it copies the tree and drops the symlinks, so the
  skills arrive empty.
- **Antigravity** does not load a Claude plugin as is. `agy plugin validate .` reports: *"This looks
  like a Claude Code plugin: `plugin install` converts it"*.

## Decision

- Ship the **Claude Code plugin**, curated to the promoted set.
- Reach **Codex** and **Antigravity** as *skills*, not plugins. `scripts/install-local.sh` symlinks
  each `skills/**` directory into the shared skill roots (`~/.codex/skills`, `~/.agents/skills`,
  `~/.gemini/config/skills`). Symlinks survive there because those roots are read in place — nothing
  copies the tree.
- Because those roots are shared across harnesses, **one copy of a skill serves all three.**

## Invariants this creates

- Every promoted skill is listed in `plugin.json`'s `skills` array; every non-promoted skill is not.
- `name` and `description` are both mandatory in frontmatter — Codex rejects a skill missing either,
  Antigravity requires `description`.
- Hooks are Claude-only; see [ADR 0003](./0003-hooks-are-claude-only.md).
- Do **not** also symlink skills into `~/.claude/skills`: Claude Code would load each one twice, once
  via the plugin and once as `@skills-dir`.

## Update, 2026-12-10

Claude Code is the product; the other two are best-effort readers this repo does not verify
([ADR 0006](./0006-claude-code-is-the-product.md)). The mechanics above are unchanged — the plugin
still ships the promoted set, and `install-local.sh` still links every bucket into the shared roots —
but the constraint no longer reads in both directions. A Claude Code capability that would cost the
export is now *taken*, with the degradation named, rather than avoided. The `agents/openai.yaml` key
for user-invoked skills stays unverified until a skill here exercises it.
