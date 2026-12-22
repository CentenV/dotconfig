#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

step "check tools"         need zsh fzf fastfetch helm kubectl
step "oh-my-zsh"           clone https://github.com/ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
step "zsh-autosuggestions" clone https://github.com/zsh-users/zsh-autosuggestions "$HOME/.zsh/zsh-autosuggestions"

# The config loads what was cloned above, so keep the old one if that failed.
[ $FAILED = 0 ] || exit 1

step "link .zshrc"         link .zshrc "$HOME/.zshrc"
step "link .zshenv"        link .zshenv "$HOME/.zshenv"

exit $FAILED
