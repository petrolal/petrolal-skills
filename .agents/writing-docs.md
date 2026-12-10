# Writing docs pages

Every **promoted** skill — one in `engineering/` or `productivity/` — has a page at
`docs/<bucket>/<skill-name>.md`. Non-promoted buckets get none. Write the page when the skill lands,
and re-sync it whenever the skill's behaviour changes: a page describing a version you no longer ship
is worse than no page.

## Sections, in this order

1. **What it does** — the behaviour, in the terms a user would use. No implementation detail, no
   restatement of the steps.
2. **When to reach for it** — the situations. If a sibling skill gets confused with it, name both and
   say which one and why.
3. **Common questions** — the ones actually asked. Where to hunt: the issue or session that produced
   the skill, your own first attempts at using it, and the places the wording misled you.
4. **It's working if** — the observable result. This is the done-condition, so make it
   something you can check, not a feeling.

## Don't

- **Don't restate the `SKILL.md`.** The page is for a human deciding whether to reach for the skill;
  the skill is for the agent executing it. Copying steps means one of the two is now wrong.
- **Don't write a page for a non-promoted skill.** Its page does not exist, and a stale one would be
  worse than the absence.
- **Don't claim enforcement that doesn't exist.** If a rule is a convention, say convention.
