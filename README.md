# dotfiles

Small, public, and intentionally curated configuration for a terminal-focused development environment on macOS, Linux, Windows, and WSL2.

The repository restores portable shell, Git, and tmux defaults plus a few platform-specific settings. It does not restore application state, credentials, project files, editor environments, every installed package, or a complete backup of a machine. Neovim is deliberately outside the current scope.

## Layout

```text
common/     portable shell, Git, and tmux configuration
macos/      Homebrew, safe defaults, Karabiner, and iTerm2
linux/      Linux shell additions and package notes
windows/    Windows Terminal, PowerShell, and WSL additions
scripts/    idempotent installers and checks
```

Shared files live in `common/`. Platform directories only contain additions that cannot be expressed portably.

## Installation

Always inspect a dry run first:

```sh
git clone https://github.com/midhey/dotfiles.git ~/dotfiles
cd ~/dotfiles
./scripts/install.sh --dry-run
./scripts/install.sh
```

The Unix installer detects macOS, Linux, and WSL2. It creates links only for the selected platform. Existing destinations are not silently overwritten; when replacement is requested, they are backed up first.

Homebrew and macOS defaults are never applied by the default installation:

```sh
./scripts/install.sh --brew
./scripts/install.sh --macos-defaults
```

On Windows, run the PowerShell installer from a regular PowerShell session:

```powershell
.\scripts\install.ps1 -DryRun
.\scripts\install.ps1
```

Detailed platform notes and manual steps live in the corresponding directory.

On macOS, the [work profile](profiles/work/README.md) includes a Powerlevel10k
preset, an iTerm2 profile, local override examples, and development packages.

## Local overrides

Personal identity, employer-specific commands, hostnames, SDK versions, and machine-local paths do not belong in this public repository. Put them in:

- `~/.zshrc.local`
- `~/.gitconfig.local`

Both files are loaded when present and are ignored by Git.

## Backups and rollback

The installer is designed to be rerunnable. A link already pointing to this repository is left unchanged. A conflicting destination is reported; replacement requires an explicit option and creates a timestamped backup. Most backups sit alongside the original files. iTerm2 profile backups go one level above `DynamicProfiles`.

To roll back, remove the created link and restore the corresponding backup. The installer does not delete backups.

## Manual steps

- Install the terminal font referenced by the macOS terminal profile.
- Import or enable the minimal iTerm2 Dynamic Profile on macOS.
- Choose the correct local WSL distribution in Windows Terminal.
- Create local identity and machine-specific override files as needed.

## Secrets

Never commit private keys, tokens, `.env` files, credentials, cookies, shell history, browser data, application authorization, or saved application state. Run the repository secret check before every commit. If a secret has ever been committed, removing it from the current tree is not sufficient; rotate it and decide separately whether public history must be rewritten.

See [AGENTS.md](AGENTS.md) for contribution and automation rules.
