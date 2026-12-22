#!/usr/bin/env bash

# Pick which */install.sh to run
cd "$(dirname "$0")" || exit 1

# Use the installed gum, else download a pinned copy into a per-user folder in /tmp.
GUM_VERSION=2.0.2
dir=/tmp/dotconfig-$(id -u)
gum=$(command -v gum) || gum=$dir/gum

if [ "$gum" = "$dir/gum" ]; then
  mkdir -m 700 "$dir" 2>/dev/null
  [ -d "$dir" ] && [ -O "$dir" ] && [ ! -L "$dir" ] || { echo "$dir is not a folder you own" >&2; exit 1; }
fi
if ! "$gum" --version >/dev/null 2>&1; then
  arch=$(uname -m)
  [ "$arch" = aarch64 ] && arch=arm64
  name="gum_${GUM_VERSION}_$(uname -s)_$arch"
  url="https://github.com/charmbracelet/gum/releases/download/v$GUM_VERSION"
  sha256=$(command -v sha256sum || echo "shasum -a 256")
  echo "downloading gum $GUM_VERSION..."
  curl -fsSL -o "$dir/$name.tar.gz" "$url/$name.tar.gz" &&
    curl -fsSL -o "$dir/checksums.txt" "$url/checksums.txt" &&
    (cd "$dir" && grep " $name.tar.gz\$" checksums.txt | $sha256 -c - >/dev/null) &&
    tar -xzf "$dir/$name.tar.gz" -C "$dir" &&
    mv "$dir/$name/gum" "$dir/gum" ||
    { echo "could not download gum" >&2; exit 1; }
  rm -rf "$dir/$name" "$dir/$name.tar.gz" "$dir/checksums.txt"
  gum="$dir/gum"
fi

choices=$(for f in */install.sh; do echo "${f%/install.sh}"; done |
  "$gum" choose --no-limit --header "Space to select, enter to install") || exit

status=0
for name in $choices; do
  echo "== $name"
  bash "$name/install.sh" || status=1
done
exit $status
