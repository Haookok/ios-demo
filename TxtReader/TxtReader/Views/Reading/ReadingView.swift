// ReadingView.swift
// 📖 阅读页面 —— 连续滚动 + 后台预加载 + 沉浸模式
//
// 性能关键设计：
// - 每个章节是独立的 ChapterSectionView，管理自己的 @State
// - ContentCache 是普通类，不是 @Observable，不会触发全局刷新
// - 章节内容通过回调按需送达，只刷新该章节的视图
// - 使用 UIKit UITapGestureRecognizer 检测点击，不干扰 ScrollView 滚动

import SwiftUI
import SwiftData

// MARK: - 不干扰滚动的点击检测（挂到 ScrollView 上）

/// 把 UITapGestureRecognizer 直接加到 UIScrollView 上
/// 这样 ScrollView 自己处理"滑还是点"的判断，完全不冲突
struct ScrollViewTapDetector: UIViewRepresentable {
    let onTap: () -> Void

    func makeUIView(context: Context) -> UIView {
        let view = TapProxyView()
        view.tapCallback = onTap
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        (uiView as? TapProxyView)?.tapCallback = onTap
    }

    class TapProxyView: UIView {
        var tapCallback: (() -> Void)?
        private var gestureAdded = false

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard !gestureAdded else { return }

            // 沿视图树向上找到 UIScrollView，把手势加到它身上
            var current: UIView? = superview
            while let view = current {
                if let scrollView = view as? UIScrollView {
                    let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
                    tap.cancelsTouchesInView = false
                    tap.delaysTouchesBegan = false
                    tap.delaysTouchesEnded = false
                    scrollView.addGestureRecognizer(tap)
                    gestureAdded = true
                    break
                }
                current = view.superview
            }
        }

        @objc private func handleTap() { tapCallback?() }
    }
}

// MARK: - 左滑返回手势（隐藏导航栏后重新启用系统返回手势）

struct SwipeBackEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { SwipeBackVC() }
    func updateUIViewController(_ vc: UIViewController, context: Context) {}

    class SwipeBackVC: UIViewController {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.isEnabled = true
            navigationController?.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}

struct ReadingView: View {

    @Bindable var book: Book
    @Environment(ReadingSettings.self) private var settings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme

    @State private var chapters: [Chapter] = []
    @State private var contentCache: ContentCache?
    @State private var currentChapterIndex: Int = 0

    @State private var showControls = false
    @State private var showChapterList = false
    @State private var showSettings = false
    @State private var scrollTarget: Int?
    @State private var scrollAnimated = false // false = 瞬移，true = 动画滚动
    @State private var isBookLoaded = false

    @State private var readingTimer: Timer?
    @State private var sessionStartTime: Date?
    @State private var sessionDuration: TimeInterval = 0

    var body: some View {
        ZStack {
            settings.theme.backgroundColor(for: colorScheme)
                .ignoresSafeArea()

            scrollContent

            controlOverlay
        }
        .background { SwipeBackEnabler() }
        .navigationBarHidden(true)
        .statusBar(hidden: !showControls)
        .toolbar(showControls ? .visible : .hidden, for: .tabBar)
        .onAppear {
            if !isBookLoaded { loadBook() }
            startReadingSession()
        }
        .onDisappear {
            saveProgress()
            endReadingSession()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            saveProgress()
            endReadingSession()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            startReadingSession()
        }
        .sheet(isPresented: $showChapterList) {
            ChapterListView(chapters: chapters, currentIndex: currentChapterIndex) { index in
                jumpToChapter(index)
                showChapterList = false
            }
        }
        .sheet(isPresented: $showSettings) {
            ReadingSettingsPanel()
                .presentationDetents([.medium])
        }
    }

    // MARK: - 连续滚动内容

    private var scrollContent: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(chapters) { chapter in
                        ChapterSectionView(
                            chapter: chapter,
                            cache: contentCache,
                            settings: settings
                        )
                        .id(chapter.id)
                        .onAppear { onChapterAppear(chapter.id) }
                    }

