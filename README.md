# Ctrl Alt Ship Homebrew tap

Install command-line tools from Ctrl Alt Ship.

| Formula | What it installs | Platforms |
| --- | --- | --- |
| [graveyard](https://github.com/ctrlaltship/graveyard) | Ghostty session recovery and a terminal sidebar for coding agents | macOS on Apple Silicon or Intel |
| [acpee](https://github.com/ctrlaltship/acpee) | An MCP server and daemon for coding agents, with private Codex and Claude ACP adapters | macOS and Linux on ARM64 or x86_64 |
| [starbrief](https://github.com/ctrlaltship/starbrief) | Daily GitHub Trending digests for terminals and pipelines | macOS and Linux on ARM64 or x86_64 |

## Graveyard

```sh
brew install ctrlaltship/tap/graveyard
graveyard setup --dry-run
```

Graveyard uses Ghostty 1.4 or newer. Apple Silicon Macs install the upstream binary. Intel Macs build the tagged source using a temporary, checksummed Rust toolchain. Run `graveyard setup` to enable recovery for your account, then open a new Ghostty tab. Run `graveyard uninstall` to remove its account integration before uninstalling the formula.

## acpee

```sh
brew install ctrlaltship/tap/acpee
acpee profiles
```

Install and sign in to the coding CLIs you use. The adapters use those local CLIs. To connect an MCP client, configure it to launch `acpee stdio`.

## starbrief

```sh
brew install ctrlaltship/tap/starbrief
starbrief --language rust --rank both
```

## Updates

Run `brew update` and `brew upgrade` to get new versions. The tap checks the upstream repositories hourly for stable releases and tests candidate formulae on all supported platforms before publishing them. The separately distributed Claude adapter is pinned in the acpee formula.
