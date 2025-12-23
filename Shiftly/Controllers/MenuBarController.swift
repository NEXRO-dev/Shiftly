//
//  MenuBarController.swift
//  WindowSnap
//
//  メニューバーUIの制御
//

import Cocoa

/// メニューバーUIを制御するクラス
class MenuBarController {
    private var statusItem: NSStatusItem?
    private var menu: NSMenu?
    private var isEnabled = true
    
    init() {
        setupMenuBar()
        setupNotifications()
        updateMenuBarIcon()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    /// メニューバーをセットアップ
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            updateButtonIcon(button)
            button.toolTip = "Shiftly"
        }
        
        menu = NSMenu()
        
        // メニュー項目を追加
        let enabledItem = NSMenuItem(
            title: "有効",
            action: #selector(toggleEnabled),
            keyEquivalent: ""
        )
        enabledItem.state = isEnabled ? .on : .off
        menu?.addItem(enabledItem)
        
        menu?.addItem(NSMenuItem.separator())
        
        // 権限状態の表示
        let permissionItem = NSMenuItem(
            title: PermissionManager.shared.hasPermission ? "✅ アクセシビリティ権限: 許可済み" : "⚠️ アクセシビリティ権限: 未許可",
            action: nil,
            keyEquivalent: ""
        )
        permissionItem.isEnabled = false
        menu?.addItem(permissionItem)
        
        if !PermissionManager.shared.hasPermission {
            let openPrefsItem = NSMenuItem(
                title: "システム設定を開く",
                action: #selector(openSystemPreferences),
                keyEquivalent: ""
            )
            menu?.addItem(openPrefsItem)
        }
        
        menu?.addItem(NSMenuItem.separator())
        
        // 設定
        menu?.addItem(NSMenuItem(
            title: "設定...",
            action: #selector(openSettings),
            keyEquivalent: ","
        ))
        
        menu?.addItem(NSMenuItem.separator())
        
        // バージョン情報
        let versionItem = NSMenuItem(
            title: "Shiftly v1.0.0",
            action: nil,
            keyEquivalent: ""
        )
        versionItem.isEnabled = false
        menu?.addItem(versionItem)
        
        menu?.addItem(NSMenuItem.separator())
        
        // 終了
        menu?.addItem(NSMenuItem(
            title: "終了",
            action: #selector(quit),
            keyEquivalent: "q"
        ))
        
        statusItem?.menu = menu
    }
    
    /// 通知のセットアップ
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(permissionStatusChanged),
            name: PermissionManager.permissionStatusChangedNotification,
            object: nil
        )
    }
    
    /// メニューバーアイコンを更新
    private func updateMenuBarIcon() {
        guard let button = statusItem?.button else { return }
        updateButtonIcon(button)
    }
    
    /// ボタンアイコンを更新
    private func updateButtonIcon(_ button: NSStatusBarButton) {
        // 画像をクリア
        button.image = nil
        
        if !PermissionManager.shared.hasPermission {
            // 権限が無い場合は警告絵文字
            button.title = "⚠️"
        } else if !isEnabled {
            // 無効時はグレー絵文字
            button.title = "⏸️"
        } else {
            // 通常時はロケット絵文字
            button.title = "🚀"
        }
    }
    
    /// 有効/無効を切り替え
    @objc private func toggleEnabled() {
        isEnabled.toggle()
        HotKeyManager.shared.setEnabled(isEnabled)
        
        // メニュー項目を更新
        if let enabledItem = menu?.item(withTitle: "有効") {
            enabledItem.state = isEnabled ? .on : .off
        }
        
        updateMenuBarIcon()
    }
    
    /// システム設定を開く
    @objc private func openSystemPreferences() {
        PermissionManager.shared.openSystemPreferences()
    }
    
    /// 設定画面を開く
    @objc private func openSettings() {
        // SwiftUIの設定画面を開く
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    /// アプリを終了
    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
    
    /// 権限状態が変更されたときの処理
    @objc private func permissionStatusChanged(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            self?.setupMenuBar()
            self?.updateMenuBarIcon()
        }
    }
}
