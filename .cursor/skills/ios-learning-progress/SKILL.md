---
name: ios-learning-progress
description: 追踪和管理 iOS 开发学习进度。读取和更新 PROGRESS.md，同步多个 agent 之间的教学状态。当开始新的教学对话、完成课时、或需要回顾进度时使用此 skill。
---

# iOS 学习进度管理

## 开始教学前

1. 读取项目根目录的 `PROGRESS.md`
2. 读取 `LEARNING-PATH.md` 确认学习路线
3. 确定当前阶段和课时
4. 用 1-2 句话向学生回顾上次内容

## 完成教学后

更新 `PROGRESS.md`，必须包含：

```markdown
## 当前状态
- 阶段：[当前阶段名称]
- 课时：[课时编号和标题]
- 状态：进行中 | 已完成

## 已完成内容
- [x] 按时间顺序列出已完成的课时

## 待继续内容
- [ ] 下一个要学习的内容

## 困难记录
- 记录学生遇到的理解困难

## 最后更新
- 时间：[ISO 格式时间]
- 摘要：[一句话总结本次教学内容]
```

## 进度冲突处理

如果发现 `PROGRESS.md` 中的进度与实际代码文件不一致：
1. 以实际代码文件为准
2. 检查 `Lessons/` 目录下已有的练习文件
3. 更新 `PROGRESS.md` 使其与实际状态一致
4. 通知学生差异并确认

## 课时文件命名

```
Lessons/
├── Stage1-Basics/
│   ├── 01-HelloWorld.playground/
│   ├── 02-Variables.playground/
│   └── 03-Functions.playground/
├── Stage2-SwiftUI/
│   ├── 01-FirstView.swift
│   └── 02-LayoutBasics.swift
└── Stage3-App/
    └── MyFirstApp/
```