                    Color.clear.frame(height: 120)
                }
                // 手势检测器挂在 ScrollView 内部，自动找到 UIScrollView 并绑定
                .background {
                    ScrollViewTapDetector {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showControls.toggle()
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.immediately)
            .onChange(of: scrollTarget) { _, target in
                if let target {
                    if scrollAnimated {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo(target, anchor: .top)
                        }
                    } else {
                        proxy.scrollTo(target, anchor: .top)
                    }
                    scrollTarget = nil
                }
            }
        }
    }

    // MARK: - 控制栏（顶部 + 底部 + 中间可点击关闭区域）

    private var controlOverlay: some View {
        VStack(spacing: 0) {
            topBar
            Spacer()
            bottomBar
        }
        .opacity(showControls ? 1 : 0)
        .allowsHitTesting(showControls)
        .animation(.easeInOut(duration: 0.3), value: showControls)
    }

    private var topBar: some View {
        HStack {
            BackButton()

            Text(book.title)
                .font(.headline)
                .lineLimit(1)

            Spacer()

            if !chapters.isEmpty {
                Text("\(currentChapterIndex + 1)/\(chapters.count)")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(.ultraThinMaterial)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            bottomButton(icon: "chevron.left", label: "上一章") {
                if currentChapterIndex > 0 { jumpToChapter(currentChapterIndex - 1) }
            }
            .disabled(currentChapterIndex <= 0)

            bottomButton(icon: "list.bullet", label: "目录") {
                showChapterList = true
            }

            bottomButton(icon: "textformat.size", label: "设置") {
                showSettings = true
            }

            bottomButton(icon: "chevron.right", label: "下一章") {
                if currentChapterIndex < chapters.count - 1 { jumpToChapter(currentChapterIndex + 1) }
            }
            .disabled(currentChapterIndex >= chapters.count - 1)
        }
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    private func bottomButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.title3)
                Text(label).font(.caption2)
            }
            .frame(maxWidth: .infinity)
        }
        .tint(settings.theme.textColor(for: colorScheme))
    }

    // MARK: - 数据加载

    private func loadBook() {
        chapters = book.loadChapters()
        guard !chapters.isEmpty else { return }

        let cache = ContentCache(storageId: book.storageId, chapters: chapters)
        contentCache = cache

        let savedPos = book.readingPosition
        let startIndex = chapters.lastIndex(where: { $0.startPosition <= savedPos }) ?? 0
        currentChapterIndex = startIndex

        // 预加载起始位置附近的章节
        cache.loadImmediately(startIndex)
        if startIndex + 1 < chapters.count { cache.loadImmediately(startIndex + 1) }
        if startIndex > 0 { cache.loadImmediately(startIndex - 1) }
        cache.updateReadingPosition(startIndex)

        // 首次进入：瞬移到上次位置，不做滚动动画
        scrollAnimated = false
        isBookLoaded = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            scrollTarget = startIndex
        }
    }

    /// 章节出现在屏幕上时触发——持续保存进度
    private func onChapterAppear(_ chapterIndex: Int) {
        currentChapterIndex = chapterIndex
        contentCache?.updateReadingPosition(chapterIndex)
        saveProgress() // 每滑到新章节就保存，切 Tab 也不丢
    }

    private func jumpToChapter(_ index: Int) {
        guard index >= 0, index < chapters.count else { return }
        contentCache?.loadImmediately(index)
        currentChapterIndex = index
        scrollAnimated = true // 手动跳转用动画
        scrollTarget = index
        saveProgress()
        withAnimation(.easeInOut(duration: 0.25)) {
            showControls = false
        }
    }

    private func saveProgress() {
        guard currentChapterIndex < chapters.count else { return }
        book.readingPosition = chapters[currentChapterIndex].startPosition
        book.lastReadDate = Date()
    }

    // MARK: - 阅读计时

    private func startReadingSession() {
        sessionStartTime = Date()
        sessionDuration = 0
        readingTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            sessionDuration += 1
        }
    }

    private func endReadingSession() {
        readingTimer?.invalidate()
        readingTimer = nil
        guard let startTime = sessionStartTime, sessionDuration >= 5 else { return }
        book.totalReadingTime += sessionDuration
        let session = ReadingSession(
            bookTitle: book.title, startTime: startTime,
            duration: sessionDuration, charactersRead: 0
        )
        modelContext.insert(session)
        sessionStartTime = nil
    }
}

