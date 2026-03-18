// MyFirstAppApp.swift
// 这是 App 的"入口"，就像一本书的封面
// 系统从这里开始运行你的 App

import SwiftUI  // 导入 SwiftUI 框架，它是我们搭建界面的工具箱

// @main 告诉系统："从这里开始！"
@main
struct MyFirstAppApp: App {

    // body 是 App 的"内容"，告诉系统要显示什么
    var body: some Scene {
        WindowGroup {
            // ContentView 就是用户打开 App 看到的第一个画面
            ContentView()
        }
    }
}
