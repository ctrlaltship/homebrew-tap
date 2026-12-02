class Graveyard < Formula
  desc "Coordinate coding agents in native Ghostty terminals"
  homepage "https://github.com/ctrlaltship/graveyard"
  license "MIT"

  depends_on :macos

  on_macos do
    on_arm do
      url "https://github.com/ctrlaltship/graveyard/releases/download/v0.2.1/graveyard-0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "705516ee92a4119385d0fdf57cc5552442f9281cf19a43cfd5454f0c6d44c1b7"
    end

    on_intel do
      url "https://github.com/ctrlaltship/graveyard/archive/refs/tags/v0.2.1.tar.gz"
      sha256 "04cc366296dddbb0b7cb3093a43ec259e5055897d65d47c07cc449d182e780eb"

      depends_on "rust" => :build
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args if Hardware::CPU.intel?
  end

  def install
    if Hardware::CPU.intel?
      system "cargo", "install", *std_cargo_args
      system "cargo", "run", "--offline", "--locked", "--example", "notices", "--", "THIRD_PARTY_NOTICES.txt"
    else
      bin.install "graveyard"
    end
    pkgshare.install "LICENSE", "THIRD_PARTY_NOTICES.txt"
    doc.install "README.md", "CONTRIBUTING.md", "docs"
  end

  def caveats
    <<~EOS
      Enable recovery for your account:
        graveyard setup --dry-run
        graveyard setup

      Open a new Ghostty tab and allow Automation access when prompted.
      Inspect capture with: graveyard status

      After upgrading, rerun graveyard setup.

      Before removing Graveyard, remove its account integration:
        graveyard uninstall
        brew uninstall graveyard

      Saved conversation state is retained.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/graveyard --version")
    %w[
      ZDOTDIR XDG_CONFIG_HOME CODEX_HOME CLAUDE_CONFIG_DIR GROK_HOME
      OPENCODE_CONFIG_DIR OPENCODE_TUI_CONFIG
    ].each { |key| ENV.delete(key) }
    system bin/"graveyard", "--state-dir", testpath/"state", "setup", "--dry-run", "--no-launch"
    refute_path_exists testpath/"state"
  end
end
