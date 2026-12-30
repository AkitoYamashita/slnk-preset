#!/usr/bin/env bash
# 個別実行: bash ./setup_ffmpeg.sh
set -euo pipefail

if found=$(command -v ffmpeg 2>/dev/null); then
    printf '[SKIP] ffmpeg already exists: %s\n' "$found"
    exit 0
fi

install_pkg() {
    local pkg=$1
    local prefix=()
    if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1; then
        prefix=(sudo)
    fi
    if command -v apt-get >/dev/null 2>&1; then
        "${prefix[@]}" env DEBIAN_FRONTEND=noninteractive apt-get update
        "${prefix[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$pkg"
    elif command -v dnf >/dev/null 2>&1; then
        "${prefix[@]}" dnf install -y "$pkg"
    elif command -v yum >/dev/null 2>&1; then
        "${prefix[@]}" yum install -y "$pkg"
    elif command -v apk >/dev/null 2>&1; then
        "${prefix[@]}" apk add --no-cache "$pkg"
    elif command -v pacman >/dev/null 2>&1; then
        "${prefix[@]}" pacman -Sy --noconfirm "$pkg"
    else
        printf 'No supported package manager found to install %s.\n' "$pkg" >&2
        exit 1
    fi
}

case "$(uname -s)" in
    Linux)
        install_pkg ffmpeg
        ;;
    Darwin)
        if command -v brew >/dev/null 2>&1; then
            brew install ffmpeg
        else
            echo 'Homebrew not found to install ffmpeg.' >&2
            exit 1
        fi
        ;;
    *)
        printf 'Unsupported OS: %s\n' "$(uname -s)" >&2
        exit 1
        ;;
esac
echo '[OK] installed: ffmpeg'
