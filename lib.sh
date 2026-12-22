# Helpers sourced by */install.sh
FAILED=0

step() { # step <label> <command...>
  local label=$1; shift
  if "$@"; then echo "ok   $label"; else echo "FAIL $label"; FAILED=1; fi
}

need() { # need <command...>
  local cmd missing=0
  for cmd in "$@"; do
    command -v "$cmd" >/dev/null || { echo "missing: $cmd" >&2; missing=1; }
  done
  return $missing
}

clone() { # clone <url> <dir>
  [ -d "$2" ] || git clone --depth 1 "$1" "$2"
}

link() { # link <file next to install.sh> <destination>; hardlinks, backs up what was there
  local src
  src="$(dirname "$0")/$1"
  [ -f "$src" ] || return 1
  [ "$src" -ef "$2" ] && return 0
  mkdir -p "$(dirname "$2")" || return 1
  if [ -e "$2" ] || [ -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%Y%m%d%H%M%S)" || return 1
  fi
  ln "$src" "$2"
}
