---
name: swift-coding-standards
description: Swift 编码标准和最佳实践指南，面向 iOS 初学者。确保学习过程中编写的代码符合 Apple 官方风格指南和社区最佳实践。当编写、审查或修改 Swift 代码时使用此 skill。
---

# Swift 编码标准（初学者友好版）

## 命名约定

| 类型 | 规则 | 示例 |
|------|------|------|
| 类/结构体 | 大驼峰 | `UserProfile`, `ContentView` |
| 函数/变量 | 小驼峰 | `userName`, `fetchData()` |
| 常量 | 小驼峰 | `let maxRetryCount = 3` |
| 枚举值 | 小驼峰 | `case loading, success, failure` |
| 协议 | 大驼峰 + 描述性 | `Codable`, `ObservableObject` |

## SwiftUI 视图结构模板

```swift
import SwiftUI

struct MyView: View {
    // MARK: - 属性（State、Binding 等）
    @State private var title = ""

    // MARK: - 视图主体
    var body: some View {
        VStack {
            headerSection
            contentSection
        }
    }

    // MARK: - 子视图（拆分复杂视图）
    private var headerSection: some View {
        Text(title)
            .font(.title)
    }

    private var contentSection: some View {
        Text("内容区域")
    }
}

// MARK: - 预览
#Preview {
    MyView()
}
```

## 注释标准

初学者阶段要求为以下内容添加中文注释：
- 新学到的语法概念
- 自定义函数的用途和参数
- 复杂的逻辑判断
- SwiftUI 修饰符的作用

## 项目结构

使用 MVVM 架构组织代码：
- `Models/` - 数据结构定义
- `Views/` - SwiftUI 视图文件
- `ViewModels/` - 业务逻辑
- `Services/` - 网络请求、数据持久化等

## 常见反模式

```swift
// ❌ 强制解包（容易崩溃）
let name = optionalName!

// ✅ 安全解包
if let name = optionalName {
    print(name)
}

// ❌ 视图 body 过于臃肿
var body: some View {
    // 超过 30 行的视图代码...
}

// ✅ 拆分子视图
var body: some View {
    VStack {
        headerView
        contentView
        footerView
    }
}
```
