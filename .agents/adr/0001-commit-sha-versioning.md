# 0001 — Commit-SHA versioning, not semver

Neither `.claude-plugin/plugin.json` nor the marketplace entry carries a `version`. Claude Code then
derives the version from the git commit SHA of the installed directory, so every push to `main` is a
new version and `claude plugin update` picks it up.

## The alternatives

- **A hand-maintained `version` in both manifests.** Two strings that must agree, bumped by hand.
  Miss a bump and installed users sit on a stale copy that nothing tells them about. That is the
  failure mode the field introduces, not the problem it solves.
- **Changesets + semver + a release workflow.** A changeset file per change, a generated
  `CHANGELOG.md`, a version in `package.json` synced into both manifests by a script, and a CI gate
  that the three agree. It buys a readable history and a version range another plugin can depend on.
  It costs a release step and three places the version can drift.

## Decision

No `version`. Commits are the version.

## Invariants this creates

- `main` must always be installable and promotable — merging *is* releasing.
- CI fails if a `version` field appears in either manifest.
- Needing semver (because another plugin declares a range) means adding `version` to **both**
  manifests — which means adopting the release machinery in the same change, not before it.
