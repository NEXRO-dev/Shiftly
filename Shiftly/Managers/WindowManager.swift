//
//  WindowManager.swift
//  WindowSnap
//
//  ウィンドウ操作の管理
//

import Cocoa
import ApplicationServices

/// 最後にスナップした状態
enum SnapState: Equatable {
    case none
    case halfLeft       // 左1/2
    case halfRight      // 右1/2
    case quarterTopLeft     // 左上1/4
    case quarterTopRight    // 右上1/4
    case quarterBottomLeft  // 左下1/4
    case quarterBottomRight // 右下1/4
}

/// ウィンドウ操作を担当するクラス
class WindowManager {
    static let shared = WindowManager()
    
    /// 最後にスナップした状態を記録
    private var lastSnapState: SnapState = .none
    
    private init() {}
    
    /// アクティブなウィンドウを取得
    private func getActiveWindow() -> AXUIElement? {
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
            print("❌ フロントアプリを取得できませんでした")
            return nil
        }
        
        let appElement = AXUIElementCreateApplication(frontmostApp.processIdentifier)
        
        var value: AnyObject?
        let result = AXUIElementCopyAttributeValue(appElement, kAXFocusedWindowAttribute as CFString, &value)
        
        if result == .success, let window = value as! AXUIElement? {
            return window
        }
        
        // フォーカスウィンドウが取得できない場合はメインウィンドウを試す
        let mainResult = AXUIElementCopyAttributeValue(appElement, kAXMainWindowAttribute as CFString, &value)
        
        if mainResult == .success, let window = value as! AXUIElement? {
            return window
        }
        
