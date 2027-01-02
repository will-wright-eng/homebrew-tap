class Rhapsode < Formula
  desc "Local ledger of projects and the progress agents report on them"
  homepage "https://github.com/will-wright-eng/rhapsode"
  url "https://github.com/will-wright-eng/rhapsode/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "813e1a901e09ec17992a2f79cacfea01d0588b80c7759727dae91ce69c638cf0"
  license "GPL-3.0-or-later"
  head "https://github.com/will-wright-eng/rhapsode.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on "go" => :build

  def install
    %w[rhap rhapsode-server].each do |cmd|
      system "go", "build", *std_go_args(ldflags: :goreleaser, output: bin/cmd), "./cmd/#{cmd}"
    end
  end

  service do
    run opt_bin/"rhapsode-server"
    keep_alive true
    log_path var/"log/rhapsode.log"
    error_log_path var/"log/rhapsode.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rhap --version")

    port = free_port
    pid = spawn bin/"rhapsode-server", "-listen", "127.0.0.1:#{port}", "-db", testpath/"rhapsode.db"
    begin
      sleep 2
      assert_match "tool", shell_output("#{bin}/rhap --server http://127.0.0.1:#{port} kinds")
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
