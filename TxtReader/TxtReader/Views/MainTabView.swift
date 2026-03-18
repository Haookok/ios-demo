// MainTabView.swift
// 🏠 主页面 —— 底部 Tab 导航 + 全局主题背景

import SwiftUI

struct MainTabView: View {

    @Environment(ReadingSettings.self) private var settings
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        TabView {
            Tab("书架", systemImage: "books.vertical") {
                BookshelfView()
            }

            Tab("统计", systemImage: "chart.bar") {
                StatsView()
            }

            Tab("设置", systemImage: "gearshape") {
                SettingsView()
            }
        }
        // 护眼模式下整个 App 的 tint 色调跟着变
        .tint(colorScheme == .light && settings.theme == .sepia
              ? Color(red: 0.55, green: 0.40, blue: 0.20)
              : .blue)
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [Book.self, ReadingSession.self], inMemory: true)
        .environment(ReadingSettings())
}
