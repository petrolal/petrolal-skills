# Install blocks

Copy these verbatim. `README.md`, `CLAUDE.md` and `.claude-plugin/marketplace.json` must not
paraphrase them.

## Claude Code — the plugin

```
/plugin marketplace add petrolal/petrolal-skills
/plugin install petrolal-skills@petrolal
```

```bash
claude plugin marketplace add petrolal/petrolal-skills
claude plugin install petrolal-skills@petrolal
```

## Codex and Antigravity — the export (best-effort)

These harnesses do not read `.claude-plugin/`. They read skills from shared roots, so one script
points them at this repo. Nothing here is verified against a real session of either
([ADR 0006](../.agents/adr/0006-claude-code-is-the-product.md)):

```bash
git clone https://github.com/petrolal/petrolal-skills ~/Projects/Personal/petrolal-skills
~/Projects/Personal/petrolal-skills/scripts/install-local.sh
```

```bash
scripts/install-local.sh --dry-run                    # print the plan, change nothing
scripts/install-local.sh --targets agents,codex,gemini
scripts/install-local.sh --uninstall                  # remove only links pointing back here
```

The symlink is what keeps one edit showing up in all three harnesses with no reinstall.

## Working copy — development

```bash
claude --plugin-dir .
```
