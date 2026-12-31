# Require human approval for formula bumps

`livecheck.yml` opens a PR for outdated formulas but never merges it: auto-merge is
disabled, and `main` requires a PR with one approval. That approval is the only human
check between an upstream release and the tap's users, because CI shows that a release
builds, not that it is trustworthy. The cost is that the tap lags upstream until someone
reviews the PR.

## Consequences

- `audit-gate` in `audit.yml` is the required status check. The per-formula `audit` jobs
  can't be, because their names vary by PR. The workflow runs on every PR so the gate
  always reports, and PRs that change no formula skip the macOS builds.
- A passing gate doesn't replace the approval: it shows that a release builds, not that
  it is trustworthy.
- Admins can bypass both rules, so for the maintainer they are a convention, not an
  enforced control.
