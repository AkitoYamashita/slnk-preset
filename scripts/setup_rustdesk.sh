#!/usr/bin/env bash
# 個別実行: bash ./setup_rustdesk.sh
# Windows / macOS のみ対象（Linux は SKIP）。
set -euo pipefail

case "$(uname -s)" in
    Darwin)
        if [[ -d /Applications/RustDesk.app ]] || command -v rustdesk >/dev/null 2>&1; then
            echo '[SKIP] rustdesk already exists'
            exit 0
        fi
        if command -v brew >/dev/null 2>&1; then
            brew install --cask rustdesk
            echo '[OK] installed: rustdesk'
        else
            echo 'Homebrew not found. Install RustDesk from https://rustdesk.com/' >&2
            exit 1
        fi
        ;;
    Linux)
        echo '[SKIP] rustdesk is configured for Windows/macOS only'
        exit 0
        ;;
    *)
        printf '[SKIP] rustdesk is not configured for %s\n' "$(uname -s)"
        exit 0
        ;;
esac
