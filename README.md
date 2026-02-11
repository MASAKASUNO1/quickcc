# QuickCC

Finderの右クリックメニュー（クイックアクション）から、ファイルの拡張子に応じたコマンドを実行するmacOSツール。

Xcodeは不要。Automator Quick Actionをプログラム的に生成し、設定ファイルで柔軟にカスタマイズできる。

## インストール

```bash
git clone https://github.com/MASAKASUNO1/quickcc.git
cd quickcc
./install.sh
```

`install.sh` は以下を行う:

- `~/.config/quickcc/` にスクリプトと設定ファイルを配置
- `~/Library/Services/QuickCC.workflow` にQuick Actionを生成

## 使い方

### Finderから

1. Finderでファイルを右クリック
2. 「クイックアクション」→「QuickCC」を選択
3. 拡張子に応じたコマンドが実行される

### CLIから

```bash
# マッピング一覧
~/.config/quickcc/quickcc.sh list

# マッピング追加
~/.config/quickcc/quickcc.sh add json 'code "{file}"' "VSCodeで開く"

# マッピング削除
~/.config/quickcc/quickcc.sh remove json

# 設定ファイルをエディタで開く
~/.config/quickcc/quickcc.sh edit
```

## 設定

設定ファイル: `~/.config/quickcc/config.json`

```json
{
  "mappings": [
    {
      "extension": "csv",
      "label": "Numbersで開く",
      "command": "open -a 'Numbers' \"{file}\""
    },
    {
      "extension": "txt",
      "label": "VSCodeで開く",
      "command": "code \"{file}\""
    }
  ],
  "default_action": "open \"{file}\"",
  "show_notification": true
}
```

| キー | 説明 |
|---|---|
| `mappings[].extension` | 対象の拡張子 |
| `mappings[].label` | 表示用ラベル |
| `mappings[].command` | 実行するコマンド。`{file}` がファイルの絶対パスに置換される |
| `default_action` | マッチしない拡張子のフォールバック。`null` で無視 |
| `show_notification` | 実行時にmacOS通知を表示するか |

## アンインストール

```bash
./uninstall.sh
```

Quick Actionを削除し、設定ファイルの削除は確認を求める。

## 要件

- macOS
- Python 3（macOS標準搭載）

## ライセンス

MIT
