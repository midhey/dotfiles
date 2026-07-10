# macOS

The macOS layer adds Homebrew initialization, optional NVM loading, `pbcopy` integration for tmux, a small Brewfile, safe defaults, and a minimal iTerm2 Dynamic Profile.

The Brewfile is intentionally not a dump of the current machine. Apply it explicitly with the installer or run:

```sh
brew bundle --file macos/Brewfile
```

The iTerm2 profile inherits visual defaults from the local `Default` profile and adds the required terminal font and key mappings:

- Command+Backspace sends Control+U.
- Option+Backspace sends Escape+Delete.
- Command+Left/Right sends Control+A/Control+E.
- Option+Left/Right sends Escape+B/Escape+F.
- Option+Forward Delete sends Escape+D.

iTerm2 watches `~/Library/Application Support/iTerm2/DynamicProfiles`. The installer links the JSON file into that directory. The committed GUID is a stable repository identifier, not an exported machine identifier.

`defaults.sh` is opt-in and prints a dry run unless called with `--apply`.
