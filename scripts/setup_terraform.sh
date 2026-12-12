#!/usr/bin/env bash
set -euo pipefail
install_dir=${1:-"$HOME/.local/bin"}
mkdir -p -- "$install_dir"
found=$(command -v "terraform" || true)
if [[ -e "$install_dir/terraform" || -L "$install_dir/terraform" || -n "$found" ]]; then
    echo '[SKIP] terraform already exists'
    exit 0
fi
mise_bin=${2:-"$install_dir/mise"}
if [[ $# -lt 2 && ! -x "$mise_bin" ]]; then mise_bin=$(command -v mise || true); fi
if [[ ! -f "$mise_bin" || ! -x "$mise_bin" ]]; then
    case "$(uname -s)/$(uname -m)" in
        Linux/armv6l)
            printf '[SKIP] terraform skipped (mise is not supported on %s/%s)\n' "$(uname -s)" "$(uname -m)"
            exit 0
            ;;
    esac
    printf 'mise executable not found: %s\n' "$mise_bin" >&2
    exit 1
fi
work=$(mktemp -d "$install_dir/.terraform-XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
"$mise_bin" install-into terraform@latest "$work/package"
binary=$(find "$work/package" -type f -name terraform -print -quit)
[[ -n "$binary" && -x "$binary" ]] || { echo 'Missing terraform executable' >&2; exit 1; }
ln "$binary" "$install_dir/terraform"
echo "[OK] installed: $install_dir/terraform"
