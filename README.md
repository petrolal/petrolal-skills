# petrolal-skills

My personal Claude Code skills, hooks and agents as an installable plugin — and the same skills, read
by Codex and Google Antigravity from one copy of the files. A plugin updates itself, so the same
configuration works on every machine and every project without copying anything around.

## Install

Claude Code reads this repo as a plugin. Codex and Antigravity read the same `skills/**/SKILL.md`
files through shared skill roots. Install blocks for all three live in
[`.agents/install-block.md`](./.agents/install-block.md), copied verbatim here:

```
/plugin marketplace add petrolal/petrolal-skills
/plugin install petrolal-skills@petrolal
```

Or from a shell:

```bash
claude plugin marketplace add petrolal/petrolal-skills
claude plugin install petrolal-skills@petrolal
```

Once installed, skills are reachable as `/petrolal-skills:<skill-name>`. Everything inside this
repo — skills, `hooks/hooks.json`, agents, commands — loads together.

## Codex and Antigravity — best-effort export

Claude Code is what this repo is built for. Codex and Google Antigravity (`agy`) do **not** read
`.claude-plugin/`, but they read skills from the same shared roots, so one script points them at the
same files. That costs nothing at runtime — but nothing here has been verified against a real session
of either harness, and no rule in this repo depends on one
([ADR 0006](./.agents/adr/0006-claude-code-is-the-product.md)):

```bash
scripts/install-local.sh              # ~/.agents/skills and ~/.codex/skills
scripts/install-local.sh --dry-run    # print the plan, change nothing
scripts/install-local.sh --targets agents,codex,gemini
scripts/install-local.sh --uninstall  # remove only links pointing back here
```

It symlinks each `skills/**` directory, so an edit here shows up there with no reinstall. Existing
files or links it did not create are left alone and reported, never overwritten. It links **every**
bucket, drafts included — local development wants them. The *plugin* is the distribution, and ships
only the promoted buckets.

Codex requires `name` **and** `description` in frontmatter, and Antigravity requires `description` —
which is why every skill here carries both. That is a requirement of the *export*, not of Claude Code:
on Claude Code a user-invoked skill's `description` is a line for you, not for the agent.

The guard in `hooks/hooks.json` is **Claude-only**; the skills are not. Anything you export runs in
Codex and Antigravity without it, so never write a skill on the assumption that hook is protecting it
([ADR 0003](./.agents/adr/0003-hooks-are-claude-only.md)).

Two things do not port:

- **Hooks.** `hooks/hooks.json` is read by Claude Code alone. Codex configures hooks as TOML in
  `~/.codex/config.toml`, keyed by the tool name rather than a glob:

  ```toml
  [[hooks.PreToolUse]]
  matcher = "Bash"
  [[hooks.PreToolUse.hooks]]
  type = "command"
  command = "<absolute path to this repo>/scripts/block-sensitive-files.sh"
  timeout = 10
  ```

  **Unverified here** — no Codex session has been checked against this repo, so read the block above
  as a starting point, not a step this repo performs. The script is written to be portable: it reads
  `tool_input.command` from stdin and exits 2 with a reason on stderr, which is Codex's documented
  deny contract. See [ADR 0003](./.agents/adr/0003-hooks-are-claude-only.md).

- **Plugin metadata.** Codex marketplaces are a different manifest format (Codex's own lives under
  `.agents/plugins/`), and `agy plugin install <dir>` *converts* a Claude Code plugin rather than
  loading it as is. **Unverified here** — that `agy` line is its own reported output, not re-checked.
  `agy` also reads skills directly, from `.agents/skills/` or its global `~/.gemini/config/skills/`.
  See [ADR 0002](./.agents/adr/0002-ship-as-a-claude-code-plugin.md).

Do **not** also symlink skills into `~/.claude/skills`: Claude Code would then load each skill
twice, once through the plugin and once as `@skills-dir`.

## What's in it

