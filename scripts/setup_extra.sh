#!/usr/bin/env bash
# 個別実行: bash ./setup_extra.sh "$HOME/.local/bin"
# チェックボックス形式で追加ツールを選択して導入する。
set -euo pipefail

install_dir=${1:-}
mode=${2:-extra}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if [[ ! -t 0 || ! -t 1 ]]; then
    echo "Interactive terminal required. Run 'slnk preset --task install:<tool>' directly." >&2
    exit 1
fi

items=(awscli gcloud terraform docker rustdesk)
descs=(
    "AWS CLI v2"
    "Google Cloud CLI"
    "Terraform (IaC)"
    "Docker / Docker Desktop"
    "RustDesk (Windows / macOS)"
)
selected=(0 0 0 0 0)
case "$mode" in
    default)
        items=(curl wget git vim tmux htop rsync tree make rustup cargo-make makers dasel micro herdr herdr-core python rclone tailscale "${items[@]}")
        descs=("HTTP client" "Downloader" "Version control" "Editor" "Terminal multiplexer" "Process viewer" "File synchronization" "Directory tree" "Makefile runner" "Rust toolchain" "cargo make + makers" "Standalone makers" "Data converter" "Editor" "herdr" "herdr-core" "Python / python3" "Remote file sync" "Tailscale" "${descs[@]}")
        selected=(1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 0 0 0 1 0)
        ;;
    extra) ;;
    *) echo "Unknown menu mode: $mode" >&2; exit 2 ;;
esac
cursor=0
count=${#items[@]}
# Read the terminal size when opening the menu; reserve space for the header,
# footer and cursor. Fall back to LINES, then a conventional 24-line terminal.
terminal_height=${LINES:-24}
terminal_size=$(stty size 2>/dev/null || true)
if [[ "$terminal_size" =~ ^([0-9]+)[[:space:]]+[0-9]+$ ]] && (( BASH_REMATCH[1] > 0 )); then
    terminal_height=${BASH_REMATCH[1]}
fi
if [[ ! "$terminal_height" =~ ^[1-9][0-9]*$ ]]; then terminal_height=24; fi
page_size=$((terminal_height - 4))
if ((page_size < 1)); then page_size=1; fi
rows=$(( count < page_size ? count : page_size ))

cleanup() {
    printf '\033[?25h'
}
trap cleanup EXIT

printf '\033[?25l'
echo 'Select tools: Up/Down or j/k: move; Space: toggle; a: all; Enter: run; q: cancel'

render() {
    local i mark pointer row start=$(( cursor / page_size * page_size ))
    for ((row=0; row<rows; row++)); do
        i=$((start + row))
        if ((i >= count)); then printf '\033[2K\n'; continue; fi
        if [[ ${selected[$i]} -eq 1 ]]; then mark='x'; else mark=' '; fi
        if [[ $i -eq $cursor ]]; then pointer='>'; else pointer=' '; fi
        printf '\033[2K  %s [%s] %-10s - %s\n' "$pointer" "$mark" "${items[$i]}" "${descs[$i]}"
    done
    if ((count > page_size)); then
        printf '\033[2K  Page %d/%d\n' "$((cursor / page_size + 1))" "$(((count + page_size - 1) / page_size))"
    else
        printf '\033[2K  %d tools\n' "$count"
    fi
}

render

while true; do
    if ! IFS= read -rsn1 key; then echo 'Cancelled (input closed).'; exit 0; fi
    if [[ "$key" == $'\x1b' ]]; then
        IFS= read -rsn1 -t 0.05 k1 || k1=''
        if [[ "$k1" == '[' ]]; then
            IFS= read -rsn1 -t 0.05 k2 || k2=''
            case "$k2" in
                A) cursor=$(( (cursor - 1 + count) % count )) ;;
                B) cursor=$(( (cursor + 1) % count )) ;;
            esac
        else
            echo 'Cancelled.'
            exit 0
        fi
    elif [[ "$key" == '' ]]; then
        break
    elif [[ "$key" == ' ' ]]; then
        selected[$cursor]=$(( 1 - selected[$cursor] ))
    elif [[ "$key" == 'k' ]]; then
        cursor=$(( (cursor - 1 + count) % count ))
    elif [[ "$key" == 'j' ]]; then
        cursor=$(( (cursor + 1) % count ))
    elif [[ "$key" == 'a' || "$key" == 'A' ]]; then
        all_on=1
        for ((i=0; i<count; i++)); do
            if [[ ${selected[$i]} -eq 0 ]]; then all_on=0; break; fi
        done
        new_val=$(( 1 - all_on ))
        for ((i=0; i<count; i++)); do selected[$i]=$new_val; done
    elif [[ "$key" == 'q' || "$key" == 'Q' ]]; then
        echo 'Cancelled.'
        exit 0
    fi
    printf '\033[%dA' "$((rows + 1))"
    render
done

printf '\033[?25h'

chosen=()
for ((i=0; i<count; i++)); do
    if [[ ${selected[$i]} -eq 1 ]]; then
        chosen+=("${items[$i]}")
    fi
done

if [[ ${#chosen[@]} -eq 0 ]]; then
    echo 'No tools selected.'
    exit 0
fi

# Make a freshly installed Rust toolchain visible to later installers.
export PATH="${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
for tool in "${chosen[@]}"; do
    printf '\n=== Installing %s ===\n' "$tool"
    case "$tool" in
        makers|dasel|micro|herdr|herdr-core|python|rclone|awscli|gcloud|terraform)
            args=()
            if [[ -n "$install_dir" ]]; then args+=("$install_dir"); fi
            bash "$script_dir/setup_${tool//-/_}.sh" "${args[@]}"
            ;;
        *)
            bash "$script_dir/setup_${tool//-/_}.sh"
            ;;
    esac
done
