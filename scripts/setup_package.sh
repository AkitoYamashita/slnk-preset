#!/usr/bin/env bash
# Shared installer for the small OS packages used by this preset.
set -euo pipefail
pkg=${1:?Package required}
case "$pkg" in git|vim|tmux|htop|rsync|make|build-essential) ;; *) echo 'Unsupported package' >&2; exit 2 ;; esac

if [[ "$pkg" != build-essential ]] && found=$(command -v "$pkg" 2>/dev/null); then
    printf '[SKIP] %s already exists: %s\n' "$pkg" "$found"
    exit 0
fi

case "$(uname -s)" in
    Linux)
        if ! command -v apt-get >/dev/null 2>&1; then
            echo "[SKIP] $pkg: automatic installation supports Ubuntu/Debian only."
            exit 0
        fi
        prefix=()
        if [[ $(id -u) -ne 0 ]]; then
            command -v sudo >/dev/null 2>&1 || { echo 'sudo or root is required.' >&2; exit 1; }
            prefix=(sudo)
        fi
        "${prefix[@]}" env DEBIAN_FRONTEND=noninteractive apt-get update
        "${prefix[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$pkg"
        ;;
    Darwin)
        if [[ "$pkg" == build-essential ]] || ! command -v brew >/dev/null 2>&1; then
            echo "[SKIP] $pkg: install the required build tools/Homebrew manually."
            exit 0
        fi
        brew install "$pkg"
        ;;
    *) echo "[SKIP] $pkg: automatic installation is unsupported on $(uname -s)."; exit 0 ;;
esac
echo "[OK] installed: $pkg"
