class Starbrief < Formula
  desc "Show daily GitHub Trending repositories"
  homepage "https://github.com/ctrlaltship/starbrief"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.0/starbrief-v0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "b93295af922f65253448eb8ca659f37292ec16f00641c74289120eedc611bdd8"
    end

    on_intel do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.0/starbrief-v0.1.0-x86_64-apple-darwin.tar.gz"
      sha256 "e6ca87e5a59b767712ec8dba6a29a2ebab8228c96f147fb3810ff5b941f0ea7a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.0/starbrief-v0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "199d3857003654fc462649e7f96b7f26b0af0b972b304387e68141179e9b8c88"
    end

    on_intel do
      url "https://github.com/ctrlaltship/starbrief/releases/download/v0.1.0/starbrief-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "21289b0e1ef2c01234e19e42c000be890d5b9a6f279321939e444c8d44bdf2ae"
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
