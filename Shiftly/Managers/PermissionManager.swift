//
//  PermissionManager.swift
//  WindowSnap
//
//  Accessibility権限の管理
//

import Cocoa
import ApplicationServices

/// Accessibility権限の管理を担当するシングルトンクラス
class PermissionManager {
    static let shared = PermissionManager()
    
    /// 権限状態変更の通知名
    static let permissionStatusChangedNotification = Notification.Name("PermissionStatusChanged")
    
    private var timer: Timer?
    private var lastAlertTime: Date?
    
    private init() {
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    /// Accessibility権限があるかチェック
    var hasPermission: Bool {
        // まず基本的な権限チェック
        let basicCheck = AXIsProcessTrusted()
        
        if !basicCheck {
            print("🔍 基本チェック: 権限なし")
            return false
        }
        
        // 実際にウィンドウ情報を取得できるかテスト
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
            print("🔍 フロントアプリを取得できませんでした")
            return basicCheck
        }
        
        let appElement = AXUIElementCreateApplication(frontmostApp.processIdentifier)
        var value: AnyObject?
        let result = AXUIElementCopyAttributeValue(appElement, kAXFocusedWindowAttribute as CFString, &value)
        
        let hasAccess = (result == .success || result == .noValue)
        print("🔍 権限チェック結果: \(hasAccess ? "✅ 有効" : "❌ 無効") (基本:\(basicCheck), 実行:\(result.rawValue))")
        
        return hasAccess
    }
    
    /// 権限をリクエスト（システムダイアログを表示）
    func requestPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
    
    /// システム設定のアクセシビリティページを開く
    func openSystemPreferences() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
    
    /// 権限状態の監視を開始
    private func startMonitoring() {
        // 2秒ごとに権限状態をチェック
        timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            let currentStatus = self.hasPermission
            
            // 権限状態が変わったら通知
            NotificationCenter.default.post(
                name: PermissionManager.permissionStatusChangedNotification,
                object: nil,
                userInfo: ["hasPermission": currentStatus]
            )
        }
    }
    
    /// 権限状態の監視を停止
    private func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    /// 権限が無い場合にアラートを表示（頻度制限あり）
    func showPermissionAlert() {
        // 前回のアラート表示から60秒以内の場合はスキップ
        if let lastTime = lastAlertTime, Date().timeIntervalSince(lastTime) < 60 {
            print("⏭️ アラート表示をスキップ（前回から60秒以内）")
            return
        }
        
        lastAlertTime = Date()
        
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "アクセシビリティ権限が必要です"
            alert.informativeText = """
            Shiftlyがウィンドウを操作するには、アクセシビリティ権限が必要です。
            
            システム設定 > プライバシーとセキュリティ > アクセシビリティ
            
            上記の場所でShiftlyを有効にしてください。
            """
            alert.alertStyle = .warning
            alert.addButton(withTitle: "システム設定を開く")
            alert.addButton(withTitle: "キャンセル")
            
            if alert.runModal() == .alertFirstButtonReturn {
                self.openSystemPreferences()
            }
        }
    }
}
