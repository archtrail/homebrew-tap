#!/bin/sh
# Writes Formula/archtrail.rb for a release of archtrail/archtrail, from its SHA256SUMS.
#
#   scripts/update.sh [version]   (default: the latest release)
set -eu
repo=archtrail/archtrail
version="${1:-}"
if [ -z "$version" ]; then
  # The latest release's tag, from the redirect of /releases/latest.
  tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest")
  version="${tag##*/}"
fi
version="${version#v}"
base="https://github.com/$repo/releases/download/v$version"
sums=$(curl -fsSL "$base/SHA256SUMS")

sum() {
  value=$(printf '%s\n' "$sums" | grep " archtrail-$version-$1.tar.gz\$" | cut -d' ' -f1)
  [ -n "$value" ] || { echo "no checksum for archtrail-$version-$1.tar.gz" >&2; exit 1; }
  echo "$value"
}
darwin_arm64=$(sum darwin-arm64)
darwin_x64=$(sum darwin-x64)
linux_arm64=$(sum linux-arm64)
linux_x64=$(sum linux-x64)

cd "$(dirname "$0")/.."
cat > Formula/archtrail.rb <<EOF
# Written by scripts/update.sh: edit the script, not this file.
class Archtrail < Formula
  desc "Review architecture changes like code: diagrams, visual diffs, one catalog"
  homepage "https://archtrail.github.io/archtrail/"
  version "$version"
  license "Apache-2.0"

  # Standalone builds with Node.js inside: no Node.js needed.
  on_macos do
    on_arm do
      url "$base/archtrail-$version-darwin-arm64.tar.gz"
      sha256 "$darwin_arm64"
    end
    on_intel do
      url "$base/archtrail-$version-darwin-x64.tar.gz"
      sha256 "$darwin_x64"
    end
  end

  on_linux do
    on_arm do
      url "$base/archtrail-$version-linux-arm64.tar.gz"
      sha256 "$linux_arm64"
    end
    on_intel do
      url "$base/archtrail-$version-linux-x64.tar.gz"
      sha256 "$linux_x64"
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
        export PLANTUML_JAR="\$(brew --prefix plantuml)/libexec/plantuml.jar"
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
EOF
echo "Formula/archtrail.rb: $version"
