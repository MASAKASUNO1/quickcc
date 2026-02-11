#!/bin/bash
# QuickCC - Finder右クリックからコマンド実行するディスパッチャー
set -euo pipefail

CONFIG_DIR="$HOME/.config/quickcc"
CONFIG_FILE="$CONFIG_DIR/config.json"

# macOS通知を表示
notify() {
    local title="$1"
    local message="$2"
    osascript -e "display notification \"$message\" with title \"$title\"" 2>/dev/null || true
}

# 設定ファイルの存在チェック
check_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        notify "QuickCC エラー" "設定ファイルが見つかりません: $CONFIG_FILE"
        echo "エラー: 設定ファイルが見つかりません: $CONFIG_FILE" >&2
        echo "install.sh を実行してください。" >&2
        exit 1
    fi
}

# Python3でJSONを解析してコマンドを取得
get_command_for_ext() {
    local ext="$1"
    python3 -c "
import json, sys
with open('$CONFIG_FILE') as f:
    config = json.load(f)
for m in config.get('mappings', []):
    if m.get('extension', '').lower() == sys.argv[1].lower():
        print(m['command'])
        sys.exit(0)
da = config.get('default_action')
if da:
    print(da)
    sys.exit(0)
sys.exit(1)
" "$ext"
}

# 通知設定を取得
should_notify() {
    python3 -c "
import json
with open('$CONFIG_FILE') as f:
    config = json.load(f)
print('true' if config.get('show_notification', True) else 'false')
"
}

# ファイルに対してコマンドを実行
dispatch_file() {
    local filepath="$1"
    local filename
    filename="$(basename "$filepath")"
    local ext="${filename##*.}"

    # 拡張子がない場合
    if [[ "$ext" == "$filename" ]]; then
        ext=""
    fi

    local cmd
    if cmd=$(get_command_for_ext "$ext"); then
        # {file} をファイルパスに置換して実行
        local resolved_cmd="${cmd//\{file\}/$filepath}"
        if [[ "$(should_notify)" == "true" ]]; then
            notify "QuickCC" "実行中: $filename"
        fi
        eval "$resolved_cmd"
    else
        if [[ "$(should_notify)" == "true" ]]; then
            notify "QuickCC" "対応するコマンドがありません: .$ext"
        fi
    fi
}

# --- CLI サブコマンド ---

cmd_list() {
    check_config
    echo "QuickCC マッピング一覧:"
    echo "========================"
    python3 -c "
import json
with open('$CONFIG_FILE') as f:
    config = json.load(f)
for m in config.get('mappings', []):
    ext = m.get('extension', '')
    label = m.get('label', '')
    cmd = m.get('command', '')
    print(f'  .{ext:8s} {label:20s} → {cmd}')
da = config.get('default_action')
if da:
    print(f'  (default) {\"\":20s} → {da}')
print()
print(f'通知: {\"ON\" if config.get(\"show_notification\", True) else \"OFF\"}')
"
}

cmd_add() {
    local ext="$1"
    local command="$2"
    local label="${3:-$ext を開く}"
    check_config
    python3 -c "
import json, sys
ext = sys.argv[1]
command = sys.argv[2]
label = sys.argv[3]
with open('$CONFIG_FILE') as f:
    config = json.load(f)
# 既存のマッピングを更新、なければ追加
mappings = config.get('mappings', [])
found = False
for m in mappings:
    if m.get('extension', '').lower() == ext.lower():
        m['command'] = command
        m['label'] = label
        found = True
        break
if not found:
    mappings.append({'extension': ext, 'label': label, 'command': command})
config['mappings'] = mappings
with open('$CONFIG_FILE', 'w') as f:
    json.dump(config, f, indent=2, ensure_ascii=False)
    f.write('\n')
action = '更新' if found else '追加'
print(f'.{ext} のマッピングを{action}しました: {command}')
" "$ext" "$command" "$label"
}

cmd_remove() {
    local ext="$1"
    check_config
    python3 -c "
import json, sys
ext = sys.argv[1]
with open('$CONFIG_FILE') as f:
    config = json.load(f)
mappings = config.get('mappings', [])
new_mappings = [m for m in mappings if m.get('extension', '').lower() != ext.lower()]
if len(new_mappings) == len(mappings):
    print(f'.{ext} のマッピングは存在しません。')
    sys.exit(1)
config['mappings'] = new_mappings
with open('$CONFIG_FILE', 'w') as f:
    json.dump(config, f, indent=2, ensure_ascii=False)
    f.write('\n')
print(f'.{ext} のマッピングを削除しました。')
" "$ext"
}

cmd_edit() {
    check_config
    local editor="${EDITOR:-open -t}"
    $editor "$CONFIG_FILE"
}

cmd_help() {
    cat <<'USAGE'
QuickCC - Finder右クリックからコマンド実行

使い方:
  quickcc.sh <file> [file...]    ファイルに対してコマンドを実行
  quickcc.sh list                マッピング一覧を表示
  quickcc.sh add <ext> <command> [label]
                                 マッピングを追加/更新
  quickcc.sh remove <ext>        マッピングを削除
  quickcc.sh edit                設定ファイルをエディタで開く
  quickcc.sh help                このヘルプを表示

設定ファイル: ~/.config/quickcc/config.json
USAGE
}

# --- メイン ---

main() {
    if [[ $# -eq 0 ]]; then
        cmd_help
        exit 0
    fi

    case "$1" in
        list)
            cmd_list
            ;;
        add)
            if [[ $# -lt 3 ]]; then
                echo "使い方: quickcc.sh add <拡張子> <コマンド> [ラベル]" >&2
                exit 1
            fi
            cmd_add "$2" "$3" "${4:-$2 を開く}"
            ;;
        remove)
            if [[ $# -lt 2 ]]; then
                echo "使い方: quickcc.sh remove <拡張子>" >&2
                exit 1
            fi
            cmd_remove "$2"
            ;;
        edit)
            cmd_edit
            ;;
        help|--help|-h)
            cmd_help
            ;;
        *)
            # ファイルパスとして処理（Quick Actionからの呼び出し）
            check_config
            for filepath in "$@"; do
                dispatch_file "$filepath"
            done
            ;;
    esac
}

main "$@"
