// BookshelfView.swift
// 📚 书架页面
//
// 关键修复：
// 1. 导入文件改为异步操作，不会卡住界面
// 2. 内容存到磁盘文件，不塞进数据库
// 3. 导入时显示加载提示

import SwiftUI
import SwiftData

struct BookshelfView: View {

    @Query(sort: \Book.addedDate, order: .reverse) private var books: [Book]
    @Environment(\.modelContext) private var modelContext

    @State private var showingImporter = false
    @State private var isImporting = false  // 是否正在导入中
    @State private var importError: String? // 导入错误提示

    var body: some View {
        NavigationStack {
            ZStack {
                Group {
                    if books.isEmpty && !isImporting {
                        emptyStateView
                    } else {
                        bookListView
                    }
                }

                // 导入中的遮罩提示
                if isImporting {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("正在导入小说...")
                            .font(.headline)
                    }
                    .padding(32)
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .navigationTitle("书架")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingImporter = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(isImporting)
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.plainText],
                allowsMultipleSelection: true
            ) { result in
                handleFileImport(result)
            }
            .alert("导入失败", isPresented: .init(
                get: { importError != nil },
                set: { if !$0 { importError = nil } }
            )) {
                Button("好的") { importError = nil }
            } message: {
                Text(importError ?? "")
            }
        }
    }

    // MARK: - 子视图

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("书架空空的", systemImage: "book.closed")
        } description: {
            Text("点击右上角 + 号，导入 TXT 小说开始阅读")
        } actions: {
            Button("导入小说") {
                showingImporter = true
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var bookListView: some View {
        List {
            ForEach(books) { book in
                NavigationLink {
                    ReadingView(book: book)
                } label: {
                    BookRowView(book: book)
                }
            }
            .onDelete(perform: deleteBooks)
        }
    }

    // MARK: - 导入逻辑（异步，不会卡界面）

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            isImporting = true
            // Task 把耗时操作放到后台，界面不会卡
            Task {
                for url in urls {
                    do {
                        try await importBook(from: url)
                    } catch {
                        importError = "导入 \(url.lastPathComponent) 失败：\(error.localizedDescription)"
                    }
                }
                isImporting = false
            }
        case .failure(let error):
            importError = error.localizedDescription
        }
    }

    /// 异步导入一本书
    @MainActor
    private func importBook(from url: URL) async throws {
        guard url.startAccessingSecurityScopedResource() else {
            throw ImportError.accessDenied
        }
        defer { url.stopAccessingSecurityScopedResource() }

        // 在后台线程读取文件内容
        let content = try await Task.detached {
            // 先尝试 UTF-8，失败就试 GBK（很多中文小说用 GBK 编码）
            if let text = try? String(contentsOf: url, encoding: .utf8) {
                return text
            }
            let gbkEncoding = String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(
                CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)
            ))
            if let text = try? String(contentsOf: url, encoding: gbkEncoding) {
                return text
            }
            throw ImportError.encodingFailed
        }.value

        let title = url.deletingPathExtension().lastPathComponent
        let book = Book(title: title, fileName: url.lastPathComponent, totalCharacters: content.count)

        // 先把内容存到磁盘文件
        try BookStorage.saveContent(content, id: book.storageId)

        // 再把轻量信息存到数据库
        modelContext.insert(book)
        try modelContext.save()
    }

    private func deleteBooks(at offsets: IndexSet) {
        for index in offsets {
            books[index].deleteContentFile()
            modelContext.delete(books[index])
        }
    }
}

/// 导入错误类型
enum ImportError: LocalizedError {
    case accessDenied
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .accessDenied: return "无法访问文件，请重新选择"
        case .encodingFailed: return "无法识别文件编码（支持 UTF-8 和 GBK）"
        }
    }
}

// MARK: - 书籍行视图

struct BookRowView: View {
    let book: Book

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 6)
                .fill(.blue.gradient)
                .frame(width: 44, height: 60)
                .overlay {
                    Image(systemName: "book.closed.fill")
                        .foregroundStyle(.white)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline)
                    .lineLimit(1)

                HStack(spacing: 12) {
                    Label("\(book.totalCharacters / 10000).\((book.totalCharacters % 10000) / 1000)万字",
                          systemImage: "text.word.spacing")
                    Label(book.formattedReadingTime, systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                ProgressView(value: book.readingProgress)
                    .tint(book.readingProgress > 0 ? .blue : .gray)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    BookshelfView()
        .modelContainer(for: [Book.self, ReadingSession.self], inMemory: true)
        .environment(ReadingSettings())
}
