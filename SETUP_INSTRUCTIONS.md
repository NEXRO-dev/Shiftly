# Shiftlyプロジェクト - ファイル追加手順

WindowSnap機能をShiftlyに統合するため、以下の手順でXcodeプロジェクトにファイルを追加してください。

## 1. Xcodeでプロジェクトを開く

```bash
cd "/Volumes/Extreme SSD/Shiftly"
open Shiftly.xcodeproj
```

## 2. プロジェクトナビゲーターでファイルを追加

### 追加するファイル

以下のファイルをXcodeプロジェクトに追加してください（ドラッグ&ドロップまたは右クリック > Add Files to "Shiftly"）：

#### Models/
- `Shiftly/Models/WindowAction.swift`
- `Shiftly/Models/HotKeyConfig.swift`

#### Managers/
- `Shiftly/Managers/PermissionManager.swift`
- `Shiftly/Managers/WindowManager.swift`
- `Shiftly/Managers/HotKeyManager.swift`

#### Controllers/
- `Shiftly/Controllers/MenuBarController.swift`

#### Views/
- `Shiftly/Views/SettingsView.swift`

#### その他
- `Shiftly/Info.plist`

### 削除するファイル
- `ContentView.swift` （既に削除済み）

## 3. Info.plistの設定

1. プロジェクト設定を開く（Shiftlyプロジェクトをクリック）
2. Targetで「Shiftly」を選択
3. 「Info」タブを開く
4. 「Custom macOS Application Target Properties」で以下を確認：
   - `LSUIElement` = `YES`
   - `NSAppleEventsUsageDescription` = "ウィンドウを整列するために他のアプリケーションを制御する必要があります。"

または、「Build Settings」で：
- `INFOPLIST_FILE` を `Shiftly/Info.plist` に設定

## 4. ビルド設定の確認

1. 「Build Settings」タブを開く
2. 「Deployment」セクションで：
   - `macOS Deployment Target` = `12.0` 以上

## 5. ビルドして実行

```bash
# コマンドラインでビルド
xcodebuild -project Shiftly.xcodeproj -scheme Shiftly -configuration Debug build

# または、Xcode で ⌘+B でビルド
```

## 6. 動作確認

1. アプリを実行（⌘+R）
2. メニューバーにアイコンが表示されることを確認
3. アクセシビリティ権限のダイアログが表示されることを確認
4. システム設定でShiftlyに権限を付与
5. ショートカットキーでウィンドウが整列することを確認

## トラブルシューティング

### ビルドエラー: "Cannot find type 'PermissionManager' in scope"
→ Xcodeプロジェクトにファイルが正しく追加されていません。上記の手順2を再確認してください。

### アプリがDockに表示される
→ Info.plistの`LSUIElement`が`YES`に設定されているか確認してください。

### ショートカットが効かない
→ アクセシビリティ権限が許可されているか確認してください。

## 次のステップ

ビルドが成功したら、WindowSnapディレクトリを削除できます：

```bash
rm -rf "/Volumes/Extreme SSD/Shiftly/WindowSnap"
```
