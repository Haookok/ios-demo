// ChapterListView.swift
// 📑 章节目录 —— 列出所有章节，点击快速跳转

import SwiftUI

struct ChapterListView: View {

    let chapters: [Chapter]
    let currentIndex: Int
    let onSelect: (Int) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(chapters.enumerated()), id: \.offset) { index, chapter in
                    Button {
                        onSelect(index)
                    } label: {
                        HStack {
                            // 当前章节高亮
                            if index == currentIndex {
                                Image(systemName: "bookmark.fill")
                                    .foregroundStyle(.blue)
                                    .font(.caption)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(chapter.title)
                                    .font(index == currentIndex ? .headline : .body)
                                    .foregroundStyle(index == currentIndex ? .blue : .primary)
                                    .lineLimit(1)

                                Text("\(chapter.length)字")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if index == currentIndex {
                                Text("当前")
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .navigationTitle("目录（\(chapters.count)章）")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ChapterListView(
        chapters: [
            Chapter(id: 0, title: "序章", startPosition: 0, length: 3000),
            Chapter(id: 1, title: "第一章 起源", startPosition: 3000, length: 5000),
            Chapter(id: 2, title: "第二章 黑暗森林", startPosition: 8000, length: 4500),
        ],
        currentIndex: 1
    ) { _ in }
}
