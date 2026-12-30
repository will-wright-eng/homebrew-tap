# Require human approval for formula bumps

`livecheck.yml` opens a PR for outdated formulas but never merges it: auto-merge is
disabled, and `main` requires a PR with one approval. That approval is the only human
check between an upstream release and the tap's users, because CI shows that a release
builds, not that it is trustworthy. The cost is that the tap lags upstream until someone
reviews the PR.

## Consequences

- `audit.yml` is not a required status check. It is path-filtered, so requiring it would
  block every PR that leaves `Formula/` alone. Reviewers must confirm it passed.
- Admins can bypass the approval rule, so for the maintainer this is a convention, not
  an enforced control.
