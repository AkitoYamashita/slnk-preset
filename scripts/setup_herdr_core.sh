#!/usr/bin/env bash
# 個別実行: bash ./setup_herdr_core.sh
# 配置先（既定 ~/.local/bin）・PATHに既存の herdr-core があればSKIP。
set -euo pipefail

install_dir=${1:-"$HOME/.local/bin"}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

for candidate in \
    "$install_dir/herdr-core" \
    "$HOME/.local/bin/herdr-core" \
    "$(command -v herdr-core || true)"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
        printf '[SKIP] herdr-core already exists: %s\n' "$candidate"
        exit 0
    fi
done

case "$(uname -s)/$(uname -m)" in
    Linux/x86_64|Linux/amd64|Linux/aarch64|Linux/arm64|Darwin/x86_64|Darwin/amd64|Darwin/arm64|Darwin/aarch64) ;;
    *)
        printf '[SKIP] herdr-core has no official release for %s/%s\n' "$(uname -s)" "$(uname -m)"
        exit 0
        ;;
esac

find_slnk() {
    local candidate
    for candidate in "$script_dir/../../slnk" "$script_dir/../slnk" "$(command -v slnk || true)"; do
        if [[ -n "$candidate" && -x "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

mkdir -p -- "$install_dir"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

if command -v curl >/dev/null 2>&1; then
    curl -fsSL https://releases.herdr.dev/core/install.sh -o "$work/install.sh"
elif slnk_bin=$(find_slnk); then
    "$slnk_bin" download https://releases.herdr.dev/core/install.sh --output "$work/install.sh"
else
    echo 'curl or slnk is required to download the herdr-core installer.' >&2
    exit 1
fi

HC_INSTALL_DIR="$install_dir" sh "$work/install.sh"
printf '[OK] installed: %s/herdr-core\n' "$install_dir"
