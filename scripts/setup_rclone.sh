#!/usr/bin/env bash
set -euo pipefail
install_dir=${1:-"$HOME/.local/bin"}
mkdir -p -- "$install_dir"
found=$(command -v "rclone" || true)
if [[ -e "$install_dir/rclone" || -L "$install_dir/rclone" || -n "$found" ]]; then
    echo '[SKIP] rclone already exists'
    exit 0
fi
mise_bin=${2:-"$install_dir/mise"}
if [[ $# -lt 2 && ! -x "$mise_bin" ]]; then mise_bin=$(command -v mise || true); fi
if [[ ! -f "$mise_bin" || ! -x "$mise_bin" ]]; then
    case "$(uname -s)/$(uname -m)" in
        Linux/armv6l)
            printf '[SKIP] rclone skipped (mise is not supported on %s/%s)\n' "$(uname -s)" "$(uname -m)"
            exit 0
            ;;
    esac
    printf 'mise executable not found: %s\n' "$mise_bin" >&2
    exit 1
fi
work=$(mktemp -d "$install_dir/.rclone-XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
"$mise_bin" install-into rclone@latest "$work/package"
binary=$(find "$work/package" -type f -name rclone -print -quit)
[[ -n "$binary" && -x "$binary" ]] || { echo 'Missing rclone executable' >&2; exit 1; }
ln "$binary" "$install_dir/rclone"
echo "[OK] installed: $install_dir/rclone"
