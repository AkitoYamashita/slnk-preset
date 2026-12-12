#!/usr/bin/env bash
# 個別実行: bash ./setup_gcloud.sh "$HOME/.local/bin"
set -euo pipefail

install_dir=${1:-"$HOME/.local/bin"}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

for candidate in \
    "$install_dir/gcloud" \
    "$HOME/google-cloud-sdk/bin/gcloud" \
    /opt/homebrew/share/google-cloud-sdk/bin/gcloud \
    /usr/local/share/google-cloud-sdk/bin/gcloud \
    "$(command -v gcloud || true)"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
        printf '[SKIP] gcloud already exists: %s\n' "$candidate"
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
        url='https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz'
        ;;
    Linux/aarch64|Linux/arm64)
        url='https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-arm.tar.gz'
        ;;
    Darwin/*)
        if command -v brew >/dev/null 2>&1; then
            brew install --cask gcloud-cli
            echo '[OK] installed: gcloud'
            exit 0
        else
            echo 'Homebrew not found. Install Google Cloud CLI from https://cloud.google.com/sdk/docs/install' >&2
            exit 1
        fi
        ;;
    *)
        printf '[SKIP] gcloud has no official release for %s/%s\n' "$os_name" "$arch"
        exit 0
        ;;
esac

sdk_dir="$install_dir/.google-cloud-sdk"
if [[ -e "$sdk_dir" ]]; then
    printf 'SDK directory already exists: %s\n' "$sdk_dir" >&2
    exit 1
fi

mkdir -p -- "$install_dir"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$work/gcloud.tar.gz"
elif slnk_bin=$(find_slnk); then
    "$slnk_bin" download "$url" --output "$work/gcloud.tar.gz"
else
    echo 'curl or slnk is required to download gcloud.' >&2
    exit 1
fi

tar -xzf "$work/gcloud.tar.gz" -C "$work"
mv -- "$work/google-cloud-sdk" "$sdk_dir"
"$sdk_dir/install.sh" --quiet --path-update=false --command-completion=false --usage-reporting=false

for tool in gcloud gsutil bq; do
    if [[ -x "$sdk_dir/bin/$tool" && ! -e "$install_dir/$tool" ]]; then
        ln -s ".google-cloud-sdk/bin/$tool" "$install_dir/$tool"
    fi
done
printf '[OK] installed: %s/gcloud\n' "$install_dir"
