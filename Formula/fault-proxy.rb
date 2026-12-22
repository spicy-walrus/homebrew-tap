class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.3.0/fault-proxy-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "3daae7a5324dd762bfebc9ecbbac14e9e33ce13ea99638761cc8e94a80ccfd2a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.3.0/fault-proxy-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "23d315f5c9fec4955a94793bdde892e10f384bdbd386c53134820658c0faad32"
    end
  end

  def install
    bin.install "fault-proxy"
    pkgshare.install "examples", "schema", "adapters", "skills"
    doc.install "README.md", "SECURITY.md", "docs"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fault-proxy --version")
    (testpath/"rules.yaml").write <<~YAML
      version: 1
      targets: [api.example.test]
      rules:
        - id: down
          match: { path: /status }
          respond: { status: 503 }
    YAML
    system bin/"fault-proxy", "lint", "rules.yaml"
    assert_match "down", shell_output("#{bin}/fault-proxy rules explain rules.yaml GET https://api.example.test/status")
  end
end
