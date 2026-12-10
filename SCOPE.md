# Scope

This repo holds the Claude Code skills, hooks and agents I use day to day. It is built for Claude
Code; Codex and Google Antigravity read the same skills through an export that is best-effort and
unverified ([ADR 0006](./.agents/adr/0006-claude-code-is-the-product.md)). It is a personal
collection, not a distribution: it exists so my own configuration has history, is backup-able, and
can be installed on any machine with one command.

The invariants that keep it consistent — buckets, promotion, the export's frontmatter rules — are in
[`CLAUDE.md`](./CLAUDE.md). This file is the bar a change has to clear to get in at all.

## The bar

A change lands only if it clears both parts:

1. **Observed failure.** It describes something that went wrong in a real session: what I ran,
   what the skill did, what I expected. A hypothetical improvement does not clear this part.
2. **Not a one-off.** It is not a tweak to suit a single project's workflow. Those belong in that
   project's own `CLAUDE.md`.

Size is irrelevant: a one-word fix and a whole new skill face the same bar. A new skill fails by
default — see [`.out-of-scope/new-skills.md`](./.out-of-scope/new-skills.md).

## What lives here

- `skills/engineering/`, `skills/productivity/` — **promoted**: the plugin ships exactly these. The
  bucket is the *domain* (code work vs non-code tools); the *invocation class* is the separate design
  decision, and both classes live inside each bucket.
- `skills/in-progress/` — drafts. Tracked and loadable locally, deliberately not shipped. This is
  where every new skill starts.
- `skills/misc/`, `skills/deprecated/` — kept around, not maintained, not shipped.
- `hooks/` — guards that should fire on every session, not on a skill being used.
- `agents/`, `commands/` — subagents and slash commands.

The invocation split is the design decision; see
[`skills/productivity/writing-for-agents`](./skills/productivity/writing-for-agents/SKILL.md) and
[`.agents/invocation.md`](./.agents/invocation.md).

## What stays out

Employer-bound pieces deliberately stay untracked in `~/.claude` instead: the auth helper, the
telemetry hook, and the Jira skill. This repo holds the portable part, so installing it on any
machine brings the skills and the guard but not internal hostnames, credentials or telemetry
endpoints.

That split is a convention, not a check: nothing automated keeps it
([ADR 0004](./.agents/adr/0004-employer-bound-artifacts-stay-untracked.md)).
