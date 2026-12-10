# 0005 — Repo tooling is Python, not Node

## The context

The frontmatter gate was the only JavaScript in this repo, and it dragged a whole Node toolchain behind
it: a `package.json`, a committed `package-lock.json` so CI could `npm ci`, a `node_modules` tree in
every clone, and a Node version pinned in CI — all to run one ~60-line check.

## The constraint: the gate has to parse the way the readers parse

The gate's reason to exist is fidelity. Claude Code, Codex and Antigravity read `skills/**/SKILL.md`
frontmatter with a JavaScript YAML parser — the `yaml` package, YAML 1.2 core schema. A gate in another
language is therefore an approximation of the reader, and it has to be tuned where the two dialects
actually disagree. Two places, in practice:

- **Booleans.** PyYAML follows YAML 1.1, where `yes`, `no`, `on` and `off` are booleans. The readers'
  schema accepts only `true` / `false`. So the loader here strips PyYAML's boolean resolver and puts a
  `true|false` one back: everything else stays a string, and `disable-model-invocation: yes` fails the
  gate the way it fails at install time.
- **Duplicate keys.** Not an error in a default PyYAML load, which keeps the last one. The loader here
  raises, mirroring the `uniqueKeys` behaviour the readers use.

Tested and rejected:

- **Keep Node for exact parser parity.** This is the one genuine argument for Node, and it does not
  survive the cost. It buys parity on YAML features the frontmatter here never uses — flow collections,
  anchors, tags, YAML-1.1-only scalars, sexagesimal numbers. Every skill in this repo carries three
  plain scalar keys.
- **A hand-rolled frontmatter parser in Python**, to dodge the dialect mismatch altogether. It would go
  wrong in *different* ways, with no upstream to blame or fix.
- **A JS cross-check in CI** — `npx` the `yaml` package against every `SKILL.md` alongside the Python
  gate. It reintroduces Node, the lockfile and a network install, to validate three key names twice.

## Decision

Repo tooling is Python 3, with `pyyaml` as its only dependency (`requirements.txt`). The gate is
`scripts/check_frontmatter.py` (snake case, per Python convention; the shell scripts here stay
kebab-case). CI installs `pyyaml` and runs it. `package.json`, `package-lock.json` and the Node setup
step are gone.

`claude plugin validate .` stays the authoritative check, since that is Claude Code's own loader. The
Python gate is a fast local pre-check that fails before CI even starts — not the source of truth.

## Invariants this creates

- There is no `package.json`. Wherever the gate is named, it is `python3 scripts/check_frontmatter.py`.
- `pyyaml` is the only Python dependency; a second one turns the CI install step into a real problem
  rather than a one-liner.
- A change to the loader's dialect handling (booleans, duplicate keys) is a fidelity change and has to
  say which reader behaviour it mirrors.
- The claim the gate makes is "parses like the readers do, on the frontmatter this repo writes" — never
  "parses identically to the readers".
