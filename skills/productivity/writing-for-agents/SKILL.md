---
name: writing-for-agents
description: Writing any document an agent reads — a skill, AGENTS.md, CLAUDE.md, a doc page. Use when authoring or editing one of those.
---

This applies to every kind of document an agent consumes: a skill, an `AGENTS.md` / `CLAUDE.md`, a
page reached from one of them. The packaging differs between those forms. The writing does not.

The premise is narrow and worth stating, because everything below follows from it. You are not writing
for a reader who reads it once and remembers it. You are writing for a process that starts cold, re-reads
the same text every run, and takes a different path through it each time depending on the task in hand.
A passage that reads beautifully once can still fail on that. What you want instead is a text where every
run lands in the same place and does the same thing — predictability over eloquence.

When the document you are writing is a skill, [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md) covers what
that form adds: its frontmatter, how invocation gets chosen, and routers.

## What a document costs

There are two budgets, and every line you write draws on one of them. Name them before writing, because
choosing between them is most of the design work.

- **Context load** — material sitting in the agent's window whether or not this run needs it: an
  `AGENTS.md` line, a skill's `description`, anything loaded on every turn. Paid every time.
- **Cognitive load** — material the *human* has to hold: which documents exist, and when to reach for
  which. The human is the index. This one is not a cost to drive to zero — it is what keeping human
  judgement in the loop costs, so spend it where judgement is wanted and take it back where it is not.

A document the agent reaches only by following a signpost escapes context load and pays for the signpost
line instead. Material nothing points at rides entirely on cognitive load: it exists for whoever
remembers that it does.

## Signposts

A **signpost** is a line held in context that names material held out of it, plus the condition for
going there. A skill's `description` is one. So is a line in `AGENTS.md` naming a doc. Same object
either way.

Whether the agent arrives is decided by the *wording*, never by the target. Material the run genuinely
needs, sitting behind a badly worded line, is a variance bug rather than a style preference: fix the
wording first and inline the material only if the wording cannot be fixed.

Each signpost does two jobs — says what the material is, and names the **branches** that should send the
agent to it. A branch is a case this document handles, which is how different runs end up on different
paths. Since a signpost is loaded on every turn, it earns harder pruning than the body it points at:

- **Put the deciding word first.** The signpost is the only place that word does its triggering work.
- **One branch, one trigger.** Two synonyms for one branch are that branch written twice. Collapse
  them; keep only branches that are genuinely separate.
- **Drop what the body already establishes.** Said here as well, it charges context load a second time.

## Where each piece sits

