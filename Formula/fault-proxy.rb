class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  deprecate! date: "2026-12-24", because: "is called zesty-fault-proxy now",
             replacement_formula: "spicy-walrus/tap/zesty-fault-proxy"

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.7.0/zesty-fault-proxy-v0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "c8ec1d56a597a5789ecdde6da87617eac9fb003bc57186cd5cf2d217bc2ce0b2"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.7.0/zesty-fault-proxy-v0.7.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ae194c6e005f5047cb30db17d58b998ffccc1d2621de2312506cf6f5c9c50775"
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
