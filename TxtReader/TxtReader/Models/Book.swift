// Book.swift
// 📚 "书"的蓝图
//
// 数据库只存轻量信息，小说内容存磁盘文件
// BookStorage 带内存缓存，读一次文件后所有章节读取都是瞬间完成

import Foundation
import SwiftData

@Model
final class Book {

    var title: String
    var fileName: String
    var storageId: String

    var readingPosition: Int
    var totalCharacters: Int

    var totalReadingTime: TimeInterval
    var lastReadDate: Date?
    var addedDate: Date

    init(title: String, fileName: String, totalCharacters: Int) {
        self.title = title
        self.fileName = fileName
        self.storageId = UUID().uuidString
        self.readingPosition = 0
        self.totalCharacters = totalCharacters
        self.totalReadingTime = 0
        self.lastReadDate = nil
        self.addedDate = Date()
    }

    var readingProgress: Double {
        guard totalCharacters > 0 else { return 0 }
        return Double(readingPosition) / Double(totalCharacters)
    }

    var readingProgressText: String {
        "\(Int(readingProgress * 100))%"
    }

    var formattedReadingTime: String {
        let hours = Int(totalReadingTime) / 3600
        let minutes = (Int(totalReadingTime) % 3600) / 60
        if hours > 0 {
            return "\(hours)小时\(minutes)分钟"
        } else if minutes > 0 {
            return "\(minutes)分钟"
        } else {
            return "刚开始"
        }
    }

    var contentFileURL: URL {
        BookStorage.fileURL(for: storageId)
    }

    func loadContent(from start: Int, length: Int) -> String {
        return BookStorage.readContent(id: storageId, from: start, length: length)
    }

    func loadChapters() -> [Chapter] {
        return BookStorage.loadChapters(id: storageId)
    }

    func deleteContentFile() {
        BookStorage.deleteFile(id: storageId)
    }
}

// MARK: - 书籍文件存储（带内存缓存）

enum BookStorage {

    private static var booksDirectory: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Books", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    // 内存缓存：打开一本书后，全文留在内存里
    // 一本小说大约 1-10MB，完全没问题
    // 避免每次读章节都重新打开文件（这是之前卡顿的根源之一）
    private static var cachedId: String?
    private static var cachedContent: NSString?

    static func fileURL(for id: String) -> URL {
        booksDirectory.appendingPathComponent("\(id).txt")
    }

    static func saveContent(_ content: String, id: String) throws {
        let url = fileURL(for: id)
        try content.write(to: url, atomically: true, encoding: .utf8)
    }

    /// 获取全文（带缓存，第二次调用直接返回内存中的）
    private static func getFullContent(id: String) -> NSString {
        if cachedId == id, let content = cachedContent {
            return content
        }
        let url = fileURL(for: id)
        let content = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        let nsContent = content as NSString
        cachedId = id
        cachedContent = nsContent
        return nsContent
    }

    static func readContent(id: String, from start: Int, length: Int) -> String {
        let content = getFullContent(id: id)
        let totalLength = content.length

        let safeStart = max(0, min(start, totalLength))
        let safeLength = min(length, totalLength - safeStart)
        guard safeLength > 0 else { return "" }

        return content.substring(with: NSRange(location: safeStart, length: safeLength))
    }

    static func loadChapters(id: String) -> [Chapter] {
        let content = getFullContent(id: id)
        return ChapterParser.parse(nsContent: content)
    }

    /// 清除缓存（切换书籍时调用）
    static func clearCache() {
        cachedId = nil
        cachedContent = nil
    }

    static func deleteFile(id: String) {
        if cachedId == id { clearCache() }
        let url = fileURL(for: id)
        try? FileManager.default.removeItem(at: url)
    }
}
