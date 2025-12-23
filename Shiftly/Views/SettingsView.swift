//
//  SettingsView.swift
//  Shiftly
//
//  設定画面（SwiftUI）
//

import SwiftUI

struct SettingsView: View {
    @State private var isEnabled = true
    @State private var hasPermission = PermissionManager.shared.hasPermission
    
    private let shortcuts = HotKeyConfig.defaults
    
    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            VStack(spacing: 8) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.accentColor)
                
                Text("Shiftly")
                    .font(.system(size: 32, weight: .bold))
                
                Text("ウィンドウ整列アプリ")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)
            .padding(.bottom, 30)
            
            Divider()
            
            // メインコンテンツ
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // 機能の有効/無効
                    VStack(alignment: .leading, spacing: 12) {
                        Text("機能")
                            .font(.headline)
                        
                        Toggle("ウィンドウ整列を有効にする", isOn: $isEnabled)
                            .onChange(of: isEnabled) { newValue in
                                HotKeyManager.shared.setEnabled(newValue)
                            }
                    }
                    
                    Divider()
                    
                    // アクセシビリティ権限
                    VStack(alignment: .leading, spacing: 12) {
                        Text("アクセシビリティ権限")
                            .font(.headline)
                        
                        HStack {
                            Image(systemName: hasPermission ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                .foregroundColor(hasPermission ? .green : .orange)
                            
                            Text(hasPermission ? "許可済み" : "未許可")
                                .foregroundColor(hasPermission ? .green : .orange)
                            
                            Spacer()
                            
                            if !hasPermission {
                                Button("システム設定を開く") {
                                    PermissionManager.shared.openSystemPreferences()
                                }
                                .buttonStyle(.borderedProminent)
                            }
                        }
                        
                        if !hasPermission {
                            Text("ウィンドウを整列するには、アクセシビリティ権限が必要です。")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Divider()
                    
                    // ショートカット一覧
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ショートカット")
                            .font(.headline)
                        
                        VStack(spacing: 0) {
                            ForEach(Array(shortcuts.enumerated()), id: \.offset) { index, shortcut in
                                HStack {
                                    Text(shortcut.action.displayName)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    Text(shortcut.displayName)
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(index % 2 == 0 ? Color.clear : Color.gray.opacity(0.05))
                            }
                        }
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
                .padding(24)
            }
            
            Divider()
            
            // フッター
            HStack {
                Text("Version 1.0.0")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
        }
        .frame(width: 600, height: 600)
        .onAppear {
            // 権限状態の監視
            NotificationCenter.default.addObserver(
                forName: PermissionManager.permissionStatusChangedNotification,
                object: nil,
                queue: .main
            ) { notification in
                if let hasPermission = notification.userInfo?["hasPermission"] as? Bool {
                    self.hasPermission = hasPermission
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
