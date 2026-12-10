# Skill mechanics

The skill-only branch of [`writing-for-agents`](SKILL.md), where the universal reference is in that file
and only what the *skill* form adds is here: frontmatter, how invocation is chosen, and routers.

## Who can reach it

One question decides the frontmatter and the cost: who has to be able to fire this skill?

- **Model-invoked** — the skill keeps a `description`. The agent can fire it on its own and other skills
  can reach it. Notice what this does *not* do: it never takes the skill away from the human. Typing the
  name still works, because model-invocation *includes* user reach; a `description` only ever adds
  discovery for the agent. The price is that the description is loaded on every turn, permanently — it is
  the skill's top-level signpost and cannot be switched off. Worth paying only where autonomous reach is
  wanted. A model-invoked skill that is nothing but reference also doubles as a home for shared
  reference: since a second skill can invoke it, reference that two skills both need can live in one
  place.
  *Mechanics*: omit `disable-model-invocation`, and write a model-facing `description` carrying the
  trigger branches. The signpost rules in `SKILL.md` apply in full.
- **User-invoked** — no `description` reaches the agent, so only the human typing the name can fire it,
  and no other skill can. It costs nothing in context load, and costs cognitive load instead: you become
  the index that has to remember it exists.
  *Mechanics*: set `disable-model-invocation: true`, and write the `description` for a human — a one-line
  summary with the trigger lists stripped out.

Choose model-invocation when the agent has to reach the skill unprompted, or another skill has to. If it
only ever fires by hand, make it user-invoked and pay nothing per turn.

One consequence is worth knowing before you need it: reference that two *user-invoked* skills both need
has nowhere to live. Neither carries an agent-facing description, so neither can fire the other. Put it
in a plain file outside the skill system — external reference that any skill can point at.

## The invocation cut

`SKILL.md` covers cutting by sequence; cutting by invocation is the skill-only one. Split off a
model-invoked skill when there is a distinct handle that ought to trigger it on its own (one you actually
type in your prompts), or when another skill has to reach it. The new always-loaded `description` is the
price of that independent reach, so the reach has to be worth it.

## Routers

User-invoked skills accumulate cognitive load, since each one is another name to remember. When that has
grown past what you can hold, a **router skill** clears it: one user-invoked skill that names the others
and says when to reach for each, so the human remembers one skill rather than many. All it can do is
point — user-invoked skills carry no agent-facing `description`, so nothing but the human can fire them,
the router included.
