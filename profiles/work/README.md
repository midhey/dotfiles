# macOS work profile

Preview the work profile links and both Brewfiles from the repository root.

```sh
./scripts/install.sh --profile work --brew --dry-run
```

`--profile work` loads the shared macOS configuration and the
[Powerlevel10k classic preset](shell/p10k.zsh). The work shell also accepts
your own `~/.p10k.zsh` for personal prompt changes.

Select **Dotfiles Work** in iTerm2's Profiles menu. The
[iTerm2 profile](iterm2-profile.json) includes the light and dark colors,
CodeNewRoman Nerd Font and the original key mappings.

With `--brew`, the installer applies the [macOS Brewfile](../../macos/Brewfile)
and the [work Brewfile](Brewfile), which adds Powerlevel10k, pipx and Poetry.
Review both against the applications and package sources approved for the work Mac.

Use the [Git example](gitconfig.local.example) to fill in the work identity
in `~/.gitconfig.local`. Use the [Zsh example](zshrc.local.example) to add
work aliases and paths in `~/.zshrc.local`. Merge into existing local files
if present. The shared configuration loads both files.

The [shared tmux configuration](../../common/tmux/.tmux.conf) declares six
plugins and loads TPM from `~/.tmux/plugins/tpm`.

The private backup contains the original `.zshrc`, `.zprofile` and `.zshenv`,
Karabiner device mappings, selected PhpStorm settings, SSH hosts and MCP
references. Review the login paths and device mappings against the work Mac
before restoring them. Set up SSH and Git authentication on the destination
Mac and select the Node, JDK and PHP versions required by the work projects.
