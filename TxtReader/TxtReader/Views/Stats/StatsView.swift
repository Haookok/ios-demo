// StatsView.swift
// 📊 统计页面 —— 看看你读了多少书、花了多少时间
//
// 就像学校的成绩单，但这里记录的是你的阅读成就

import SwiftUI
import SwiftData

struct StatsView: View {

    @Query(sort: \ReadingSession.startTime, order: .reverse) private var sessions: [ReadingSession]
    @Query private var books: [Book]

    var body: some View {
        NavigationStack {
            List {
                // MARK: - 总览卡片
                Section("总览") {
                    HStack(spacing: 20) {
                        statCard(
                            title: "书架",
                            value: "\(books.count)",
                            unit: "本",
                            icon: "books.vertical",
                            color: .blue
                        )
                        statCard(
                            title: "总时长",
                            value: totalReadingTimeFormatted.value,
                            unit: totalReadingTimeFormatted.unit,
                            icon: "clock",
                            color: .orange
                        )
                        statCard(
                            title: "今日",
                            value: todayReadingTimeFormatted.value,
                            unit: todayReadingTimeFormatted.unit,
                            icon: "sun.max",
                            color: .green
                        )
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                // MARK: - 最近阅读记录
                Section("最近阅读") {
                    if sessions.isEmpty {
                        ContentUnavailableView {
                            Label("还没有阅读记录", systemImage: "clock.badge.questionmark")
                        } description: {
                            Text("打开一本书开始阅读，这里就会出现记录")
                        }
                    } else {
                        ForEach(sessions.prefix(20)) { session in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(session.bookTitle)
                                        .font(.headline)
                                    Text(session.startTime, style: .date)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text(session.formattedDuration)
                                    .font(.subheadline)
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("阅读统计")
        }
    }

    // MARK: - 子视图

    private func statCard(
        title: String,
        value: String,
        unit: String,
        icon: String,
        color: Color
    ) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title)
                .fontWeight(.bold)

            Text(unit)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - 计算属性

    /// 总阅读时长
    private var totalReadingTimeFormatted: (value: String, unit: String) {
        let total = sessions.reduce(0) { $0 + $1.duration }
        let hours = Int(total) / 3600
        let minutes = (Int(total) % 3600) / 60

        if hours > 0 {
            return ("\(hours)", "小时\(minutes)分")
        } else {
            return ("\(minutes)", "分钟")
        }
    }

    /// 今日阅读时长
    private var todayReadingTimeFormatted: (value: String, unit: String) {
        let today = Calendar.current.startOfDay(for: Date())
        let todaySessions = sessions.filter { $0.date == today }
        let total = todaySessions.reduce(0) { $0 + $1.duration }
        let minutes = Int(total) / 60

        if minutes >= 60 {
            return ("\(minutes / 60)", "小时\(minutes % 60)分")
        } else {
            return ("\(minutes)", "分钟")
        }
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [Book.self, ReadingSession.self], inMemory: true)
}
