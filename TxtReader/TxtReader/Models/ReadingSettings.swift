// ReadingSettings.swift
// ⚙️ 阅读设置
//
// 夜间模式：跟随系统
// 护眼模式：仅在白天模式下生效，整个 App 跟着变

import SwiftUI

/// 护眼模式：标准 / 护眼（仅白天生效）
enum ReadingTheme: String, CaseIterable, Codable {
    case standard = "标准"
    case sepia = "护眼"

    /// 根据系统当前的深浅模式返回背景色
    func backgroundColor(for scheme: ColorScheme) -> Color {
        if scheme == .dark {
            return Color(uiColor: .systemBackground)
        }
        switch self {
        case .standard: return .white
        case .sepia: return Color(red: 0.96, green: 0.93, blue: 0.87)
        }
    }

    /// 根据系统当前的深浅模式返回文字色
    func textColor(for scheme: ColorScheme) -> Color {
        if scheme == .dark {
            return Color(uiColor: .label)
        }
        switch self {
        case .standard: return .black
        case .sepia: return Color(red: 0.35, green: 0.30, blue: 0.20)
        }
    }
}

@Observable
class ReadingSettings {

    var fontSize: CGFloat {
        didSet { Self.defaults.set(fontSize, forKey: Self.kFontSize) }
    }

    var lineSpacing: CGFloat {
        didSet { Self.defaults.set(lineSpacing, forKey: Self.kLineSpacing) }
    }

    var theme: ReadingTheme {
        didSet { Self.defaults.set(theme.rawValue, forKey: Self.kTheme) }
    }

    static let fontSizeRange: ClosedRange<CGFloat> = 14...30
    static let lineSpacingRange: ClosedRange<CGFloat> = 4...16

    private static let defaults = UserDefaults.standard
    private static let kFontSize = "rs_fontSize"
    private static let kLineSpacing = "rs_lineSpacing"
    private static let kTheme = "rs_theme"

    init() {
        let d = Self.defaults
        self.fontSize = d.object(forKey: Self.kFontSize) != nil ? d.double(forKey: Self.kFontSize) : 18
        self.lineSpacing = d.object(forKey: Self.kLineSpacing) != nil ? d.double(forKey: Self.kLineSpacing) : 8
        if let raw = d.string(forKey: Self.kTheme), let t = ReadingTheme(rawValue: raw) {
            self.theme = t
        } else {
            self.theme = .standard
        }
    }
}
