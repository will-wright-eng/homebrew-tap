# Build every formula from source

Every formula in this tap compiles an upstream release tag or PyPI sdist on the user's
machine, even where upstream publishes binaries (`hc`'s goreleaser assets, `disktree`'s
app zips). Homebrew's Gatekeeper deprecation targets unsigned downloads, and a locally
built executable is never quarantined. One approach also covers Go, Rust, Python, and a
GUI app. The cost is slower installs, from seconds to a few minutes per tool.

## Considered Options

- **Prebuilt assets or a cask:** installs in seconds, but unsigned binaries hit
  Gatekeeper, and the tap would depend on upstream's release assets.
- **Bottles:** would mean adopting `brew test-bot` and its publish workflows. Whether a
  poured bottle keeps `disktree.app`'s signature valid is also unverified.
