// ContentCache.swift
// 🧠 章节内容缓存 —— 纯数据缓存，不触发 SwiftUI 刷新
//
// 之前的问题：用 @Observable，每加载一章就让所有章节视图重新渲染
// 现在的做法：普通类 + 回调通知，每个章节视图独立管理自己的内容

import Foundation

final class ContentCache: @unchecked Sendable {

    private var cache: [Int: String] = [:]
    private let lock = NSLock()

    private let storageId: String
    private let chapters: [Chapter]

    /// 章节加载完成后的回调：(章节索引, 内容)
    /// 每个 ChapterSectionView 注册自己的回调，只在自己的内容就绪时收到通知
    private var callbacks: [Int: (String) -> Void] = [:]

    private let lookBehind = 2
    private let lookAhead = 5

    init(storageId: String, chapters: [Chapter]) {
        self.storageId = storageId
        self.chapters = chapters
    }

    /// 同步获取缓存内容（已有则立即返回）
    func content(for index: Int) -> String? {
        lock.lock()
        defer { lock.unlock() }
        return cache[index]
    }

    /// 立即同步加载（首次打开 / 跳转时用）
    func loadImmediately(_ index: Int) {
        guard index >= 0, index < chapters.count else { return }
        lock.lock()
        if cache[index] != nil { lock.unlock(); return }
        lock.unlock()

        let chapter = chapters[index]
        let text = BookStorage.readContent(
            id: storageId, from: chapter.startPosition, length: chapter.length
        )

        lock.lock()
        cache[index] = text
        let callback = callbacks[index]
        lock.unlock()

        callback?(text)
    }

    /// 注册回调：当指定章节加载完成时通知
    func onLoaded(chapter index: Int, callback: @escaping (String) -> Void) {
        lock.lock()
        if let existing = cache[index] {
            lock.unlock()
            callback(existing)
            return
        }
        callbacks[index] = callback
        lock.unlock()
    }

    /// 移除回调（视图消失时调用，防止内存泄漏）
    func removeCallback(for index: Int) {
        lock.lock()
        callbacks.removeValue(forKey: index)
        lock.unlock()
    }

    /// 通知缓存当前阅读位置，触发后台预加载
    func updateReadingPosition(_ currentIndex: Int) {
        let start = max(0, currentIndex - lookBehind)
        let end = min(chapters.count - 1, currentIndex + lookAhead)

        for i in start...end {
            lock.lock()
            let alreadyLoaded = cache[i] != nil
            lock.unlock()

            if !alreadyLoaded {
                let chapter = chapters[i]
                let sid = storageId
                let chapterIndex = i

                Task.detached { [weak self] in
                    let text = BookStorage.readContent(
                        id: sid, from: chapter.startPosition, length: chapter.length
                    )
                    guard let self else { return }

                    self.lock.lock()
                    self.cache[chapterIndex] = text
                    let callback = self.callbacks[chapterIndex]
                    self.lock.unlock()

                    if let callback {
                        await MainActor.run { callback(text) }
                    }
                }
            }
        }

        // 清理远处缓存
        let keepStart = max(0, start - 3)
        let keepEnd = min(chapters.count - 1, end + 3)
        lock.lock()
        for key in cache.keys where key < keepStart || key > keepEnd {
            cache.removeValue(forKey: key)
        }
        lock.unlock()
    }
}
