#!/usr/bin/env python3
"""Gate for `skills/**/SKILL.md`.

Every skill's frontmatter has to parse as YAML, and has to carry what all three harnesses here
require. A skill that would be skipped at install time, or rejected outright, fails at this gate
instead of silently later. Run it with `python3 scripts/check_frontmatter.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

import yaml

REPO_ROOT = Path(__file__).resolve().parent.parent
BLOCK = re.compile(r"\A---\r?\n(.*?)\r?\n---", re.DOTALL)


class StrictReader(yaml.SafeLoader):
    """SafeLoader, tightened to the dialect the frontmatter readers actually accept."""


def _mapping_without_duplicates(loader: yaml.SafeLoader, node: yaml.MappingNode, deep: bool = False):
    """A mapping that names the same key twice is an error, as it is for the readers."""
    seen = set()
    for key_node, _ in node.value:
        key = loader.construct_object(key_node, deep=True)
        if key in seen:
            raise yaml.constructor.ConstructorError(
                None, None, f"found a duplicate key {key!r}", key_node.start_mark
            )
        seen.add(key)
    return yaml.SafeLoader.construct_mapping(loader, node, deep=deep)


StrictReader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, _mapping_without_duplicates)

# PyYAML resolves the YAML 1.1 boolean words (`yes`, `on`, `off`), which the frontmatter readers do
# not treat as booleans at all. Keep only `true` and `false` resolving to a bool, so a value like
# `disable-model-invocation: yes` fails here rather than being read as a string at install time.
StrictReader.yaml_implicit_resolvers = {
    first: [(tag, rx) for tag, rx in resolvers if tag != "tag:yaml.org,2002:bool"]
    for first, resolvers in StrictReader.yaml_implicit_resolvers.items()
}
StrictReader.add_implicit_resolver(
    "tag:yaml.org,2002:bool", re.compile(r"^(?:true|True|TRUE|false|False|FALSE)$"), list("tTfF")
)

problems: list[str] = []


def flag(skill: Path, message: str) -> None:
    problems.append(f"{skill.relative_to(REPO_ROOT)}: {message}")


def check_skill(skill: Path) -> None:
    block = BLOCK.match(skill.read_text(encoding="utf8"))
    if not block:
        flag(skill, "no `---` frontmatter block at the top of the file")
        return

    try:
        data = yaml.load(block.group(1), Loader=StrictReader)
    except yaml.YAMLError as error:
        # Report the parser's own complaint in one line: it is what the installer would say.
        reason = getattr(error, "problem", None) or str(error).splitlines()[0]
        mark = getattr(error, "problem_mark", None)
        where = f" (line {mark.line + 1} of the frontmatter)" if mark else ""
        flag(skill, f"{reason}{where}")
        return

    if not isinstance(data, dict):
        flag(skill, "frontmatter is not a mapping of keys to values")
        return

    # Both keys are mandatory for the export (ADR 0006): Codex refuses a skill missing either, and
    # Antigravity needs the description. Claude Code needs the name alone, and a description only on
    # a model-invoked skill, where it is the trigger surface.
    for key in ("name", "description"):
        value = data.get(key)
        if not isinstance(value, str) or not value.strip():
            flag(skill, f"`{key}` is missing, or present but empty")

    name = data.get("name")
    if isinstance(name, str) and name.strip() and name.strip() != skill.parent.name:
        flag(skill, f"`name: {name}` does not match the folder name `{skill.parent.name}`")

    if "disable-model-invocation" in data and not isinstance(data["disable-model-invocation"], bool):
        flag(
            skill,
            '`disable-model-invocation` has to be a real boolean — a quoted "true" is a string, '
            "and the frontmatter readers here treat it as absent",
        )


for found in sorted((REPO_ROOT / "skills").rglob("SKILL.md")):
    check_skill(found)

if problems:
    print("\n".join(problems), file=sys.stderr)
    print(
        f"\n{len(problems)} problem(s) in SKILL.md frontmatter. Quote any value containing "
        '": " or starting with a YAML indicator character.',
        file=sys.stderr,
    )
    sys.exit(1)

print("All SKILL.md frontmatter parses.")
