#!/bin/sh
# dist/brew-formula.sh — writes the Homebrew formula of a published release:
#
#   dist/brew-formula.sh 4.16.0 > ../homebrew-tap/Formula/nihil.rb
#
# It reads the release's two .sha256 files from GitHub, so it runs after the release workflow has
# published the packages. The formula goes in github.com/nihillang/homebrew-tap, the tap behind
# `brew install nihillang/tap/nihil`; commit it there after each release.
set -eu
[ $# -eq 1 ] || { echo "usage: dist/brew-formula.sh VERSION" >&2; exit 2; }
version=${1#v}
base=https://github.com/nihillang/nihil/releases/download/v$version
sha() {
    s=$(curl -fsSL "$base/nihil-$1.tar.gz.sha256" | cut -d ' ' -f 1) || { echo "dist/brew-formula.sh: no release v$version for $1" >&2; exit 1; }
    case "$s" in
        [0-9a-f]*) [ ${#s} -eq 64 ] || { echo "dist/brew-formula.sh: bad checksum for $1" >&2; exit 1; } ;;
        *) echo "dist/brew-formula.sh: bad checksum for $1" >&2; exit 1 ;;
    esac
    printf '%s' "$s"
}
mac=$(sha macos-arm64)
linux=$(sha linux-x86_64)
linux_arm=$(sha linux-arm64)
cat <<RUBY
class Nihil < Formula
  desc "Programming language with no keywords, compiled straight to native code"
  homepage "https://nihil-lang.dev"
  license "MIT"

  on_macos do
    on_arm do
      url "$base/nihil-macos-arm64.tar.gz"
      sha256 "$mac"
    end
  end

  on_linux do
    on_intel do
      url "$base/nihil-linux-x86_64.tar.gz"
      sha256 "$linux"
    end
    on_arm do
      url "$base/nihil-linux-arm64.tar.gz"
      sha256 "$linux_arm"
    end
  end

  def install
    odie "Nihil supports macOS on Apple silicon, and Linux on x86_64 and on ARM64" if OS.mac? && Hardware::CPU.intel?
    prefix.install Dir["*"]
  end

  def caveats
    on_macos do
      <<~EOS
        Compiling needs the Xcode Command Line Tools (xcode-select --install).
        The IDE: nihil ide
      EOS
    end
    on_linux do
      on_arm do
        "Compiling needs as and ld (binutils)."
      end
    end
  end

  test do
    (testpath/"hello.nihil").write ">> \\"Hello, Nihil!\\\\n\\";\\n"
    assert_equal "Hello, Nihil!\\n", shell_output("#{bin}/nihil run #{testpath}/hello.nihil")
    system bin/"nihil", testpath/"hello.nihil", testpath/"hello"
    assert_equal "Hello, Nihil!\\n", shell_output(testpath/"hello")
  end
end
RUBY