        print("❌ アクティブウィンドウを取得できませんでした")
        return nil
    }
    
    /// ウィンドウの位置とサイズを設定
    private func setWindowFrame(_ window: AXUIElement, frame: CGRect) {
        // macOSのウィンドウ位置調整（メニューバーとの整合性のため20ピクセル上に移動）
        let titleBarHeight: CGFloat = 20
        
        var position = CGPoint(x: frame.origin.x, y: frame.origin.y - titleBarHeight)
        var size = CGSize(width: frame.size.width, height: frame.size.height)
        
        let positionValue = AXValueCreate(.cgPoint, &position)!
        let sizeValue = AXValueCreate(.cgSize, &size)!
        
        AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
        AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
    }
    
    /// 現在のスクリーンを取得
    private func getCurrentScreen() -> NSScreen? {
        guard let window = getActiveWindow() else { return NSScreen.main }
        
        var value: AnyObject?
        let result = AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value)
        
        if result == .success, let positionValue = value as! AXValue? {
            var position = CGPoint.zero
            AXValueGetValue(positionValue, .cgPoint, &position)
            
            // ウィンドウの位置を含むスクリーンを探す
            for screen in NSScreen.screens {
                if screen.frame.contains(position) {
                    return screen
                }
            }
        }
        
        return NSScreen.main
    }
    
    /// 指定されたアクションを実行
    func performAction(_ action: WindowAction) {
        guard PermissionManager.shared.hasPermission else {
            print("❌ アクセシビリティ権限がありません - アクション: \(action.displayName)")
            // showPermissionAlertは60秒に1回の頻度制限があります
            PermissionManager.shared.showPermissionAlert()
            return
        }
        
        guard let window = getActiveWindow() else {
            print("❌ ウィンドウを取得できませんでした")
            return
        }
        
        guard let screen = getCurrentScreen() else {
            print("❌ スクリーンを取得できませんでした")
            return
        }
        
        let visibleFrame = screen.visibleFrame
        
        switch action {
        case .snapLeft:
            snapLeft(window: window, screen: visibleFrame)
        case .snapRight:
            snapRight(window: window, screen: visibleFrame)
        case .snapTop:
            snapTop(window: window, screen: visibleFrame)
        case .snapBottom:
            snapBottom(window: window, screen: visibleFrame)
        case .snapTopLeft:
            snapTopLeft(window: window, screen: visibleFrame)
        case .snapTopRight:
            snapTopRight(window: window, screen: visibleFrame)
        case .snapBottomLeft:
            snapBottomLeft(window: window, screen: visibleFrame)
        case .snapBottomRight:
            snapBottomRight(window: window, screen: visibleFrame)
        case .maximize:
            maximize(window: window, screen: visibleFrame)
        case .moveToNextDisplay:
            moveToNextDisplay(window: window)
        case .expandToHalfLeft:
            expandToHalfLeft(window: window, screen: visibleFrame)
        case .expandToHalfRight:
            expandToHalfRight(window: window, screen: visibleFrame)
        }
        
        print("✅ アクション実行: \(action.displayName)")
    }
    
    // MARK: - スナップ機能
    
    /// 1/4サイズかどうかを判定
    private var isQuarterSize: Bool {
        switch lastSnapState {
        case .quarterTopLeft, .quarterTopRight, .quarterBottomLeft, .quarterBottomRight:
            return true
        default:
            return false
        }
    }
    
    /// 上側の1/4かどうかを判定
    private var isTopQuarter: Bool {
        return lastSnapState == .quarterTopLeft || lastSnapState == .quarterTopRight
    }
    
    /// 下側の1/4かどうかを判定
    private var isBottomQuarter: Bool {
        return lastSnapState == .quarterBottomLeft || lastSnapState == .quarterBottomRight
    }
    
    /// 左側かどうかを判定
    private var isLeftSide: Bool {
        switch lastSnapState {
        case .halfLeft, .quarterTopLeft, .quarterBottomLeft:
            return true
        default:
            return false
        }
    }
    
    private func snapLeft(window: AXUIElement, screen: CGRect) {
        // 現在のウィンドウの位置を取得
        var value: AnyObject?
        var currentPosition = CGPoint.zero
        
        let posResult = AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value)
        if posResult == .success, let posValue = value as! AXValue? {
            AXValueGetValue(posValue, .cgPoint, &currentPosition)
        }
        
        print("🔍 snapLeft - lastSnapState: \(lastSnapState)")
        
        if isQuarterSize {
            // 1/4サイズの場合、現在のY位置を維持したまま左に移動
            print("📍 1/4サイズを維持して左に移動")
            let frame = CGRect(
                x: screen.origin.x,
                y: currentPosition.y,
                width: screen.width / 2,
                height: screen.height / 2
            )
            setWindowFrame(window, frame: frame)
            // 位置を更新（上にいたか下にいたかを維持）
            lastSnapState = isTopQuarter ? .quarterTopLeft : .quarterBottomLeft
        } else {
            // 通常の左半分配置
            print("📍 左半分に配置")
            let frame = CGRect(
                x: screen.origin.x,
                y: screen.origin.y,
                width: screen.width / 2,
                height: screen.height
            )
            setWindowFrame(window, frame: frame)
            lastSnapState = .halfLeft
        }
    }
    
    private func snapRight(window: AXUIElement, screen: CGRect) {
        // 現在のウィンドウの位置を取得
        var value: AnyObject?
        var currentPosition = CGPoint.zero
        
        let posResult = AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value)
        if posResult == .success, let posValue = value as! AXValue? {
            AXValueGetValue(posValue, .cgPoint, &currentPosition)
        }
        
        print("🔍 snapRight - lastSnapState: \(lastSnapState)")
        
        if isQuarterSize {
            // 1/4サイズの場合、現在のY位置を維持したまま右に移動
            print("📍 1/4サイズを維持して右に移動")
            let frame = CGRect(
                x: screen.origin.x + screen.width / 2,
                y: currentPosition.y,
                width: screen.width / 2,
                height: screen.height / 2
            )
            setWindowFrame(window, frame: frame)
            // 位置を更新（上にいたか下にいたかを維持）
            lastSnapState = isTopQuarter ? .quarterTopRight : .quarterBottomRight
        } else {
            // 通常の右半分配置
            print("📍 右半分に配置")
            let frame = CGRect(
                x: screen.origin.x + screen.width / 2,
                y: screen.origin.y,
                width: screen.width / 2,
                height: screen.height
            )
            setWindowFrame(window, frame: frame)
            lastSnapState = .halfRight
        }
    }
    
    private func snapTop(window: AXUIElement, screen: CGRect) {
        // 現在のウィンドウ位置を取得して、左右どちらにあるか判定
        var value: AnyObject?
        var position = CGPoint.zero
        var size = CGSize.zero
        
        let posResult = AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value)
        if posResult == .success, let posValue = value as! AXValue? {
            AXValueGetValue(posValue, .cgPoint, &position)
        }
        
        let sizeResult = AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &value)
        if sizeResult == .success, let sizeValue = value as! AXValue? {
            AXValueGetValue(sizeValue, .cgSize, &size)
        }
        
        // ウィンドウの中心X座標を計算
        let windowCenterX = position.x + size.width / 2
        let screenCenterX = screen.origin.x + screen.width / 2
        
        // 左側にある場合は左上1/4、右側にある場合は右上1/4に配置
        let isOnLeftSide = windowCenterX < screenCenterX
        
        if isOnLeftSide {
            // 左上1/4
            snapTopLeft(window: window, screen: screen)
        } else {
            // 右上1/4
            snapTopRight(window: window, screen: screen)
        }
    }
    
    private func snapBottom(window: AXUIElement, screen: CGRect) {
        // 現在のウィンドウ位置を取得して、左右どちらにあるか判定
        var value: AnyObject?
        var position = CGPoint.zero
        var size = CGSize.zero
        
        let posResult = AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value)
        if posResult == .success, let posValue = value as! AXValue? {
            AXValueGetValue(posValue, .cgPoint, &position)
        }
        
        let sizeResult = AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &value)
        if sizeResult == .success, let sizeValue = value as! AXValue? {
            AXValueGetValue(sizeValue, .cgSize, &size)
        }
        
        // ウィンドウの中心X座標を計算
        let windowCenterX = position.x + size.width / 2
        let screenCenterX = screen.origin.x + screen.width / 2
        
        // 左側にある場合は左下1/4、右側にある場合は右下1/4に配置
        let isOnLeftSide = windowCenterX < screenCenterX
        
        if isOnLeftSide {
            // 左下1/4
            snapBottomLeft(window: window, screen: screen)
        } else {
            // 右下1/4
            snapBottomRight(window: window, screen: screen)
        }
    }
    
    private func snapTopLeft(window: AXUIElement, screen: CGRect) {
        let frame = CGRect(
            x: screen.origin.x,
            y: screen.origin.y,
            width: screen.width / 2,
            height: screen.height / 2
        )
        setWindowFrame(window, frame: frame)
        lastSnapState = .quarterTopLeft
        print("📍 左上1/4に配置")
    }
    
    private func snapTopRight(window: AXUIElement, screen: CGRect) {
        let frame = CGRect(
            x: screen.origin.x + screen.width / 2,
            y: screen.origin.y,
            width: screen.width / 2,
            height: screen.height / 2
        )
        setWindowFrame(window, frame: frame)
        lastSnapState = .quarterTopRight
        print("📍 右上1/4に配置")
    }
    
    private func snapBottomLeft(window: AXUIElement, screen: CGRect) {
        let frame = CGRect(
            x: screen.origin.x,
            y: screen.origin.y + screen.height / 2,
            width: screen.width / 2,
            height: screen.height / 2
        )
        setWindowFrame(window, frame: frame)
        lastSnapState = .quarterBottomLeft
        print("📍 左下1/4に配置")
    }
    
    private func snapBottomRight(window: AXUIElement, screen: CGRect) {
        let frame = CGRect(
            x: screen.origin.x + screen.width / 2,
            y: screen.origin.y + screen.height / 2,
            width: screen.width / 2,
            height: screen.height / 2
        )
        setWindowFrame(window, frame: frame)
        lastSnapState = .quarterBottomRight
        print("📍 右下1/4に配置")
    }
    
    private func maximize(window: AXUIElement, screen: CGRect) {
        setWindowFrame(window, frame: screen)
        lastSnapState = .none
        print("📍 最大化")
    }
    
    // MARK: - 1/4から1/2に拡大
    
    private func expandToHalfLeft(window: AXUIElement, screen: CGRect) {
        print("📍 左半分に拡大")
        let frame = CGRect(
            x: screen.origin.x,
            y: screen.origin.y,
            width: screen.width / 2,
            height: screen.height
        )
        setWindowFrame(window, frame: frame)
        lastSnapState = .halfLeft
    }
    
    private func expandToHalfRight(window: AXUIElement, screen: CGRect) {
        print("📍 右半分に拡大")
        let frame = CGRect(
            x: screen.origin.x + screen.width / 2,
            y: screen.origin.y,
            width: screen.width / 2,
            height: screen.height
        )
        setWindowFrame(window, frame: frame)
        lastSnapState = .halfRight
    }
    
    private func moveToNextDisplay(window: AXUIElement) {
        let screens = NSScreen.screens
        guard screens.count > 1 else {
            print("⚠️ ディスプレイが1台しかありません")
            return
        }
        
        guard let currentScreen = getCurrentScreen() else { return }
        
        // 現在のスクリーンのインデックスを取得
        guard let currentIndex = screens.firstIndex(of: currentScreen) else { return }
        
        // 次のスクリーンを取得（循環）
        let nextIndex = (currentIndex + 1) % screens.count
        let nextScreen = screens[nextIndex]
        
        // ウィンドウの現在のサイズを取得
        var value: AnyObject?
        let result = AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &value)
        
        var windowSize = CGSize(width: nextScreen.visibleFrame.width / 2, height: nextScreen.visibleFrame.height)
        
        if result == .success, let sizeValue = value as! AXValue? {
            AXValueGetValue(sizeValue, .cgSize, &windowSize)
        }
        
        // 次のスクリーンの中央に配置
        let frame = CGRect(
            x: nextScreen.visibleFrame.origin.x + (nextScreen.visibleFrame.width - windowSize.width) / 2,
            y: nextScreen.visibleFrame.origin.y + (nextScreen.visibleFrame.height - windowSize.height) / 2,
            width: windowSize.width,
            height: windowSize.height
        )
        
        setWindowFrame(window, frame: frame)
        print("✅ ディスプレイを移動しました")
    }
}
