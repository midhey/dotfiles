# Keep non-interactive shells predictable.
[[ -o interactive ]] || return

path_prepend() {
  [[ -d "$1" ]] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) export PATH="$1:$PATH" ;;
  esac
}

# Load the small platform layer from this repository when available.
typeset -g DOTFILES_ROOT="${${(%):-%x}:A:h:h:h}"
case "$(uname -s)" in
  Darwin)
    [[ -r "$DOTFILES_ROOT/macos/shell/zshrc.zsh" ]] && source "$DOTFILES_ROOT/macos/shell/zshrc.zsh"
    ;;
  Linux)
    if [[ -r /proc/version ]] && grep -qi microsoft /proc/version; then
      [[ -r "$DOTFILES_ROOT/windows/wsl/zshrc.zsh" ]] && source "$DOTFILES_ROOT/windows/wsl/zshrc.zsh"
    else
      [[ -r "$DOTFILES_ROOT/linux/shell/zshrc.zsh" ]] && source "$DOTFILES_ROOT/linux/shell/zshrc.zsh"
    fi
    ;;
esac

export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-$EDITOR}"
export LANG="${LANG:-en_US.UTF-8}"

HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt append_history hist_ignore_dups hist_reduce_blanks share_history

autoload -Uz compinit
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"

bindkey -e
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

alias ..='cd ..'
alias ...='cd ../..'
alias cls='clear'
alias ll='ls -la'
alias gs='git status'
alias glo='git log --oneline --decorate'
alias gd='git diff'
alias gpl='git pull'
alias gp='git push'
alias ga='git add'
alias gc='git commit'
alias gco='git switch'

if (( $+commands[eza] )); then
  alias lt='eza -lah --git --icons --color=auto'
  alias ltree='eza --tree --level=2 --icons --git'
fi

# Optional plugins are sourced from one location only. Package managers may
# provide them there; the shell remains usable when they are not installed.
for plugin in \
  /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  if [[ -r "$plugin" ]]; then
    source "$plugin"
    break
  fi
done

for plugin in \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  if [[ -r "$plugin" ]]; then
    source "$plugin"
    break
  fi
done

unset plugin

# Identity, SDK versions, employer aliases, and host-specific paths go here.
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
