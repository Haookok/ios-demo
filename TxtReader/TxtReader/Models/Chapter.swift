// Chapter.swift
// 📑 章节信息

import Foundation

struct Chapter: Identifiable, Equatable {
    let id: Int
    let title: String
    let startPosition: Int
    let length: Int
}

enum ChapterParser {

    static func parse(nsContent: NSString) -> [Chapter] {
        let patterns = [
            "^\\s*第[一二三四五六七八九十百千万零〇\\d]+[章节回卷部集].*",
            "^\\s*[Cc]hapter\\s+\\d+.*",
            "^\\s*[Pp]art\\s+\\d+.*",
        ]

        let combinedPattern = patterns.joined(separator: "|")

        guard let regex = try? NSRegularExpression(
            pattern: combinedPattern,
            options: [.anchorsMatchLines]
        ) else {
            return makeFallbackChapters(totalLength: nsContent.length)
        }

        let matches = regex.matches(
            in: nsContent as String,
            range: NSRange(location: 0, length: nsContent.length)
        )

        guard !matches.isEmpty else {
            return makeFallbackChapters(totalLength: nsContent.length)
        }

        var chapters: [Chapter] = []

        for (index, match) in matches.enumerated() {
            let titleRange = match.range
            let title = nsContent.substring(with: titleRange)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let startPos = titleRange.location

            let endPos: Int
            if index + 1 < matches.count {
                endPos = matches[index + 1].range.location
            } else {
                endPos = nsContent.length
            }

            chapters.append(Chapter(
                id: index,
                title: title,
                startPosition: startPos,
                length: endPos - startPos
            ))
        }

        if let first = chapters.first, first.startPosition > 0 {
            let prologue = Chapter(id: -1, title: "序章", startPosition: 0, length: first.startPosition)
            chapters.insert(prologue, at: 0)
            chapters = chapters.enumerated().map { index, ch in
                Chapter(id: index, title: ch.title, startPosition: ch.startPosition, length: ch.length)
            }
        }

        return chapters
    }

    private static func makeFallbackChapters(totalLength: Int) -> [Chapter] {
        let chunkSize = 5000
        if totalLength <= chunkSize {
            return [Chapter(id: 0, title: "全文", startPosition: 0, length: totalLength)]
        }

        var chapters: [Chapter] = []
        var pos = 0
        var index = 0
        while pos < totalLength {
            let length = min(chunkSize, totalLength - pos)
            chapters.append(Chapter(id: index, title: "第 \(index + 1) 节", startPosition: pos, length: length))
            pos += length
            index += 1
        }
        return chapters
    }
}
