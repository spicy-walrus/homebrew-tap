class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.5.0/fault-proxy-v0.5.0-aarch64-apple-darwin.tar.gz"
      sha256 "2640089d23469f040ea997e29fc37512e5e54027bd5a20254ec37418ac371fa4"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.5.0/fault-proxy-v0.5.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "572adcc9734d7d4209e1502936ab6ce98a8fee8ee09892a78f203b33d3019274"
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
