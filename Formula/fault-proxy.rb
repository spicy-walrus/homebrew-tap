class FaultProxy < Formula
  desc "Programmable HTTPS fault proxy for mobile and web tests"
  homepage "https://github.com/spicy-walrus/zesty-fault-proxy"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.5.1/fault-proxy-v0.5.1-aarch64-apple-darwin.tar.gz"
      sha256 "f956de4b726c18e317c5baba74d41387ea9937c881e7ae628cd375bbd3c8e8e3"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/spicy-walrus/zesty-fault-proxy/releases/download/v0.5.1/fault-proxy-v0.5.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5ed7ba377d6807d1a1f0bcdb2e8325ea69fdf1c639431a466df44d1e4a3f93c9"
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