// MARK: - 单个章节视图（独立管理自己的内容状态）

/// 每个章节是独立的视图，有自己的 @State
/// 这样加载一个章节不会导致其他章节重新渲染
struct ChapterSectionView: View {

    let chapter: Chapter
    let cache: ContentCache?
    let settings: ReadingSettings

    @Environment(\.colorScheme) private var colorScheme
    @State private var text: String = ""
    @State private var isLoaded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(chapter.title)
                .font(.system(size: settings.fontSize + 4, weight: .bold))
                .foregroundStyle(settings.theme.textColor(for: colorScheme))
                .padding(.horizontal, 20)
                .padding(.top, 40)
                .padding(.bottom, 16)

            if isLoaded {
                Text(text)
                    .font(.system(size: settings.fontSize))
                    .foregroundStyle(settings.theme.textColor(for: colorScheme))
                    .lineSpacing(settings.lineSpacing)
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 200)
            }

            Rectangle()
                .fill(settings.theme.textColor(for: colorScheme).opacity(0.1))
                .frame(height: 1)
                .padding(.horizontal, 20)
                .padding(.top, 32)
        }
        .onAppear { loadContent() }
    }

    private func loadContent() {
        guard !isLoaded else { return }

        // 先检查缓存
        if let cached = cache?.content(for: chapter.id) {
            text = cached
            isLoaded = true
            return
        }

        // 注册回调，等后台加载完成
        cache?.onLoaded(chapter: chapter.id) { content in
            text = content
            isLoaded = true
        }
    }
}

// MARK: - 返回按钮

struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button { dismiss() } label: {
            Image(systemName: "chevron.left")
                .font(.title3)
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
        .tint(.primary)
    }
}

// MARK: - 阅读设置面板

struct ReadingSettingsPanel: View {
    @Environment(ReadingSettings.self) private var settings
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            List {
                Section("字体大小") {
                    HStack {
                        Text("A").font(.system(size: 14))
                        Slider(value: $settings.fontSize, in: ReadingSettings.fontSizeRange, step: 1)
                        Text("A").font(.system(size: 24))
                    }
                    Text("当前：\(Int(settings.fontSize))号字")
                        .foregroundStyle(.secondary)
                }
                Section("行间距") {
                    Slider(value: $settings.lineSpacing, in: ReadingSettings.lineSpacingRange, step: 1)
                    Text("当前：\(Int(settings.lineSpacing))")
                        .foregroundStyle(.secondary)
                }
                Section("显示") {
                    Toggle("护眼模式", isOn: Binding(
                        get: { settings.theme == .sepia },
                        set: { settings.theme = $0 ? .sepia : .standard }
                    ))
                    .tint(.orange)

                    if colorScheme == .dark {
                        Text("深色模式下自动跟随系统")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Section("预览") {
                    Text("白日依山尽，黄河入海流。\n欲穷千里目，更上一层楼。")
                        .font(.system(size: settings.fontSize))
                        .lineSpacing(settings.lineSpacing)
                        .foregroundStyle(settings.theme.textColor(for: colorScheme))
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(settings.theme.backgroundColor(for: colorScheme))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .navigationTitle("阅读设置")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    ReadingView(book: {
        let b = Book(title: "预览书", fileName: "preview.txt", totalCharacters: 100)
        b.storageId = "preview"
        return b
    }())
    .modelContainer(for: [Book.self, ReadingSession.self], inMemory: true)
    .environment(ReadingSettings())
}
