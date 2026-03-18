# 学习进度

## 当前状态
- 阶段：Stage 1 - TxtReader 小说阅读器开发
- 课时：迭代优化中
- 状态：核心功能完成，持续打磨体验

## 已完成内容
- [x] 项目搭建 + Cursor Rules/Skills
- [x] Xcode 26.3 + iPhone 13 Pro 真机调试
- [x] 数据模型（Book, ReadingSession, ReadingSettings, Chapter）
- [x] Tab 导航（书架/统计/设置）
- [x] 书架（导入 TXT + 异步加载 + GBK 支持）
- [x] 阅读界面（连续滚动 LazyVStack + ContentCache 预加载）
- [x] UIKit 手势不干扰 ScrollView 滚动
- [x] 章节自动识别 + 章节目录跳转
- [x] 沉浸模式（点击切换控制栏 + Tab 栏淡入淡出）
- [x] 阅读进度记忆（每章自动保存 + 瞬移到上次位置）
- [x] 设置持久化到 UserDefaults
- [x] 夜间模式跟随系统（不再手动切换）
- [x] 护眼模式仅白天生效，整个 App 跟着变
- [x] 阅读界面左滑返回书架（UIKit interactivePopGestureRecognizer）

## 项目架构
```
TxtReader/
├── TxtReaderApp.swift
├── Models/
│   ├── Book.swift              # 书籍 + BookStorage（带内存缓存）
│   ├── Chapter.swift           # 章节 + ChapterParser
│   ├── ReadingSession.swift    # 阅读记录
│   └── ReadingSettings.swift   # 设置（UserDefaults 持久化）
├── Views/
│   ├── MainTabView.swift       # Tab 导航 + 全局主题
│   ├── Bookshelf/BookshelfView.swift
│   ├── Reading/
│   │   ├── ReadingView.swift   # 阅读（连续滚动+沉浸+计时+左滑返回）
│   │   └── ChapterListView.swift
│   ├── Stats/StatsView.swift
│   └── Settings/SettingsView.swift
└── Services/ContentCache.swift # 章节预加载
```

## 主题系统
- 白天 + 标准：白色背景 + 黑色文字
- 白天 + 护眼：淡黄背景 + 深棕文字（整个 App）
- 夜间：跟随系统深色模式，自动适配

## 待继续内容
- [ ] 搜索功能 / 书签功能
- [ ] App 图标

## 最后更新
- 时间：2026-03-18
- 摘要：夜间模式改为跟随系统；护眼模式仅白天生效且整个App跟着变；阅读界面支持左滑返回书架
