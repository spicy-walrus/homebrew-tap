class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  deprecate! date: "2026-12-24", because: "is called zesty-fault-proxy now",
             replacement_formula: "spicy-walrus/tap/zesty-fault-proxy"

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.6.0/zesty-fault-proxy-v0.6.0-aarch64-apple-darwin.tar.gz"
      sha256 "17c11222aa69a326b10ef6a6407389bfa067b93715836705188c2dadb74ae218"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.6.0/zesty-fault-proxy-v0.6.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "99845f63df1f7f23d39b718ad08585e6454f89531f08202d1e37655838b6be9f"
    end
  end

  conflicts_with "spicy-walrus/tap/zesty-fault-proxy", because: "both install the same two commands"

  def install
    bin.install "zesty-fault-proxy"
    bin.install_symlink "zesty-fault-proxy" => "fault-proxy" # the old name, until 0.8
    pkgshare.install "examples", "schema", "adapters", "skills"
    doc.install "README.md", "SECURITY.md", "docs"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zesty-fault-proxy --version")
    assert_match version.to_s, shell_output("#{bin}/fault-proxy --version")
    (testpath/"rules.yaml").write <<~YAML
      version: 1
      targets: [api.example.test]
      rules:
        - id: down
          match: { path: /status }
          respond: { status: 503 }
    YAML
    system bin/"zesty-fault-proxy", "lint", "rules.yaml"
    assert_match "down", shell_output("#{bin}/zesty-fault-proxy rules explain rules.yaml GET https://api.example.test/status")
  end
end
