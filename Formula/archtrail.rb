# Written by scripts/update.sh: edit the script, not this file.
class Archtrail < Formula
  desc "Review architecture changes like code: diagrams, visual diffs, one catalog"
  homepage "https://archtrail.github.io/archtrail/"
  version "0.7.0"
  license "Apache-2.0"

  # Standalone builds with Node.js inside: no Node.js needed.
  on_macos do
    on_arm do
      url "https://github.com/archtrail/archtrail/releases/download/v0.7.0/archtrail-0.7.0-darwin-arm64.tar.gz"
      sha256 "d28a54c0ec49b6b1c465d71366bd57039a6eabd72c4d7e7f40594d4be48e741c"
    end
    on_intel do
      url "https://github.com/archtrail/archtrail/releases/download/v0.7.0/archtrail-0.7.0-darwin-x64.tar.gz"
      sha256 "83f9a4678c714d2c4bf1530365c81c0fd6ad228fef632c7d1b6ac8b79dad7efe"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/archtrail/archtrail/releases/download/v0.7.0/archtrail-0.7.0-linux-arm64.tar.gz"
      sha256 "4fac71ba2b95a3809763c788f0045a3ec88677f7d51c70153b52ff0ab06cb441"
    end
    on_intel do
      url "https://github.com/archtrail/archtrail/releases/download/v0.7.0/archtrail-0.7.0-linux-x64.tar.gz"
      sha256 "bf2d40430676488875fc23543b1416116b3b75a0ee36159f29235df37cab3eeb"
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/archtrail"
  end

  def caveats
    <<~EOS
      Mermaid, D2, Structurizr and draw.io diagrams need nothing else. To render PlantUML
      on this machine, install Java and PlantUML:
        brew install plantuml
        export PLANTUML_JAR="$(brew --prefix plantuml)/libexec/plantuml.jar"
      or use a Kroki server you run: https://archtrail.github.io/archtrail/p/guides-rendering.html
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/archtrail --version").strip
    (testpath/"docs/architecture/overview.mmd").write <<~MMD
      flowchart LR
        user[User] --> app[App]
    MMD
    system bin/"archtrail", "validate", "--no-mermaid"
  end
end
