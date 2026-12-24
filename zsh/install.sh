#!/usr/bin/env bash

source "$(dirname "$0")/../lib.sh"

# gum is only used for output, so carry on in plain text without it.
source_gum || echo "charmbracelet/gum not found. using plain text" >&2

step "check tools" need zsh fzf fastfetch helm kubectl

omz_dir="$HOME/.oh-my-zsh"
zsh_autosuggestions_dir="$HOME/.zsh/zsh-autosuggestions"

set -x

# oh-my-zsh
dir_exists $omz_dir && confirm "$omz_dir already exists. Override it?" && rm -rf $omz_dir
! dir_exists $omz_dir && git clone https://github.com/ohmyzsh/ohmyzsh $omz_dir

# zsh-autosuggestions
dir_exists $zsh_autosuggestions_dir && confirm "$zsh_autosuggestions_dir already exists. Override it?" && rm -rf $zsh_autosuggestions_dir
! dir_exists $zsh_autosuggestions_dir && git clone https://github.com/zsh-users/zsh-autosuggestions $zsh_autosuggestions_dir

# ln .zshrc "$HOME/.zshrc"
# ln .zshenv "$HOME/.zshenv"
