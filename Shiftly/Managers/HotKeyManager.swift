//
//  HotKeyManager.swift
//  WindowSnap
//
//  グローバルホットキーの管理
//

import Carbon
import Cocoa

/// グローバルホットキーの管理を担当するクラス
class HotKeyManager {
    static let shared = HotKeyManager()
    
    private var hotKeyRefs: [EventHotKeyRef?] = []
    private var eventHandler: EventHandlerRef?
    private var isEnabled = true
    
    private init() {}
    
    deinit {
        unregisterAllHotKeys()
    }
    
    /// ホットキーを登録
    func registerHotKeys() {
        // 既存のホットキーを解除
        unregisterAllHotKeys()
        
        // イベントハンドラを登録
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: OSType(kEventHotKeyPressed))
        
        InstallEventHandler(GetApplicationEventTarget(), { (nextHandler, theEvent, userData) -> OSStatus in
            var hotKeyID = EventHotKeyID()
            GetEventParameter(theEvent, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &hotKeyID)
            
            // ユーザーデータからHotKeyManagerのインスタンスを取得
            let manager = Unmanaged<HotKeyManager>.fromOpaque(userData!).takeUnretainedValue()
            manager.handleHotKey(id: hotKeyID.id)
            
            return noErr
        }, 1, &eventType, Unmanaged.passUnretained(self).toOpaque(), &eventHandler)
        
        // デフォルトのホットキーを登録
        for config in HotKeyConfig.defaults {
            var hotKeyRef: EventHotKeyRef?
            var hotKeyID = EventHotKeyID(signature: OSType(0x57534E50), id: config.action.rawValue) // 'WSNP' = WindowSnap
            
            let status = RegisterEventHotKey(
                config.keyCode,
                config.modifiers,
                hotKeyID,
                GetApplicationEventTarget(),
                0,
                &hotKeyRef
            )
            
            if status == noErr {
                hotKeyRefs.append(hotKeyRef)
                print("✅ ホットキー登録: \(config.displayName) - \(config.action.displayName)")
            } else {
                print("❌ ホットキー登録失敗: \(config.action.displayName) (status: \(status))")
                hotKeyRefs.append(nil)
            }
        }
    }
    
    /// すべてのホットキーを解除
    func unregisterAllHotKeys() {
        for hotKeyRef in hotKeyRefs {
            if let ref = hotKeyRef {
                UnregisterEventHotKey(ref)
            }
        }
        hotKeyRefs.removeAll()
        
        if let handler = eventHandler {
            RemoveEventHandler(handler)
            eventHandler = nil
        }
    }
    
    /// ホットキーの有効/無効を切り替え
    func setEnabled(_ enabled: Bool) {
        isEnabled = enabled
        print(enabled ? "✅ ホットキー有効化" : "⚠️ ホットキー無効化")
    }
    
    /// ホットキーが押されたときの処理
    private func handleHotKey(id: UInt32) {
        guard isEnabled else {
            print("⚠️ ホットキーは無効です")
            return
        }
        
        guard let action = WindowAction(rawValue: id) else {
            print("❌ 不明なアクションID: \(id)")
            return
        }
        
        // ウィンドウ操作を実行
        WindowManager.shared.performAction(action)
    }
}
