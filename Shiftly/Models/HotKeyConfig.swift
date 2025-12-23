//
//  HotKeyConfig.swift
//  WindowSnap
//
//  ホットキー設定の定義
//

import Carbon
import Foundation

/// ホットキーの設定
struct HotKeyConfig {
    let action: WindowAction
    let keyCode: UInt32
    let modifiers: UInt32
    
    /// デフォルトのホットキー設定
    static let defaults: [HotKeyConfig] = [
        // 左右上下半分
        HotKeyConfig(action: .snapLeft, keyCode: 123, modifiers: UInt32(cmdKey | optionKey)), // ⌥⌘←
        HotKeyConfig(action: .snapRight, keyCode: 124, modifiers: UInt32(cmdKey | optionKey)), // ⌥⌘→
        HotKeyConfig(action: .snapTop, keyCode: 126, modifiers: UInt32(cmdKey | optionKey)), // ⌥⌘↑
        HotKeyConfig(action: .snapBottom, keyCode: 125, modifiers: UInt32(cmdKey | optionKey)), // ⌥⌘↓
        
        // 1/4から1/2に拡大
        HotKeyConfig(action: .expandToHalfLeft, keyCode: 123, modifiers: UInt32(cmdKey | optionKey | shiftKey)), // ⌥⌘⇧←
        HotKeyConfig(action: .expandToHalfRight, keyCode: 124, modifiers: UInt32(cmdKey | optionKey | shiftKey)), // ⌥⌘⇧→
        
        // 最大化
        HotKeyConfig(action: .maximize, keyCode: 36, modifiers: UInt32(cmdKey | optionKey)), // ⌥⌘Enter
        
        // 次のディスプレイ
        HotKeyConfig(action: .moveToNextDisplay, keyCode: 2, modifiers: UInt32(cmdKey | optionKey)), // ⌥⌘D
    ]
    
    /// ショートカットの表示名
    var displayName: String {
        var parts: [String] = []
        
        if modifiers & UInt32(cmdKey) != 0 {
            parts.append("⌘")
        }
        if modifiers & UInt32(optionKey) != 0 {
            parts.append("⌥")
        }
        if modifiers & UInt32(controlKey) != 0 {
            parts.append("⌃")
        }
        if modifiers & UInt32(shiftKey) != 0 {
            parts.append("⇧")
        }
        
        parts.append(keyCodeToString(keyCode))
        
        return parts.joined(separator: "")
    }
    
    /// キーコードを文字列に変換
    private func keyCodeToString(_ code: UInt32) -> String {
        switch code {
        case 123: return "←"
        case 124: return "→"
        case 125: return "↓"
        case 126: return "↑"
        case 18: return "1"
        case 19: return "2"
        case 20: return "3"
        case 21: return "4"
        case 36: return "Enter"
        case 2: return "D"
        default: return "?"
        }
    }
}
