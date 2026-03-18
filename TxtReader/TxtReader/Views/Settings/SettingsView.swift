// SettingsView.swift
// ⚙️ 设置页面 —— 调整 App 的各种选项

import SwiftUI
import SwiftData

struct SettingsView: View {

    @Environment(ReadingSettings.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Query private var books: [Book]
    @Query private var sessions: [ReadingSession]

    // 确认清空数据的弹窗
    @State private var showClearConfirm = false

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            List {
                // MARK: - 阅读偏好
                Section("阅读偏好") {
                    // 字体大小
                    HStack {
                        Label("字体大小", systemImage: "textformat.size")
                        Spacer()
                        Text("\(Int(settings.fontSize))")
                            .foregroundStyle(.secondary)
                        Stepper("", value: $settings.fontSize, in: ReadingSettings.fontSizeRange, step: 1)
                            .labelsHidden()
                    }

                    // 行间距
                    HStack {
                        Label("行间距", systemImage: "text.line.spacing")
                        Spacer()
                        Text("\(Int(settings.lineSpacing))")
                            .foregroundStyle(.secondary)
                        Stepper("", value: $settings.lineSpacing, in: ReadingSettings.lineSpacingRange, step: 1)
                            .labelsHidden()
                    }

                    // 护眼模式
                    Toggle(isOn: Binding(
                        get: { settings.theme == .sepia },
                        set: { settings.theme = $0 ? .sepia : .standard }
                    )) {
                        Label("护眼模式", systemImage: "eye")
                    }
                    .tint(.orange)
                }

                // MARK: - 数据管理
                Section("数据管理") {
                    HStack {
                        Label("书架藏书", systemImage: "books.vertical")
                        Spacer()
                        Text("\(books.count) 本")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Label("阅读记录", systemImage: "list.bullet.clipboard")
                        Spacer()
                        Text("\(sessions.count) 条")
                            .foregroundStyle(.secondary)
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("清空所有数据", systemImage: "trash")
                    }
                }

                // MARK: - 关于
                Section("关于") {
                    HStack {
                        Label("版本", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Label("开发者", systemImage: "person")
                        Spacer()
                        Text("iOS 学习项目")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .alert("确认清空？", isPresented: $showClearConfirm) {
                Button("取消", role: .cancel) { }
                Button("清空", role: .destructive) {
                    clearAllData()
                }
            } message: {
                Text("这会删除所有书籍和阅读记录，且无法恢复")
            }
        }
    }

    /// 清空所有数据
    private func clearAllData() {
        books.forEach { modelContext.delete($0) }
        sessions.forEach { modelContext.delete($0) }
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Book.self, ReadingSession.self], inMemory: true)
        .environment(ReadingSettings())
}
