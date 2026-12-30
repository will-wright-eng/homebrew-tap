# homebrew-tap: Design

This document covers what the formulas and workflows don't explain themselves: traps
in each language's packaging, how CI fits together, and what's left to do. Durable
decisions live in [`adr/`](adr/). Formulas are the source of truth for versions,
checksums, and licenses.

A formula belongs on `main` when:

1. its `url` points at an immutable upstream artifact (a tag or a published package),
2. its `license` matches what upstream declares, and
3. it passes `brew audit --strict`, `brew install --build-from-source`, and `brew test`
   in CI.

## Formulas

All formulas build from source; see
[ADR 0001](adr/0001-build-every-formula-from-source.md). Formulas built from a GitHub tag
have a `head` stanza. The Python ones don't, because their `url` is a PyPI sdist.

### Go: `g3`, `hc`, `mdcsv`, `rhapsode`

- `std_go_args(ldflags: :goreleaser)` stamps `main.version`, `main.commit`, `main.date`,
  and `main.builtBy`. Variables a program doesn't declare are silently skipped.
- `std_go_args` already adds `-s -w`, so don't pass them again.
- Homebrew's `go` must satisfy the `go` directive in upstream's `go.mod`.
- The `gists3` repo ships two commands. The formula is named after the binary, `g3`, and
  builds only `./cmd/g3`.
- `g3` has no `--help`: usage goes to stderr with exit status 2. `shell_output` expects
  0 by default, so the test passes the status explicitly.
- `rhapsode` ships two binaries, `rhap` and `rhapsode-server`, and runs the server with
  `brew services`. Upstream's `make install` starts its own LaunchAgent on the same port,
  so run `make uninstall` in that checkout before switching to the Homebrew service.
- `rhapsode`'s agent integrations install from an upstream checkout, not the formula.

### Rust: `loch`, `pinax`, `sonoxide`

- `std_cargo_args` passes `--locked`, so upstream must commit `Cargo.lock`.
- Homebrew's `rust` must satisfy `rust-version` in upstream's `Cargo.toml`.
- The crates.io name `loch` belongs to an unrelated crate. That doesn't affect this
  formula, which builds from the GitHub tag.
- `pinax agent install` writes a LaunchAgent that `brew uninstall` doesn't remove, hence
  the caveat.
- `sonoxide` also builds `Sonoxide.app` through upstream's `make app`. Its `fetch` method
  downloads the crates, and the build and test run without network access.
- `sonoxide` needs macOS 14.2, but `depends_on macos: :sonoma` also admits 14.0 and 14.1.

### Python: `mgmt`, `sosig`

- `virtualenv_install_with_resources` installs every `resource`, then the unpacked
  source root, so the main `url` must be a buildable sdist, not a wheel.
- Homebrew runs pip with `--no-binary=:all:`. Any dependency with a compiled extension
  needs its toolchain declared as a build dependency: `sosig` needs `rust` for
  `pydantic-core`.
- `sosig` calls the GitHub CLI at runtime, hence `depends_on "gh"`.
- `brew update-python-resources` reads published PyPI metadata, not the repo's
  `pyproject.toml`.
- `strategy :pypi` derives the project name from the sdist filename. A formula that falls
  back to a wheel needs a hand-written `livecheck` block.

### Third-party GUI app: `disktree`

- Upstream's bundler, `cargo xtask bundle`, produces an ad-hoc signed `disktree.app`. The
  formula installs it into the keg and symlinks the binary, like upstream's
  `make install`.
- Supported on Apple silicon with macOS 14 or later. Intel Macs and older macOS are best
  effort, because Homebrew has no `rust` bottle for them. Linux is out of scope.
- The signature changes with every build, so macOS may ask for Full Disk Access again
  after an upgrade.
- Homebrew ignores upstream's `rust-toolchain.toml`. Check `rust-version` when bumping.
- No Metal compiler is needed as long as `gpui-kit` enables `runtime_shaders` on macOS
  (confirmed at 0.6.6). If that changes, add `depends_on xcode: :build`. CI won't catch
  it, because GitHub's macOS runners include Xcode.

### Licenses

- Add a LICENSE upstream before tagging a release. `brew audit --strict` doesn't flag a
  missing `license`, but unlicensed code can't be redistributed.
- Tools authored here default to `GPL-3.0-or-later`; `gists3` is MIT. The GPL text alone
  doesn't grant "or later", so upstream must say so in its README or package metadata.

## CI

### Audit

[`audit.yml`](../.github/workflows/audit.yml) audits, installs, and tests each changed
formula in its own job.

- The formula list comes from `Formula/`, so a new formula needs no workflow change.
- Changing `audit.yml`, or a diff base that can't be resolved, audits every formula.
- Only PR runs cancel in progress. Each `main` run covers just its own push, so
  cancelling one would leave its formulas unaudited.
- Don't add a `brew tap <path>` step. `setup-homebrew` already links the checkout into
  `Library/Taps`, and the two conflict.

### Livecheck

