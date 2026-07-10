# Repository guidelines

## Purpose

This repository contains a small, understandable, and public set of dotfiles for quickly configuring a development environment. It is not a full system backup, an application-state archive, or an inventory of everything installed on one machine.

Supported environments are macOS, Linux, Windows, and WSL2. Shared configuration belongs under `common/`; operating-system-specific configuration belongs under `macos/`, `linux/`, or `windows/`.

Neovim and all Neovim-related files are currently out of scope.

## Layout

- `common/`: portable shell, Git, and tmux configuration.
- `macos/`: Homebrew, safe macOS defaults, Karabiner, and terminal configuration.
- `linux/`: Linux-only shell additions and package documentation.
- `windows/`: Windows Terminal, PowerShell, and WSL-specific configuration.
- `scripts/`: idempotent installers and validation helpers.

Avoid duplicating shared configuration between platform directories. A platform file should add only the behavior that cannot live in `common/`.

## Adding files

Add a file only when it is actively used, provides clear setup value, has a documented installation path, and is safe to publish. Prefer a small hand-maintained configuration, package list, or export command over copying an application directory.

Never add:

- private keys, tokens, passwords, credentials, cookies, or authorization files;
- `.env` files, shell history, browser profiles, Keychain data, or cloud CLI state;
- caches, logs, sessions, saved application state, local databases, or generated files;
- machine identifiers, automatically generated profile GUIDs, absolute home paths, or application-managed LaunchAgents;
- Neovim configuration until its scope is explicitly reconsidered.

Machine-specific values belong in ignored local files such as `~/.zshrc.local` and `~/.gitconfig.local`. Examples committed to the repository must use placeholders rather than real identities or hostnames.

## Installation safety

Installation must be idempotent. Installers must support a dry run, select files for the detected platform, and never silently overwrite an existing file. Back up an existing destination or require explicit confirmation before replacing it.

Homebrew packages and macOS defaults are opt-in operations. Linux and WSL paths must never execute macOS commands. Windows uses the separate PowerShell installer.

Do not push changes to a remote automatically.

## Agent workflow

1. Detect the current platform.
2. Read these rules and the relevant platform directory.
3. Inspect existing user files without reading secrets or history.
4. Show the intended plan and review the diff.
5. Only then create links or copy configuration.
6. Run syntax checks and a secret scan after changes.

Before committing, keep the diff limited to one logical change and run the relevant checks:

```sh
zsh -n common/shell/.zshrc
bash -n scripts/install.sh macos/defaults.sh
jq empty macos/terminal/iterm2-profile.json
jq empty windows/terminal/settings.json
git diff --check
scripts/check-secrets.sh
scripts/install.sh --dry-run
```

If PowerShell is available, also parse `scripts/install.ps1` with its native parser. Do not commit when a required check fails.
