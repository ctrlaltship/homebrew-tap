class Starbrief < Formula
  desc "Show daily GitHub Trending repositories"
  homepage "https://github.com/ctrlaltship/starbrief"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.1/starbrief-v0.1.1-aarch64-apple-darwin.tar.gz"
      sha256 "af59d1de755f93076aa84103918cb0ff7d84f343d0cc358cfd50b70b4978ab58"
    end

    on_intel do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.1/starbrief-v0.1.1-x86_64-apple-darwin.tar.gz"
      sha256 "047afe61129d3a0502923bd7b868414c4cd13e7fdaf5affab8cbdd9cce4d2793"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.1/starbrief-v0.1.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7f6ee8cb5a95acc2ab6d3f574786054f9b1acad45ab55a15ca08cc6ee099ee21"
    end

    on_intel do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.1/starbrief-v0.1.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "0ba4794d7c2b866067b1b8505cbcfe8a92b840d530691b602175e5b6e192dce8"
    end
  end

  def install
    bin.install "starbrief"
  end

  test do
    assert_equal "starbrief #{version}", shell_output("#{bin}/starbrief --version").strip
    assert_match "--rank", shell_output("#{bin}/starbrief --help")
  end
end
