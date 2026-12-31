class Sonoxide < Formula
  desc "Inspect audio devices, defaults and per-process activity"
  homepage "https://github.com/will-wright-eng/sonoxide"
  url "https://github.com/will-wright-eng/sonoxide/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "5494be820c57d48d900abca0749a6d0e37e90f804585d73ed27c2ce09b943b46"
  license "GPL-3.0-or-later"
  head "https://github.com/will-wright-eng/sonoxide.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "rust" => :build
  depends_on macos: :sonoma

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # std_cargo_args adds --offline, but `make app` calls cargo itself.
    ENV["CARGO_NET_OFFLINE"] = "true"
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    system "make", "app"
    prefix.install "target/Sonoxide.app"
  end

  def caveats
    <<~EOS
      To open Sonoxide.app from Finder, link it into ~/Applications:
        mkdir -p ~/Applications
        ln -sfn #{opt_prefix}/Sonoxide.app ~/Applications/Sonoxide.app
      The app is ad-hoc signed, so macOS may ask for Bluetooth access
      again after an upgrade.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sonoxide --version")
    assert_equal 1, JSON.parse(shell_output("#{bin}/sonoxide devices --json"))["schema_version"]
    assert_match version.to_s, (prefix/"Sonoxide.app/Contents/Info.plist").read
    system "codesign", "--verify", "--strict", prefix/"Sonoxide.app"
  end
end
