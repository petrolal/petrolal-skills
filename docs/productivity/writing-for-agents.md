# writing-for-agents

## What it does

A reference for writing any document an agent reads: a skill, an `AGENTS.md` / `CLAUDE.md`, or a page
reached from one of those. The packaging differs between those forms; the writing does not. The skill
names the levers that make a document *predictable* — signposts, the two loads, the information
hierarchy, done-conditions, handles, pruning — and works from the premise that the agent takes the same
**process** every run rather than producing the same output.

## When to reach for it

- You are writing or editing a skill, a `CLAUDE.md` / `AGENTS.md`, or a doc page one of those points at.
- Something is not being reached, or reached unreliably. The signpost's wording is the first suspect,
  not its target.
- A document has grown long and you cannot tell what to cut. The hierarchy, not word-trimming, is the
  cure.
- A step keeps getting finished before it is genuinely done.
- You are choosing between user-invoked and model-invoked. Per harness, that decision is
  [`.agents/invocation.md`](../../.agents/invocation.md); for a skill specifically it is in the
  skill's sibling `SKILL-MECHANICS.md`.

## Common questions

**How long should a skill be?** There is no target length — there is a test per line: does it change
behaviour versus the default? A line that does not is a *no-op*, paying load to say nothing. Length
falls out of applying that test and disclosing branch-specific reference behind a signpost.

**Main file or a sibling file?** Inline what *every* branch needs; disclose what only *some* branches
reach. Branching is the cleanest test for the cut.

**The agent has the material and still ignores it.** Check in order: the signpost's wording (a weakly
worded signpost in front of a must-have target is a variance bug); whether the instruction is phrased
as a prohibition — which drags the banned behaviour into context, so state the positive instead; and
whether the sentence is a no-op the model already obeys.

**Can I repeat the same idea twice, to be safe?** No. One meaning in one place: duplication inflates
its prominence on the hierarchy *and* doubles the edit surface. Repeating a *token* on purpose is the
opposite move, and that is a handle.

## It's working if

- For every step you can name the condition that says it is done — and it is checkable.
- Deleting a sentence changes what the agent does. If it does not, that line was a no-op.
- A signpost fires for the branches it advertises, when they occur, without you re-explaining.
- You have stopped explaining the same idea twice in the same document.
