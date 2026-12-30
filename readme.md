# homebrew-tap

A personal Homebrew tap distributing nine developer tools that each ship with a
different, language-specific install path, plus a source build of the third-party
[disktree](https://github.com/tobi/disktree) app. See [design-doc.md](docs/design-doc.md) for
packaging notes, CI, and open work, and [docs/adr](docs/adr/) for the decisions behind them.

## Install

```bash
brew tap will-wright-eng/tap
brew install disktree g3 hc loch mdcsv mgmt pinax rhapsode sonoxide sosig
```

Or without tapping first:

```bash
brew install will-wright-eng/tap/hc
```

## Tools

| Formula | Description | Upstream |
|---------|-------------|----------|
| `disktree` | Treemap for finding and removing what fills your disk (macOS app + CLI) | [tobi/disktree](https://github.com/tobi/disktree) |
| `g3` | Object storage CLI over GitHub Gists, speaking aws-cli vocabulary | [will-wright-eng/gists3](https://github.com/will-wright-eng/gists3) |
| `hc` | Hot/cold codebase analysis: git churn crossed with file complexity | [will-wright-eng/hc](https://github.com/will-wright-eng/hc) |
| `loch` | Per-commit LOC history via gix and tokei, without a working tree | [will-wright-eng/loch](https://github.com/will-wright-eng/loch) |
| `mdcsv` | Convert between markdown tables and CSV | [will-wright-eng/mdcsv](https://github.com/will-wright-eng/mdcsv) |
| `mgmt` | Command-line interface to search and manage media assets in S3 | [will-wright-eng/media-mgmt-cli](https://github.com/will-wright-eng/media-mgmt-cli) |
| `pinax` | Terminal board of your GitHub repos and the PRs awaiting your review (macOS) | [will-wright-eng/pinax](https://github.com/will-wright-eng/pinax) |
| `rhapsode` | Local ledger of projects and the progress agents report on them (`rhap` CLI + server) | [will-wright-eng/rhapsode](https://github.com/will-wright-eng/rhapsode) |
| `sonoxide` | Inspect audio devices, defaults and per-process activity (macOS app + CLI) | [will-wright-eng/sonoxide](https://github.com/will-wright-eng/sonoxide) |
| `sosig` | Analyze GitHub repositories and calculate social-signal metrics | [will-wright-eng/social-signals](https://github.com/will-wright-eng/social-signals) |

Each formula pins a release; `brew livecheck --tap will-wright-eng/tap` compares those
pins with the latest upstream releases.

## CI

- `audit.yml` runs `brew audit --strict`, `brew install --build-from-source`, and
  `brew test` for each formula changed by a push to `main` or a PR.
- `livecheck.yml` runs `brew livecheck` weekly and opens a `livecheck/bump` PR for
  any formula behind upstream.
- Dependabot keeps the SHA-pinned actions current.

## Development

```bash
brew tap will-wright-eng/tap "$(pwd)"
brew audit --strict will-wright-eng/tap/<name>
brew install --build-from-source will-wright-eng/tap/<name>
brew test will-wright-eng/tap/<name>
brew livecheck will-wright-eng/tap/<name>
brew uninstall <name>
```

Every formula builds from source, so the macOS Gatekeeper deprecation that motivated this
tap does not apply; see [ADR 0001](docs/adr/0001-build-every-formula-from-source.md).

## References

- [design-doc.md](docs/design-doc.md): packaging notes by language, CI, maintenance, and open work
- [ADR 0001](docs/adr/0001-build-every-formula-from-source.md): build every formula from source
- [ADR 0002](docs/adr/0002-require-human-approval-for-formula-bumps.md): require human approval for formula bumps
- [Homebrew discussion #6482](https://github.com/orgs/Homebrew/discussions/6482): the Gatekeeper/custom-tap thread
- [Homebrew Taps documentation](https://docs.brew.sh/Taps)
