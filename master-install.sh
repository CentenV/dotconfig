#!/usr/bin/env bash

# Change directories to ensure script only runs in same directory
cd "$(dirname "$0")" || exit 1

# Load lib
source ./lib.sh

# Prints the name of every folder that has an install.sh
list_installers() {
  local file

  for file in */install.sh; do
    dirname "$file"
  done
}

main() {
  local choices name
  local status=0

  # Menu needs gum
  source_gum || exit 1

  # Install choices
  choices=$(list_installers | "$gum" choose --no-limit --header "Tab/x to select, ENTER to install")

  # Exit on no selection/error
  status=$?
  [ $status -ne 0 ] && exit $status
  
  for name in $choices; do
    header "$name"
    bash "$name/install.sh" || status=1
  done

  exit $status
}

main
