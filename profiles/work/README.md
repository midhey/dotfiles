# macOS work profile

Preview the shared macOS links and both Brewfiles from the repository root.

```sh
./scripts/install.sh --profile work --brew --dry-run
```

`--profile work` uses the common macOS configuration. With `--brew`, the
installer applies the [macOS Brewfile](../../macos/Brewfile) and the [work
Brewfile](Brewfile), which adds pipx and Poetry. Review both against the
applications and package sources approved for the work Mac.

Use the [Git example](gitconfig.local.example) to fill in the work identity
in `~/.gitconfig.local`. Use the [Zsh example](zshrc.local.example) to add
work aliases and paths in `~/.zshrc.local`. Merge into existing local files
if present. The shared configuration loads both files.

Before deploying, confirm the required Node, JDK and PHP versions from the
work projects. Set up SSH and Git authentication on the work Mac. Review
Karabiner device mappings, PhpStorm settings, and approved MCP servers
individually before enabling them.
