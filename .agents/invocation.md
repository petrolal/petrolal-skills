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

Invocation is the one thing that does not port cleanly, because each harness selects skills its own
way.

| Harness | Reads skills here via | User-invoked enforced by |
| --- | --- | --- |
| Claude Code | the plugin (`.claude-plugin/`) | `disable-model-invocation: true` |
| Codex | `~/.codex/skills/`, linked by `scripts/install-local.sh` | the same key, **plus** `policy.allow_implicit_invocation: false` in the skill's `agents/openai.yaml` |
| Antigravity (`agy`) | `.agents/skills/` or `~/.gemini/config/skills/`, linked by `scripts/install-local.sh` | the same key |

So a user-invoked skill needs **both** markers to hold on all three harnesses; a model-invoked skill
needs neither. Whatever the class, `name` and `description` must both be present — Codex rejects a
skill missing either.

The `agents/openai.yaml` policy key is **unverified on this machine**: no skill here is user-invoked
yet, so nothing exercises it. Check it against a real Codex session before depending on it — and drop
the claim here if it doesn't hold.