Two kinds of content make up any such document: **steps**, the ordered actions the agent takes, and
**reference**, the definitions and rules it consults on demand. All steps (a recipe), all reference (a
review's rule set, this file), or a mix of both. Where each piece sits is the **information hierarchy**,
ranked by how immediately a run needs it:

1. **Inline step** — the top rung: what the agent does, in order.
2. **Inline reference** — consulted as needed. Often a legitimately flat peer set, such as a review's
   rules all on one rung. That is a sound arrangement, not a problem.
3. **Disclosed reference** — moved into its own file, reached by a signpost, loaded only if that
   signpost fires. Ranges from a sibling file in the same folder to reference living anywhere at all
   that any document can point at.

Both mistakes are available. Push too little down and the top bloats; push too much and you hide
something the run needed. Reading that tension correctly is the whole of the decision.

**Progressive disclosure** is the move down a rung — out of the main file, behind a signpost — so the
top stays readable. Its point is not token count; it is that the hierarchy survives. Branching is the
cleanest test for when to disclose: inline what every branch needs, disclose what only some branches
reach. And where a document carries steps, inline reference that should have been disclosed buries those
steps and turns following them into a coin-flip — a variance lever, not merely a legibility one.

**Grouping** is the companion decision inside a file. The hierarchy decides *how far down* a piece sits;
grouping decides *what sits beside it* once it is there. Keep one concept's definition, its rules and its
caveats together under a single heading rather than scattered through the file, so that reading one part
brings its neighbours along with it. The test is whether the document reads as documentation written
*for the agent* — grouped material does, and scattered material does not. This is not duplication: that
says one thing twice, while scattering says one thing in pieces.

**Sprawl** is the failure mode belonging to all of the above — a document simply too long, even where
every line is live and unique. Attention thins across the excess, and each added line is one more to keep
relevant. The cure is the hierarchy: disclose reference, and split along branch or sequence so that every
path carries only what its own path needs.

## Steps end on a done-condition

A step is finished when a stated condition holds. Two properties make that condition a lever:

- **Clarity** — can the agent tell done from not-done? A vague bound ("understanding reached") invites
  the step being **declared done early**: attention moves to *being done* and the work behind it stops.
  What pulls is the visible work still ahead; what resists is how sharp the bound is. Defend in that
  order, because sharpening the bound is cheap and local — hide the later steps by splitting the
  sequence only if the bound is irreducibly vague *and* you have watched the rush actually happen.
  Hiding works only across a real context boundary: a hand-off, or a subagent dispatch. An inline call
  leaves the later steps in context and clears nothing.
- **Demand** — how much the condition requires. "Every changed model accounted for" forces thorough work;
  "produce a change list" does not. Demand is what produces **legwork**: the digging the agent does
  inside the work, carried in the wording rather than written out as its own step. It is not tied to
  steps either — "every rule applied" binds a flat body of reference exactly as "every step done" binds
  a sequence. Which is how an all-reference document still carries an exhaustiveness bar.

The strongest conditions are both checkable and exhaustive.

## Cutting a document in two

A split spends one of the two budgets, so the cut has to earn it.

- **By sequence** — cut a run of steps at the point where the steps after the cut tempt the agent to
  rush the one in front of it; keeping them out of sight is what buys legwork on the task at hand. The
  same fact read backwards: merging two sequences exposes every step to what comes after it, inviting
  the early declaration again.
- **By invocation** — the skill-only cut. See [`SKILL-MECHANICS.md`](SKILL-MECHANICS.md).

## Words that carry thinking

A **handle** is one word, already familiar to the model, that the agent thinks with while running the
document — *seam*, *tripwire*, *ratchet*. Used repeatedly as a bare token and never as a sentence, a
handle accumulates a distributed definition and holds down a whole region of behaviour for very few
tokens, because it recruits priors the model already has. A word you invent yourself works if you define
it, but an invented word recruits nothing: you pay in definition what a familiar word gives free. Reach
for a word that already exists.

A handle grips in two places. In the body it steers *execution*: every time the word appears, the agent
takes the same turn, and inside flat reference it focuses attention on a class of thing to watch for. In
a signpost it steers *arrival*: when the same word appears in your prompts, your docs and your code, the
agent ties that shared language back to the material and reaches it more dependably.

Go looking for refactors a handle can do. A triad spelled out at three sites; a signpost spending a
whole sentence to gesture at one idea — each is a passage asking to collapse into a single token:

- "fast, deterministic, never touches the network" → *hermetic*, as in a hermetic test.
- "a check that fails loudly the moment it breaks" → *tripwire*, turning a soft gate into a binary
  observable state (the tripwire goes, or it does not).

Two wins at once: fewer tokens, and a firmer thing for the agent to hang its thinking on. Take it as
given that every document is carrying restatements a handle could retire, and go find them.

**Negation** is the failure mode standing beside this lever. Steering by prohibition pulls the forbidden
behaviour into context and raises its availability instead of lowering it — the ban is a weak modifier
over a strongly activated concept, so it half-reads as an instruction to do the thing. State the
**positive** instead: say what to do ("close with the last finding") so that the thing not to do is never
spoken. A prohibition has a place only as a hard guardrail you cannot phrase positively, and even then
pair it with the positive target, so that attention lands on the behaviour wanted.

## Pruning

- One meaning, one **source of truth**: a single authoritative place, so changing behaviour is a one-place
  edit. **Duplication** — one meaning in two places — costs maintenance and tokens both, and pushes that
  meaning's prominence on the hierarchy above its real rank. (The mirror image of a handle, which repeats
  a token deliberately and never the meaning.)
  The **environment** is a source of truth too: `package.json` scripts, config files, the directory
  layout, `--help` output. A document restating it is a **cache** — a copy of a lookup — and earns its
  load only where the lookup is expensive. Cache what the agent cannot find by looking: the convention
  nobody wrote down, the reason behind a choice, the gotcha no config confesses. One-file, one-command
  lookups belong to the environment, where they cannot go stale.
- Ask of every line whether it still has **relevance**: does it still bear on what this document is for?
  A line loses relevance two ways — never bearing on the task at all (mere exposition, or a branch that
  wanted disclosing), or going stale as the world it describes changes. Shorter documents are easier to
  keep relevant. Left without a pruning discipline, the default outcome is **accretion**: layers that
  settle because adding feels safe and removing feels risky, until you have to core down through them to
  reach what is still live.
- Hunt **no-ops** a sentence at a time: an instruction the model already follows by default pays load and
  says nothing. The test — does this change behaviour versus the default? — is relative to the model, not
  to the reader. Two people disagreeing about a no-op are disagreeing about the default, and the way to
  settle it is to run the document, not to argue. When a sentence fails, delete the sentence whole rather
  than shaving words off it. The same test grades handles: a word too weak to beat the default (*be
  thorough*, to an agent already thorough-ish) is a no-op, and the answer is a stronger word
  (*relentless*), not a different technique.
