#!/bin/bash
# QuickCC インストーラー
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$HOME/.config/quickcc"
SERVICES_DIR="$HOME/Library/Services"
WORKFLOW_NAME="QuickCC.workflow"

echo "QuickCC インストーラー"
echo "======================"

# 1. 設定ディレクトリを作成
echo "設定ディレクトリを作成中..."
mkdir -p "$CONFIG_DIR"

# 2. ディスパッチャースクリプトを配置
echo "ディスパッチャースクリプトを配置中..."
cp "$SCRIPT_DIR/quickcc.sh" "$CONFIG_DIR/quickcc.sh"
chmod +x "$CONFIG_DIR/quickcc.sh"

# 3. 設定ファイルを配置（既存の場合はスキップ）
if [[ ! -f "$CONFIG_DIR/config.json" ]]; then
    echo "設定ファイルのテンプレートを配置中..."
    cp "$SCRIPT_DIR/config.example.json" "$CONFIG_DIR/config.json"
else
    echo "設定ファイルは既に存在します（スキップ）"
fi

# 4. Quick Action (.workflow) を生成
echo "Quick Actionを生成中..."

WORKFLOW_DIR="$SERVICES_DIR/$WORKFLOW_NAME/Contents"
mkdir -p "$WORKFLOW_DIR"

DISPATCHER_PATH="$CONFIG_DIR/quickcc.sh"

cat > "$WORKFLOW_DIR/document.wflow" << 'WFLOW_HEADER'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>AMApplicationBuild</key>
	<string>523</string>
	<key>AMApplicationVersion</key>
	<string>2.10</string>
	<key>AMDocumentVersion</key>
	<string>2</string>
	<key>actions</key>
	<array>
		<dict>
			<key>action</key>
			<dict>
				<key>AMAccepts</key>
				<dict>
					<key>Container</key>
					<string>List</string>
					<key>Optional</key>
					<true/>
					<key>Types</key>
					<array>
						<string>com.apple.cocoa.string</string>
					</array>
				</dict>
				<key>AMActionVersion</key>
				<string>2.0.3</string>
				<key>AMApplication</key>
				<array>
					<string>Automator</string>
				</array>
				<key>AMCategory</key>
				<string>AMCategoryUtilities</string>
				<key>AMIconName</key>
				<string>Automator</string>
				<key>AMKeywords</key>
				<array>
					<string>Shell</string>
					<string>Script</string>
				</array>
				<key>AMProvides</key>
				<dict>
					<key>Container</key>
					<string>List</string>
					<key>Types</key>
					<array>
						<string>com.apple.cocoa.string</string>
					</array>
				</dict>
				<key>ActionBundlePath</key>
				<string>/System/Library/Automator/Run Shell Script.action</string>
				<key>ActionName</key>
				<string>シェルスクリプトを実行</string>
				<key>ActionParameters</key>
				<dict>
					<key>COMMAND_STRING</key>
WFLOW_HEADER

# ディスパッチャーパスを埋め込む
cat >> "$WORKFLOW_DIR/document.wflow" << WFLOW_CMD
					<string>for f in "\$@"; do
    "$DISPATCHER_PATH" "\$f"
done</string>
WFLOW_CMD

cat >> "$WORKFLOW_DIR/document.wflow" << 'WFLOW_FOOTER'
					<key>CheckedForUserDefaultShell</key>
					<true/>
					<key>inputMethod</key>
					<integer>1</integer>
					<key>shell</key>
					<string>/bin/bash</string>
					<key>source</key>
					<string></string>
				</dict>
				<key>BundleIdentifier</key>
				<string>com.apple.RunShellScript</string>
				<key>CFBundleVersion</key>
				<string>2.0.3</string>
				<key>CanShowSelectedItemsWhenRun</key>
				<false/>
				<key>CanShowWhenRun</key>
				<true/>
				<key>Category</key>
				<array>
					<string>AMCategoryUtilities</string>
				</array>
				<key>Class Name</key>
				<string>RunShellScriptAction</string>
				<key>InputUUID</key>
				<string>A1B2C3D4-E5F6-7890-ABCD-EF1234567890</string>
				<key>Keywords</key>
				<array>
					<string>Shell</string>
					<string>Script</string>
				</array>
				<key>OutputUUID</key>
				<string>B2C3D4E5-F6A7-8901-BCDE-F12345678901</string>
				<key>UUID</key>
				<string>C3D4E5F6-A7B8-9012-CDEF-123456789012</string>
				<key>UnlocalizedApplications</key>
				<array>
					<string>Automator</string>
				</array>
			</dict>
			<key>isViewVisible</key>
			<integer>1</integer>
		</dict>
	</array>
	<key>connectors</key>
	<dict/>
	<key>workflowMetaData</key>
	<dict>
		<key>workflowTypeIdentifier</key>
		<string>com.apple.Automator.servicesMenu</string>
	</dict>
</dict>
</plist>
WFLOW_FOOTER

# plistのバリデーション
if plutil -lint "$WORKFLOW_DIR/document.wflow" > /dev/null 2>&1; then
    echo "Quick Actionのバリデーション: OK"
else
    echo "警告: Quick Actionのバリデーションに失敗しました" >&2
fi

echo ""
echo "インストール完了!"
echo ""
echo "設定ファイル: $CONFIG_DIR/config.json"
echo "Quick Action:  $SERVICES_DIR/$WORKFLOW_NAME"
echo ""
echo "使い方:"
echo "  1. $CONFIG_DIR/config.json を編集してマッピングを設定"
echo "  2. Finderでファイルを右クリック →「クイックアクション」→「QuickCC」"
echo ""
echo "CLIコマンド:"
echo "  $CONFIG_DIR/quickcc.sh list          マッピング一覧"
echo "  $CONFIG_DIR/quickcc.sh add ext cmd   マッピング追加"
echo "  $CONFIG_DIR/quickcc.sh remove ext    マッピング削除"
echo "  $CONFIG_DIR/quickcc.sh edit          設定を編集"
