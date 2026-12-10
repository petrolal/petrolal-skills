# Development

The loop for changing anything in this repo. Read [`../SCOPE.md`](../SCOPE.md) first — that is the
bar; this is how a change that clears it gets made. The invariants that keep the repo consistent are
in [`../CLAUDE.md`](../CLAUDE.md).

## 1. Failure first

A change starts from something that went wrong in a real session: what you ran, what happened, what
you expected. Quote it. A hypothetical improvement does not start a change.

## 2. Compose before creating

Search the existing skills. If the behaviour composes from what is already here — an orchestrator
calling a piece of discipline — it does not get a new skill
([`.out-of-scope/new-skills.md`](../.out-of-scope/new-skills.md)). Write the composition in your own
`CLAUDE.md`.

## 3. Write the "no" down

An idea that fails the bar becomes a file in [`.out-of-scope/`](../.out-of-scope/), with the reason
and the requests it came from. Cheapest file in the repo, and the one that stops the same argument
happening twice.

## 4. Draft in `skills/in-progress/`

Not listed in `plugin.json`, so not shipped — but tracked, and loadable in a working copy. Promote it
only after you have used it on real work.

## 5. Promote

Three edits that have to agree: move the folder into `engineering/` or `productivity/`, add its path
to `plugin.json`'s `skills` array, add its row to the top-level `README.md` and to its bucket
`README.md`. Write the docs page in the same change — [`writing-docs.md`](../.agents/writing-docs.md).

CI enforces both directions: listed implies a `SKILL.md` exists, and non-promoted implies not listed.

## 6. Prove it

```bash
python3 scripts/check_frontmatter.py    # parses every SKILL.md the way an installer would
claude plugin validate .                # authoritative — run WITHOUT --strict (see README, Versioning)
claude --plugin-dir .                   # load this working copy into a session
```

Inside a session, `/reload-plugins` re-reads the files after an edit.

For a skill whose behaviour you care about, go further: write an eval case and run it against a
no-skill baseline.

```bash
claude plugin eval . --ablation with-without
```

The score delta between running with and without the skill **is** the evidence it changes behaviour —
and unlike a transcript, it re-runs.

## 7. Gate

CI ([`.github/workflows/validate.yml`](../.github/workflows/validate.yml)) must pass: every JSON
parses; the marketplace entry name equals the plugin name; no `version` field; every listed skill has
a `SKILL.md`; no non-promoted skill is listed; every promoted skill is listed; hook scripts are
executable and resolve via `${CLAUDE_PLUGIN_ROOT}`; frontmatter parses with `name` and `description`;
and `install-local.sh` runs in `--dry-run`.

## 8. Merge — which is the release

No `version` field, so each commit is a version and `claude plugin update` picks it up
([ADR 0001](../.agents/adr/0001-commit-sha-versioning.md)). `main` must always be installable, so
never land a half-promoted skill.

## Decisions and rejections

A decision that would be expensive to reverse, or that you would have to re-explain, gets an ADR in
[`.agents/adr/`](../.agents/adr/). Append a dated `## Update, <date>` section rather than rewriting
one — the record is what the decision was made *against*, not a tidy version of it.
