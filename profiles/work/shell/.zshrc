[[ -o interactive ]] || return

typeset _work_shell_dir="${${(%):-%x}:A:h}"
typeset _work_p10k_theme
for _work_p10k_theme in \
  "${HOMEBREW_PREFIX:-/opt/homebrew}/share/powerlevel10k/powerlevel10k.zsh-theme" \
  /usr/local/share/powerlevel10k/powerlevel10k.zsh-theme \
  "${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme"; do
  [[ -r "$_work_p10k_theme" ]] && break
done

if [[ -r "$_work_p10k_theme" && -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source "$_work_shell_dir/../../../common/shell/.zshrc"

if [[ -r "$_work_p10k_theme" ]]; then
  source "$_work_p10k_theme"
  if [[ -r "${ZDOTDIR:-$HOME}/.p10k.zsh" ]]; then
    source "${ZDOTDIR:-$HOME}/.p10k.zsh"
  else
    source "$_work_shell_dir/p10k.zsh"
  fi
fi
unset _work_shell_dir _work_p10k_theme
