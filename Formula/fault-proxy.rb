class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.4.1/fault-proxy-v0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "a4384310833f9da0c86cde91af8149a4477b2e2b3d77d2e60c12b8c7e9053ceb"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.4.1/fault-proxy-v0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "3e840a8417057826cad2daa8b0ca4a9d8c77827ca18c7d2072e0093e18b98e1e"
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
