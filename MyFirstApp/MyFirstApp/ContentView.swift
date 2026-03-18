// ContentView.swift
// 这是 App 的"主页面"，用户打开 App 第一眼看到的东西

import SwiftUI

struct ContentView: View {

    // @State 是一个"魔法标记"，告诉 SwiftUI：这个值会变化，变了要刷新界面
    // 想象成一个可以自动更新黑板的粉笔
    @State private var tapCount = 0

    // @State 控制名字输入框的文字
    @State private var userName = ""

    // 控制是否显示欢迎弹窗
    @State private var showWelcome = false

    // body 定义了界面长什么样
    var body: some View {
        // NavigationStack 让页面有一个顶部标题栏，还能跳转到其他页面
        NavigationStack {
            // VStack 把东西从上到下排列，就像堆积木
            VStack(spacing: 24) {

                // MARK: - 欢迎区域
                welcomeSection

                // MARK: - 输入名字
                nameInputSection

                // MARK: - 点击计数器
                counterSection

                // MARK: - 导航到更多页面
                navigationSection

                Spacer() // Spacer 像弹簧，把上面的内容推到顶部
            }
            .padding() // 给四周加一点空白，不让内容贴着屏幕边缘
            .navigationTitle("我的第一个 App") // 设置页面标题
        }
        // alert 是弹窗，showWelcome 为 true 时弹出
        .alert("太棒了！🎉", isPresented: $showWelcome) {
            Button("好的！") { }
        } message: {
            Text("欢迎你，\(userName.isEmpty ? "同学" : userName)！\n你已经成功运行了自己写的 App！")
        }
    }

    // MARK: - 子视图（把大视图拆成小块，更容易看懂）

    /// 欢迎区域：显示 App 图标和标题
    private var welcomeSection: some View {
        VStack(spacing: 12) {
            // SF Symbols 是苹果提供的免费图标库
            Image(systemName: "swift")
                .font(.system(size: 60))
                .foregroundStyle(.orange)

            Text("Hello, iOS!")
                .font(.largeTitle)      // 超大字体
                .fontWeight(.bold)      // 加粗
        }
        .padding(.top, 20)
    }

    /// 名字输入区域
    private var nameInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("你叫什么名字？")
                .font(.headline) // 小标题字体

            // TextField 是输入框，placeholder 是灰色提示文字
            TextField("在这里输入你的名字...", text: $userName)
                .textFieldStyle(.roundedBorder) // 圆角边框样式
                .autocorrectionDisabled()        // 关闭自动纠错

            // 只有输入了名字才显示问候
            if !userName.isEmpty {
                Text("你好，\(userName)！👋")
                    .font(.title2)
                    .foregroundStyle(.blue)
                    .transition(.scale) // 出现时的动画效果
            }
        }
        .padding(.horizontal)
        .animation(.spring(), value: userName) // 名字变化时播放弹簧动画
    }

    /// 点击计数器区域
    private var counterSection: some View {
        VStack(spacing: 16) {
            // 显示当前点击次数
            Text("你点击了 \(tapCount) 次")
                .font(.title2)
                .contentTransition(.numericText()) // 数字变化时有过渡动画

            HStack(spacing: 20) {
                // 减少按钮
                Button {
                    if tapCount > 0 { tapCount -= 1 } // 不能减到负数
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title)
                        .foregroundStyle(.red)
                }

                // 增加按钮
                Button {
                    tapCount += 1
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                        .foregroundStyle(.green)
                }

                // 重置按钮
                Button {
                    tapCount = 0
                } label: {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.title)
                        .foregroundStyle(.gray)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial) // 毛玻璃效果背景
        )
    }

    /// 导航区域：跳转到其他学习页面
    private var navigationSection: some View {
        VStack(spacing: 12) {
            // NavigationLink 点击后跳转到新页面
            NavigationLink {
                ColorPlaygroundView() // 跳转到颜色游乐场
            } label: {
                Label("颜色游乐场 🎨", systemImage: "paintpalette")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.blue.gradient)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // 欢迎弹窗按钮
            Button {
                showWelcome = true
            } label: {
                Label("点我看欢迎消息", systemImage: "hand.wave")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange.gradient)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal)
    }
}

// MARK: - 预览（在 Xcode 右侧实时看到界面效果）
#Preview {
    ContentView()
}
