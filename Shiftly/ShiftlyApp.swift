//
//  ShiftlyApp.swift
//  Shiftly
//
//  Created by 大石　凌央 on 2025/12/22.
//

import SwiftUI

@main
struct ShiftlyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            SettingsView()
        }
    }
}

// MARK: - AppDelegate

class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        print("🚀 Shiftly 起動")
        print("📦 Bundle ID: \(Bundle.main.bundleIdentifier ?? "不明")")
        
        // 権限状態を確認
        let hasPermission = PermissionManager.shared.hasPermission
        
        if hasPermission {
            print("✅ アクセシビリティ権限: 有効")
        } else {
            print("⚠️ アクセシビリティ権限: 無効")
            // 初回のみシステムプロンプトを表示
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                PermissionManager.shared.requestPermission()
            }
        }
        
        // ホットキーを登録
        HotKeyManager.shared.registerHotKeys()
        
        // メニューバーUIをセットアップ
        menuBarController = MenuBarController()
        
        print("✅ Shiftly 準備完了")
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        print("👋 Shiftly 終了")
        HotKeyManager.shared.unregisterAllHotKeys()
    }
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
}
