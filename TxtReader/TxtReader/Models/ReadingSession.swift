// ReadingSession.swift
// ⏱️ "阅读记录"的蓝图 —— 记录每一次阅读行为
//
// 想象你有一个阅读打卡本：
// - 今天读了哪本书？
// - 从几点开始读的？
// - 读了多长时间？
// - 读了多少字？
//
// 每次打开书阅读，就会产生一条记录

import Foundation
import SwiftData

@Model
final class ReadingSession {

    /// 读的是哪本书的书名
    var bookTitle: String

    /// 这次阅读开始的时间
    var startTime: Date

    /// 这次阅读的时长（单位：秒）
    var duration: TimeInterval

    /// 这次阅读在哪一天（用于按天统计）
    /// 比如 2026-03-18，不包含具体的时分秒
    var date: Date

    /// 这次阅读了多少个字
    var charactersRead: Int

    init(bookTitle: String, startTime: Date, duration: TimeInterval, charactersRead: Int) {
        self.bookTitle = bookTitle
        self.startTime = startTime
        self.duration = duration
        self.charactersRead = charactersRead

        // 提取日期部分（去掉时分秒），方便按天统计
        let calendar = Calendar.current
        self.date = calendar.startOfDay(for: startTime)
    }

    /// 格式化的时长文字
    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60

        if minutes > 0 {
            return "\(minutes)分\(seconds)秒"
        } else {
            return "\(seconds)秒"
        }
    }
}
