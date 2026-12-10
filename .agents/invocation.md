# Invocation

Every `SKILL.md` here is one of two classes. The class is the first decision you make, because it
decides what the skill costs when it is *not* being used.

| | **User-invoked** | **Model-invoked** |
| --- | --- | --- |
| Fires when | the human types `/petrolal-skills:<name>` | the agent judges it relevant, or another skill calls it |
| Idle context load | zero | its `description` is loaded every turn |
| Idle cost on the human | you must remember it exists | none |
| Frontmatter | `disable-model-invocation: true` | a `description` with trigger branches |

Use **user-invoked** for orchestrators: a flow you start on purpose, whose steps you want to watch.
Use **model-invoked** for discipline the agent must reach on its own, or that another skill invokes.

A user-invoked skill may call a model-invoked one. Never the reverse — a model-invoked skill that
pulls in a user-invoked one has taken a decision the human was supposed to make.

## Per harness

Invocation is the one thing that does not port cleanly, and Claude Code is the only harness where
this repo verifies it ([ADR 0006](./adr/0006-claude-code-is-the-product.md)).

| Harness | Reads skills here via | User-invoked enforced by |
| --- | --- | --- |
| **Claude Code** — the product | the plugin (`.claude-plugin/`) | `disable-model-invocation: true` |
| Codex — export, unverified | `~/.codex/skills/`, linked by `scripts/install-local.sh` | the same key, **plus** `policy.allow_implicit_invocation: false` in the skill's `agents/openai.yaml` |
| Antigravity (`agy`) — export, unverified | `.agents/skills/` or `~/.gemini/config/skills/`, linked by `scripts/install-local.sh` | unverified; assumed to be the same key |

So on Claude Code the one key is enough; a user-invoked skill exported to Codex is assumed to need
both. Whatever the class, `name` and `description` must both be present — that is what the *export*
needs, not what Claude Code needs: Claude Code wants a `description` only on a model-invoked skill,
where it is the trigger surface.

The `agents/openai.yaml` policy key is **unverified on this machine**: no skill here is user-invoked
yet, so nothing exercises it. Check it against a real Codex session before depending on it — and drop
the claim here if it doesn't hold.
