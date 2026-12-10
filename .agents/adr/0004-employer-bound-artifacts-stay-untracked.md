# 0004 — Employer-bound artifacts stay untracked in `~/.claude`

This repo holds the portable part of the configuration: skills, hooks and agents that work on any
machine. The parts bound to one employer — an auth helper pointing at an internal host, a telemetry
hook, an issue-tracker skill — are deliberately **not** here. They stay in `~/.claude`, untracked.

## Why not a guard

A CI job scanning this repo for employer tokens existed, and was deleted. It was the wrong mechanism
twice over:

- **It cannot see the real risk.** The risk is a *new* file arriving with an internal hostname or a
  credential. A pattern list catches only the spellings someone thought of in advance, and a partial
  check reads as a guarantee.
- **It ages badly.** Every new internal service name means a pattern edit, so the check becomes as
  much maintenance as the thing it guards — and it fails as a *false negative* when it is forgotten,
  which is the failure mode nobody notices.

## Decision

The split is a **convention**: state it in [`../../SCOPE.md`](../../SCOPE.md), keep the employer-bound
files out of the repo, and rely on review. No automated gate.

## Invariants this creates

- Nothing here names an employer, an internal host, a credential, or a telemetry endpoint.
- `README.md` and `SCOPE.md` describe the split as a convention, never as an enforced check —
  claiming an enforcement that does not exist is worse than having none.
