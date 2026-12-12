#!/usr/bin/env bash
# 個別実行: bash ./setup_awscli.sh "$HOME/.local/bin"
set -euo pipefail

install_dir=${1:-"$HOME/.local/bin"}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

for candidate in "$install_dir/aws" "$(command -v aws || true)"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
        printf '[SKIP] awscli already exists: %s\n' "$candidate"
        exit 0
    fi
done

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

os_name=$(uname -s)
arch=$(uname -m)

case "$os_name/$arch" in
    Linux/x86_64|Linux/amd64)
        url='https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip'
        ;;
    Linux/aarch64|Linux/arm64)
        url='https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip'
        ;;
    Darwin/*)
        if command -v brew >/dev/null 2>&1; then
            brew install awscli
            echo '[OK] installed: awscli'
            exit 0
        else
            echo 'Homebrew not found. Install AWS CLI from https://aws.amazon.com/cli/' >&2
            exit 1
        fi
        ;;
    *)
        printf '[SKIP] awscli has no official release for %s/%s\n' "$os_name" "$arch"
        exit 0
        ;;
esac

mkdir -p -- "$install_dir"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$work/awscliv2.zip"
elif slnk_bin=$(find_slnk); then
    "$slnk_bin" download "$url" --output "$work/awscliv2.zip"
else
    echo 'curl or slnk is required to download awscli.' >&2
    exit 1
fi

if command -v unzip >/dev/null 2>&1; then
    unzip -q "$work/awscliv2.zip" -d "$work"
elif slnk_bin=$(find_slnk); then
    "$slnk_bin" extract "$work/awscliv2.zip" --dest "$work"
else
    echo 'unzip or slnk is required to extract awscliv2.zip.' >&2
    exit 1
fi

"$work/aws/install" --install-dir "$install_dir/.aws-cli" --bin-dir "$install_dir" --update
printf '[OK] installed: %s/aws\n' "$install_dir"
