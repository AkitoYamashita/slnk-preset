#!/usr/bin/env bash
# 個別実行: bash ./setup_extra.sh "$HOME/bin"
# チェックボックス形式で追加ツールを選択して導入する。
set -euo pipefail

install_dir=${1:-"$HOME/bin"}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if [[ ! -t 0 || ! -t 1 ]]; then
    echo "Interactive terminal required. Run 'slnk preset --task install:<tool>' directly." >&2
    exit 1
fi

items=(awscli gcloud docker rustdesk)
descs=(
    "AWS CLI v2"
    "Google Cloud CLI"
    "Docker / Docker Desktop"
    "RustDesk (Windows / macOS)"
)
selected=(0 0 0 0)
cursor=0
count=${#items[@]}

cleanup() {
    printf '\033[?25h'
}
trap cleanup EXIT

printf '\033[?25l'
echo 'Select extra tools to install (Up/Down: move, Space: toggle, a: all, Enter: run, q: cancel):'

render() {
    local i mark pointer
    for ((i=0; i<count; i++)); do
        if [[ ${selected[$i]} -eq 1 ]]; then mark='x'; else mark=' '; fi
        if [[ $i -eq $cursor ]]; then pointer='>'; else pointer=' '; fi
        printf '\033[2K  %s [%s] %-10s - %s\n' "$pointer" "$mark" "${items[$i]}" "${descs[$i]}"
    done
}

render

while true; do
    IFS= read -rsn1 key || break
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
    printf '\033[%dA' "$count"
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

for tool in "${chosen[@]}"; do
    printf '\n=== Installing %s ===\n' "$tool"
    case "$tool" in
        awscli|gcloud)
            bash "$script_dir/setup_${tool}.sh" "$install_dir"
            ;;
        docker|rustdesk)
            bash "$script_dir/setup_${tool}.sh"
            ;;
    esac
done
