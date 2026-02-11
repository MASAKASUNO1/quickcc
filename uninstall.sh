#!/bin/bash
# QuickCC アンインストーラー
set -euo pipefail

CONFIG_DIR="$HOME/.config/quickcc"
SERVICES_DIR="$HOME/Library/Services"
WORKFLOW_NAME="QuickCC.workflow"

echo "QuickCC アンインストーラー"
echo "=========================="

# 1. Quick Actionを削除
if [[ -d "$SERVICES_DIR/$WORKFLOW_NAME" ]]; then
    echo "Quick Actionを削除中..."
    rm -rf "$SERVICES_DIR/$WORKFLOW_NAME"
    echo "  削除: $SERVICES_DIR/$WORKFLOW_NAME"
else
    echo "Quick Actionは見つかりませんでした（スキップ）"
fi

# 2. 設定ファイルの削除（確認付き）
if [[ -d "$CONFIG_DIR" ]]; then
    echo ""
    read -p "設定ファイルも削除しますか？ ($CONFIG_DIR) [y/N]: " confirm
    if [[ "$confirm" =~ ^[yY]$ ]]; then
        rm -rf "$CONFIG_DIR"
        echo "  削除: $CONFIG_DIR"
    else
        echo "  設定ファイルは保持しました"
    fi
else
    echo "設定ディレクトリは見つかりませんでした（スキップ）"
fi

echo ""
echo "アンインストール完了!"
