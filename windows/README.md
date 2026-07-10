# Windows and WSL2

terminal/settings.json contains shared Windows Terminal defaults and the Solarized Osaka color scheme. It deliberately omits defaultProfile, generated profile GUIDs, and a hard-coded WSL distribution. Windows Terminal will continue to discover installed shells and WSL distributions dynamically.

Copy or link the settings file with scripts/install.ps1. If the installed Windows Terminal version merges generated profiles into profiles.list, retain those local entries rather than committing them.

WSL uses common/shell/.zshrc and common/tmux/.tmux.conf. The files under wsl/ add Linux-style user paths and clip.exe clipboard integration only.

Install the configured terminal font manually or change the local font face. No PowerShell profile is imposed by this repository yet.
