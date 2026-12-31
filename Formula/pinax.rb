class Pinax < Formula
  desc "Terminal board of your GitHub repos and the PRs awaiting your review"
  homepage "https://github.com/will-wright-eng/pinax"
  url "https://github.com/will-wright-eng/pinax/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "e66a91cedc253edee0eda34d6800a32a86d40064532dbeb27a28df325dc6db18"
  license "GPL-3.0-or-later"
  head "https://github.com/will-wright-eng/pinax.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "rust" => :build
  depends_on "gh"
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      Log in with `gh auth login`, then start the background sync:
        pinax agent install
      Before uninstalling pinax, remove it:
        pinax agent uninstall
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pinax --version")
    assert_match "not installed", shell_output("#{bin}/pinax agent status 2>&1", 1)
  end
end
