# 0006 — Claude Code is the product; Codex and Antigravity are best-effort readers

Claude Code is what this repo is for. Codex and Google Antigravity read the same `SKILL.md` files
through [`scripts/install-local.sh`](../../scripts/install-local.sh), but nothing here has been
verified against a real session of either. The claim that matters most — that the invocation class
holds outside Claude Code — rests on `policy.allow_implicit_invocation: false` in an `agents/openai.yaml`
that no skill here exercises yet ([ADR 0002](./0002-ship-as-a-claude-code-plugin.md)).

## Decision

Design for Claude Code first. Keep the export, because it costs nothing at runtime — all three read
the same files — but let it never constrain what a skill may do.

- A Claude Code capability worth having is taken, and the export degrades. Say so where it does.
- No rule here may rest on a claim about another harness that has not been verified in that harness.
  Unverified behaviour is marked unverified, or left out.
- When a skill's correctness depends on the invocation class holding outside Claude Code, the skill
  and its docs page say so. None of them claims the class is universal.
- `claude plugin validate .` is the authoritative check. The other two harnesses have no automated
  check in this repo, and CI does not pretend to be one.

## Invariants this creates

- The frontmatter gate enforces `name` and `description` because the *export* needs them. Claude Code
  requires a `description` only on a model-invoked skill, and the gate's message must not imply
  otherwise.
- Hooks stay Claude-only ([ADR 0003](./0003-hooks-are-claude-only.md)), so a skill exported to another
  harness runs **without** the guard. The README says so where the export is described.
- Codex TOML and `agy` behaviour stay marked as reference material, never as steps this repo performs.
- Recheck this when a user-invoked skill lands and can actually be tried in Codex.