| Path | Contents |
| --- | --- |
| `CLAUDE.md` | The repo invariants. `AGENTS.md` is a symlink to it, so Codex and Antigravity read one text. |
| `SCOPE.md` | The bar a change has to clear, and what stays out. |
| `skills/engineering/` | **Promoted.** Daily code work. |
| `skills/productivity/` | **Promoted.** Daily non-code workflow tools. |
| `skills/in-progress/` | Not promoted. Drafts — tracked and loadable locally, deliberately not shipped. |
| `skills/misc/`, `skills/deprecated/` | Not promoted. Kept around, unmaintained, not shipped. |
| `skills/productivity/writing-for-agents/` | **The style guide.** Read before writing or editing any skill, `AGENTS.md` or `CLAUDE.md`. |
| `hooks/hooks.json` | Hooks that register on plugin load and fire on every session. |
| `scripts/` | Hook scripts, referenced as `${CLAUDE_PLUGIN_ROOT}/scripts/...`; `install-local.sh` for Codex and Antigravity; `check_frontmatter.py` for the gate. |
| `agents/`, `commands/` | Subagents and slash commands. Empty for now. |
| `docs/` | [`development.md`](./docs/development.md) — the workflow; `skill-template.md`; and a mirror page per promoted skill. |
| `.agents/` | Agent-facing reference: [`adr/`](./.agents/adr/) decisions, [`invocation.md`](./.agents/invocation.md), [`install-block.md`](./.agents/install-block.md), [`writing-docs.md`](./.agents/writing-docs.md). |
| `.out-of-scope/` | Rejected ideas, one file each, with the reason and the requests it came from. |

## Writing a skill

Read [`docs/development.md`](./docs/development.md) for the whole loop. The short version:

The invocation class is the first decision, because it decides the cost
([`.agents/invocation.md`](./.agents/invocation.md)):

- **User-invoked** (`disable-model-invocation: true`) — fires only when typed. Costs nothing on
  every turn; costs you remembering it exists. Use for orchestrators.
- **Model-invoked** (has a `description`) — the agent and other skills can reach it. Its
  description is always loaded. Use when the agent must reach it on its own, or another skill
  must.

Then: skills stay thin, steps end on a done-condition, reference only some branches need is disclosed
behind a signpost, and every line is checked for whether it changes behaviour versus the default. All
of it is in
[`skills/productivity/writing-for-agents/SKILL.md`](./skills/productivity/writing-for-agents/SKILL.md).

Copy [`docs/skill-template.md`](./docs/skill-template.md) to start. A skill is a **draft** until it
has been used on real work: keep it in `skills/in-progress/`, listed nowhere. **Promoting** it means
three edits that must agree — move it into `engineering/` or `productivity/`, add its path to the
`skills` array in `.claude-plugin/plugin.json`, add its row to the top-level `README.md` and to its
bucket `README.md` — plus a docs page at `docs/<bucket>/<skill-name>.md`. A skill not listed in
`plugin.json` does not load.

Every frontmatter needs `name` and `description`, and `name` must match its directory. The gate
enforces all of it:

```bash
python3 scripts/check_frontmatter.py
```

## Versioning

There is deliberately **no `version` field** in either manifest. Claude Code then derives the
version from the git commit SHA, so every push to `main` is a new version and `claude plugin
update` picks it up. Bumping a hand-maintained version string would only pin consumers to a stale
copy. If this ever needs semver (because another plugin declares a range on it), add `version` to
*both* `.claude-plugin/plugin.json` and the marketplace entry — they must agree — and use
`claude plugin tag --push`. Why: [ADR 0001](./.agents/adr/0001-commit-sha-versioning.md).

## Development

```bash
claude plugin validate .                  # authoritative check - see the note below
claude --plugin-dir .                     # load this working copy into a session
python3 scripts/check_frontmatter.py      # parse every SKILL.md the way an installer would
```

The gate needs `pyyaml` once: `pip install -r requirements.txt`.

`validate` reports two warnings **by design**: it advises a semver `version`, which this repo
deliberately omits so that commits are the version (see Versioning above). So run it *without*
`--strict`, which would promote those advisory warnings to failures. It also suggests an
`icon.png`; that only matters if this is ever submitted to the plugin catalog.

Inside a session, `/reload-plugins` re-reads the files after an edit, and `/plugin` opens the panel
with an Errors tab for load failures. The full loop is
[`docs/development.md`](./docs/development.md).

CI ([`.github/workflows/validate.yml`](./.github/workflows/validate.yml)) needs no network or auth
beyond installing `pyyaml`, so it runs what is actually a gate: frontmatter parses with `name` and
`description` present; every JSON parses; the marketplace entry name equals the plugin name; no
`version` field is present; every listed skill has a `SKILL.md`; no non-promoted skill is listed and
no promoted skill is unlisted; hook scripts are executable and resolve via `${CLAUDE_PLUGIN_ROOT}`;
and `install-local.sh` runs in `--dry-run`.

## Licence

MIT — see [LICENSE](./LICENSE).
