# petrolal-skills — repo rules

Read [`SCOPE.md`](./SCOPE.md) first. It holds the bar every change has to clear; this file holds the
invariants that keep the repo consistent once a change clears it.

`AGENTS.md` is a **symlink** to this file — one text, read by Claude Code (as `CLAUDE.md`) and by
Codex and Antigravity (as `AGENTS.md`). Don't replace the symlink with a copy; the two would drift.

## Buckets

Skills live in bucket folders under `skills/`:

| Bucket | Promoted? | What it is |
| --- | --- | --- |
| `engineering/` | yes | Daily code work. |
| `productivity/` | yes | Daily non-code workflow tools. |
| `in-progress/` | no | Drafts. Tracked and loadable locally, deliberately not shipped. |
| `misc/` | no | Kept around, rarely used, not maintained. |
| `deprecated/` | no | No longer used. Kept for reference, not shipped. |

A **promoted** skill must appear in the top-level `README.md` **and** in `.claude-plugin/plugin.json`'s
`skills` array — the plugin ships exactly the promoted set. A **non-promoted** skill must appear in
neither. CI enforces both directions.

Every bucket folder has a `README.md` listing every skill in it: the name linked to its `SKILL.md`,
one line each. The promoted buckets group their list into **User-invoked** and **Model-invoked**;
the others use a flat list.

## Claude Code is the product

Claude Code loads this repo as a plugin — that is what this repo is for. Codex and Antigravity (`agy`)
read the same `skills/**/SKILL.md` files through the roots
[`scripts/install-local.sh`](./scripts/install-local.sh) links them into. The export is best-effort:
it never constrains what a skill may do, and no invariant here rests on behaviour in a harness this
repo does not verify ([ADR 0006](./.agents/adr/0006-claude-code-is-the-product.md)).

Two rules come from the export rather than from Claude Code:

- **`name` and `description` are both required.** Codex rejects a skill missing either; Antigravity
  requires `description`. Quote any value containing `": "`, or YAML eats it.
- **Body under 500 lines.** Reported as Antigravity's truncation point, unverified here; kept as a
  budget, because a longer body is a sign its content belongs in a disclosed reference.

`description` is the trigger surface for a model-invoked skill: it states what the skill is and the
branches that trigger it. A user-invoked skill's description is a line for the human.

`python3 scripts/check_frontmatter.py` parses every `SKILL.md` with a YAML parser tightened to the
dialect the installers accept, so a skill that would be silently skipped on install fails here first.
It needs `pyyaml` (`pip install -r requirements.txt`).

## Invocation

Every `SKILL.md` is either **user-invoked** (`disable-model-invocation: true` — reachable only by the
human typing it) or **model-invoked** (carries a `description` — the agent can reach it). Pick
deliberately; the class decides the context cost. Per-harness detail:
[`.agents/invocation.md`](./.agents/invocation.md).

Do not edit a skill without reading
[`skills/productivity/writing-for-agents`](./skills/productivity/writing-for-agents/SKILL.md) first.
It is the style guide for every `SKILL.md`, `AGENTS.md`, `CLAUDE.md` and doc page here.

## Docs pages

Every promoted skill has a human-facing page at `docs/<bucket>/<skill-name>.md` with four sections:
**What it does**, **When to reach for it**, **Common questions**, **It's working if**. Template and
rules: [`.agents/writing-docs.md`](./.agents/writing-docs.md). Non-promoted skills get no page.

## Decisions and rejections

A decision that would be expensive to reverse gets an ADR in [`.agents/adr/`](./.agents/adr/) — one
file per decision, numbered, with a dated `## Update, <date>` section appended when it moves, never
rewritten. An idea that fails the bar gets a file in [`.out-of-scope/`](./.out-of-scope/), with the
reason and the requests it came from.

## Release

Merging to `main` **is** the release. There is no `version` field, so Claude Code derives the version
from the commit SHA, every push is a new version, and `claude plugin update` picks it up
([ADR 0001](./.agents/adr/0001-commit-sha-versioning.md)). `main` must always be installable —
never land a half-promoted skill.

Install commands are copied verbatim from [`.agents/install-block.md`](./.agents/install-block.md).