[`livecheck.yml`](../.github/workflows/livecheck.yml) runs every Monday at 14:00 UTC and
opens or updates one PR from `livecheck/bump`. A person has to approve it; see
[ADR 0002](adr/0002-require-human-approval-for-formula-bumps.md).

- [`bump_formula.py`](../.github/scripts/bump_formula.py) changes only `url`, `sha256`,
  and Python resources. New build dependencies must be added by hand.
- One formula's error doesn't stop the others from being bumped, but the job still fails.
- The workflow dispatches `audit.yml` itself, because pushes made with `GITHUB_TOKEN`
  don't trigger other workflows.
- The token reaches only the push and `gh` steps, never `brew` or the bump script.

### Repository settings

These controls aren't visible in the code:

- The `main` ruleset blocks deletion and force-pushes, and requires a PR with one
  approval. Admins can bypass it.
- Auto-merge is off, and there are no repository secrets.
- Only GitHub-owned actions and `Homebrew/actions/*` may run, pinned to a commit SHA.
- Workflow runs from outside contributors need approval.
- Actions may create PRs, which `livecheck.yml` needs. The same setting lets Actions
  approve PRs, so never run a workflow with `pull-requests: write` on untrusted input
  (no `pull_request_target`).

## Maintenance

To pick up a release before Monday, run `gh workflow run livecheck.yml`. To bump by hand:

1. Update `url`, then `sha256` from `curl -sL <url> | shasum -a 256`. For GitHub sources,
   hash the tag's source archive, not a release asset.
2. For `mgmt` and `sosig`, run `brew update-python-resources`.
3. Run the checks in the [readme](../readme.md#development), then open a PR.

If the tap is already installed from GitHub, test in a scratch tap and use fully
qualified names:

```bash
brew tap-new --no-git will-wright-eng/scratch
cp Formula/<name>.rb "$(brew --repo will-wright-eng/scratch)/Formula/"
brew audit --strict --online will-wright-eng/scratch/<name>
brew install --build-from-source will-wright-eng/scratch/<name>
brew test will-wright-eng/scratch/<name>
brew uninstall will-wright-eng/scratch/<name>
brew untap will-wright-eng/scratch
```

Two errors to expect:

- `brew install` may report `Failed to fix install linkage` with a
  `TapFormulaAmbiguityError` in a scratch tap. The formula is installed anyway.
- If `brew audit` crashes with a `NoMethodError` from a vendored gem, run
  `brew install-bundler-gems --add-groups=audit`.

## Open Work

Last checked 2026-12-30.

- [ ] **Release `rhapsode` v0.1.0 and make it public,** then replace the all-zero `sha256`
      in its formula. Installs fail until then.
- [ ] **Make `pinax` public.** Its archive URL returns 404 until then.
- [ ] **Bump `mgmt`.** Releases after 0.11.0 depend on `botocore[crt]`, which pulls in the
      compiled `awscrt` package. Expect the livecheck PR to fail until
      `depends_on "cmake" => :build` is added.
- [ ] **Confirm livecheck can open a PR.** Actions now have permission, but no run has had
      anything to bump since.
- [ ] **Check `disktree` by hand:** open the app from Finder through the `~/Applications`
      symlink, build with `--HEAD`, and uninstall cleanly.
- [ ] **Assert `mgmt --version`** in the formula's test.
- [ ] **Add a version to `g3`** upstream, then assert it in the formula's test.
- [ ] **Publish `social-signals` to PyPI.** GitHub's latest release is `v0.4.0`, but PyPI
      still has 0.3.1, which is what the formula tracks.
- [ ] **Enable immutable releases** in `gists3`, `mdcsv`, and `media-mgmt-cli`, then in
      `social-signals` once its releases match PyPI. A moved tag breaks installs.
- [ ] **Delete the stale `feat/formula` branch.** `main` supersedes it.

## References

- [ADR 0001: Build every formula from source](adr/0001-build-every-formula-from-source.md)
- [ADR 0002: Require human approval for formula bumps](adr/0002-require-human-approval-for-formula-bumps.md)
- [Homebrew Formula Cookbook](https://docs.brew.sh/Formula-Cookbook)
- [Homebrew Python for Formula Authors](https://docs.brew.sh/Python-for-Formula-Authors)
- [Homebrew `brew livecheck`](https://docs.brew.sh/Brew-Livecheck)
- [Homebrew License Guidelines](https://docs.brew.sh/License-Guidelines)
- [Homebrew/actions](https://github.com/Homebrew/actions): `setup-homebrew`
- [GitHub: Triggering a workflow from a workflow](https://docs.github.com/en/actions/using-workflows/triggering-a-workflow#triggering-a-workflow-from-a-workflow)
- [GitHub: Immutable releases](https://docs.github.com/en/code-security/supply-chain-security/understanding-your-software-supply-chain/immutable-releases)
- [GNU: How to Use GNU Licenses for Your Own Software](https://www.gnu.org/licenses/gpl-howto.html)
