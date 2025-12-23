//
//  WindowAction.swift
//  WindowSnap
//
//  ウィンドウアクションの定義
//

import Foundation

/// ウィンドウに対して実行可能なアクション
enum WindowAction: UInt32 {
    case snapLeft = 1
    case snapRight = 2
    case snapTop = 3
    case snapBottom = 4
    case snapTopLeft = 5
    case snapTopRight = 6
    case snapBottomLeft = 7
    case snapBottomRight = 8
    case maximize = 9
    case moveToNextDisplay = 10
    case expandToHalfLeft = 11   // 1/4から左1/2に拡大
    case expandToHalfRight = 12  // 1/4から右1/2に拡大
    
    /// アクションの表示名
    var displayName: String {
        switch self {
        case .snapLeft: return "左半分"
        case .snapRight: return "右半分"
        case .snapTop: return "上半分"
        case .snapBottom: return "下半分"
        case .snapTopLeft: return "左上"
        case .snapTopRight: return "右上"
        case .snapBottomLeft: return "左下"
        case .snapBottomRight: return "右下"
        case .maximize: return "最大化"
        case .moveToNextDisplay: return "次のディスプレイへ移動"
        case .expandToHalfLeft: return "左半分に拡大"
        case .expandToHalfRight: return "右半分に拡大"
        }
    }
}
