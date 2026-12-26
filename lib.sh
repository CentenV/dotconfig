# Helpers sourced by */install.sh

GUM_VERSION=2.0.2

FAILED=0 # set to 1 when any step fails
REPORT=  # one line per finished step
gum=     # path to gum, set by source_gum

# Display header
header() {
  local text=$1
  
  $gum style --border rounded --border-foreground 240 \
    --bold --padding="0 1" --margin "0 0" "$text"
}

# Prompt confirmation
confirm() {
  local message="$1"
  local default="${2:-false}"
  local reply

  if [ -n "$gum" ]; then
    "$gum" confirm "$message" --default="$default"
    return
  fi

  read -r -p "$message [y/N] " reply
  [[ $reply == [yY]* || ( -z $reply && $default == true ) ]]
}

# exists <path>
# Checks for a file, folder or symlink
# If there is one, asks whether to override it, and removes it on yes.
# Fails when nothing is left at the path, so a clone or link can be chained with ||.
exists() {
  local target="$1"

  [ -e "$target" ] || [ -L "$target" ] || return 1

  confirm "$target already exists. Override it?" && rm -rf -- "$target"

  [ -e "$target" ] || [ -L "$target" ]
}

# step <label> <command...>
# Runs the command and records whether it worked. The result is printed by report.
step() {
  local label=$1

  shift

  echo ">>> $@"

  if "$@"; then
    REPORT+="✅ $label"$'\n'
  else
    REPORT+="❌ $label"$'\n'
    FAILED=1
  fi
}

# Prints the step results in a gum box, or as plain text without gum.
report() {
  local folder title text

  [ -z "$REPORT" ] && return 0

  folder=$(cd "$(dirname "$0")" && pwd)
  title=$(basename "$folder")
  text="$title"$'\n\n'"${REPORT%$'\n'}" # without the last newline

  [ -n "$gum" ] && "$gum" style --border rounded --padding "0 1" "$text" 2>/dev/null && return 0

  printf '%s\n' "$text"
}
trap report EXIT # also covers scripts that stop early


# need <command...>
# Fails if any of the commands is not installed.
need() {
  local cmd
  local missing=0

  for cmd in "$@"; do
    if ! command -v "$cmd" >/dev/null; then
      echo "missing: $cmd" >&2
      missing=1
    fi
  done

  return $missing
}


# sha256_of <file>
sha256_of() {
  if command -v sha256sum >/dev/null; then
    sha256sum "$1" | cut -d ' ' -f 1
  else
    shasum -a 256 "$1" | cut -d ' ' -f 1
  fi
}


# download_gum <dir>
# Downloads the gum release, verifies its checksum and puts the binary in <dir>.
# The body is a subshell ( ), so the trap removes the temporary folder however it ends.
download_gum() (
  dir=$1

  need curl tar || exit 1

  arch=$(uname -m)
  [ "$arch" = aarch64 ] && arch=arm64

  name="gum_${GUM_VERSION}_$(uname -s)_$arch"
  url="https://github.com/charmbracelet/gum/releases/download/v$GUM_VERSION"

  tmp=$(mktemp -d) || exit 1
  trap 'rm -rf "$tmp"' EXIT

  archive="$tmp/$name.tar.gz"
  checksums="$tmp/checksums.txt"

  curl -fsSL -o "$archive" "$url/$name.tar.gz" || exit 1
  curl -fsSL -o "$checksums" "$url/checksums.txt" || exit 1

  expected=$(grep " $name.tar.gz\$" "$checksums" | cut -d ' ' -f 1)
  actual=$(sha256_of "$archive")
  if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
    echo "checksum mismatch: $name.tar.gz" >&2
    exit 1
  fi

  tar -xzf "$archive" -C "$tmp" || exit 1
  mkdir -p "$dir" || exit 1
  mv "$tmp/$name/gum" "$dir/gum" || exit 1
)


# is_gum <path>
# Checks that the path is a gum that runs.
is_gum() {
  "$1" --version >/dev/null 2>&1
}


# Finds gum, or installs it into ~/.local/bin if there is none, and sets $gum to its path.
# Call this at the start of an install.sh or master-install.sh. Fails if gum can't be installed.
source_gum() {
  local dir="$HOME/.local/bin"

  is_gum gum && gum=$(command -v gum) && return 0

  is_gum "$dir/gum" && gum="$dir/gum" && return 0

  echo "gum not found, installing gum $GUM_VERSION into $dir..." >&2
  if ! download_gum "$dir"; then
    echo "could not install gum" >&2
    return 1
  fi
  gum="$dir/gum"
}


# git clone <url> <dir>
# Does nothing if the folder already exists.
clone() {
  local url=$1
  local dir=$2

  mkdir -p "$dir"

  git clone --depth 1 "$url" "$dir"
}


# link <file next to install.sh> <destination>
# Hardlinks the file, and backs up what was at the destination.
link() {
  local src dest
  src="$(dirname "$0")/$1"
  dest=$2

  if [ ! -f "$src" ]; then
    echo "not found: $src" >&2
    return 1
  fi

  # Already linked
  [ "$src" -ef "$dest" ] && return 0

  mkdir -p "$(dirname "$dest")" || return 1

  # -L also catches broken symlinks, which -e does not
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.bak.$(date +%Y%m%d%H%M%S)" || return 1
  fi

  ln "$src" "$dest"
}
