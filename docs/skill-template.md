Skill template
==============

Copy a directory under `skills/`, then fill in the frontmatter and body. Pick the invocation
class first — it decides the frontmatter and where the content sits on the information
hierarchy ([`.agents/invocation.md`](../.agents/invocation.md)).
Full rules: [`../skills/productivity/writing-for-agents/SKILL.md`](../skills/productivity/writing-for-agents/SKILL.md).
The loop: [`development.md`](development.md).

Start in `skills/in-progress/`. A skill is promoted — moved into `engineering/` or `productivity/`
and shipped — only after it has been used on real work.

## User-invoked (an orchestrator)

Fires only when typed. Zero context load; costs the human remembering it exists.

```markdown
---
name: my-flow
description: One human-facing line. No trigger lists — the agent never sees this.
disable-model-invocation: true
---

State the outcome, then the steps, each ending on a done-condition.

Thin by design: if a step is reusable discipline, it belongs in a model-invoked skill.
Call the Skill tool for "writing-for-agents", then for "codebase-design".

1. Step one. Done when <checkable, exhaustive condition>.
2. Step two. Done when <checkable, exhaustive condition>.
```

Codex additionally needs `policy.allow_implicit_invocation: false` in an `agents/openai.yaml` beside
the skill for the class to hold there — **unverified**, see
[`.agents/invocation.md`](../.agents/invocation.md). Claude Code enforces the class on its own, which
is what this repo designs for.

## Model-invoked (reusable discipline)

Reachable by the agent and by other skills. Costs its description on every turn.

```markdown
---
name: my-discipline
description: <What it is>. Use when <branch>, <branch>, or <branch>.
---

<One paragraph: what the agent does every run.>

## <In-file reference the agent consults on demand>

Rules, anti-patterns, definitions. Keep each meaning in one place.

Reference only some branches need goes in a sibling file behind a signpost:

Read [`ADVANCED.md`](ADVANCED.md) when <the specific branch that needs it>.
```

## Checklist before committing

- [ ] `name` matches the directory name, and both `name` and `description` are present — Codex rejects
      a skill missing either, and Antigravity requires `description`. Quote any value containing `": "`.
- [ ] Invocation class chosen deliberately, not by habit.
- [ ] `description` states *what it is* and the *branches* that trigger it, one trigger per branch.
- [ ] Prompted the positive. Prohibitions only as hard guardrails.
- [ ] Handles instead of spelled-out triads (`hermetic`, `tripwire`, `ratchet`).
- [ ] Every step ends on a done-condition that is checkable and demands legwork.
- [ ] Nothing restates the environment (`--help`, config files, the directory layout) that the agent
      can just look up.
- [ ] Content only some branches reach is disclosed behind a signpost.
- [ ] Not shipped yet? It sits in `skills/in-progress/` and is listed nowhere.
- [ ] Promoting it? All three agree: path added to `plugin.json`'s `skills` array, row added to the
      top-level `README.md`, row added to its bucket `README.md` — plus a docs page at
      `docs/<bucket>/<skill-name>.md` ([`.agents/writing-docs.md`](../.agents/writing-docs.md)).
- [ ] `python3 scripts/check_frontmatter.py` passes.
- [ ] `claude plugin validate .` passes. Run it *without* `--strict`: this repo omits `version`
      on purpose, which the validator warns about (see README, Versioning).
