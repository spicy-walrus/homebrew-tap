class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.4.0/fault-proxy-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "71a501c6ce04a11d3d9535f2eddb1de935e48505ec8bbdc89508f4a4829c0fbd"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.4.0/fault-proxy-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e2074ac1fb90d2074400c95b160c430a222766e292a555bafd5f183e8fbfd34a"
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
