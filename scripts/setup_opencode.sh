#!/usr/bin/env bash
set -euo pipefail
install_dir=${1:-"$HOME/.local/bin"}
mkdir -p -- "$install_dir"
found=$(command -v "opencode" || true)
if [[ -e "$install_dir/opencode" || -L "$install_dir/opencode" || -n "$found" ]]; then
    echo '[SKIP] opencode already exists'
    exit 0
fi
mise_bin=${2:-"$install_dir/mise"}
if [[ $# -lt 2 && ! -x "$mise_bin" ]]; then mise_bin=$(command -v mise || true); fi
if [[ ! -f "$mise_bin" || ! -x "$mise_bin" ]]; then
    case "$(uname -s)/$(uname -m)" in
        Linux/armv6l)
            printf '[SKIP] opencode skipped (mise is not supported on %s/%s)\n' "$(uname -s)" "$(uname -m)"
            exit 0
            ;;
    esac
    printf 'mise executable not found: %s\n' "$mise_bin" >&2
    exit 1
fi
work=$(mktemp -d "$install_dir/.opencode-XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
"$mise_bin" install-into opencode@latest "$work/package"
binary=$(find "$work/package" -type f -name opencode -print -quit)
[[ -n "$binary" && -x "$binary" ]] || { echo 'Missing opencode executable' >&2; exit 1; }
ln "$binary" "$install_dir/opencode"
echo "[OK] installed: $install_dir/opencode"
