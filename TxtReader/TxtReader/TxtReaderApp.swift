// TxtReaderApp.swift
// 🚪 App 入口

import SwiftUI
import SwiftData

@main
struct TxtReaderApp: App {

    @State private var readingSettings = ReadingSettings()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environment(readingSettings)
        }
        .modelContainer(for: [Book.self, ReadingSession.self])
    }
}
