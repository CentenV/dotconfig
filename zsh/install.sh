#!/usr/bin/env bash

DIRNAME=$(dirname "$0")

source "$DIRNAME/../lib.sh"

# gum is only used for output, so carry on in plain text without it.
source_gum || exit 1

step "check tools" need zsh fzf fastfetch helm kubectl

# oh-my-zsh
omz_dir="$HOME/.oh-my-zsh"
exists "$omz_dir" || \
  step "Clone oh-my-zsh" git clone https://github.com/ohmyzsh/ohmyzsh $omz_dir

# zsh-autosuggestions
zsh_autosuggestions_dir="$HOME/.zsh/zsh-autosuggestions"
exists "$zsh_autosuggestions_dir" || \
  step "Clone zsh-autosuggestions" git clone https://github.com/zsh-users/zsh-autosuggestions $zsh_autosuggestions_dir

# .zshenv
zshenv_path="$HOME/.zshenv"
exists "$zshenv_path" || step "Hard link ~/.zshenv" \
  ln $DIRNAME/.zshenv $zshenv_path

# .zshrc
zshrc_path="$HOME/.zshrc"
exists "$zshrc_path" || step "Hard link ~/.zshrc" \
  ln $DIRNAME/.zshrc $zshrc_path
