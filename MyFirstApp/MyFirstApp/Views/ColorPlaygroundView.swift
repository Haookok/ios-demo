// ColorPlaygroundView.swift
// 颜色游乐场 —— 用滑块调色，学习 SwiftUI 的交互组件

import SwiftUI

struct ColorPlaygroundView: View {

    // 三个滑块的值，分别控制红、绿、蓝三种颜色的比例
    // 就像调颜料一样：红+绿=黄，红+蓝=紫，三种混在一起=白
    @State private var red: Double = 0.5
    @State private var green: Double = 0.3
    @State private var blue: Double = 0.8

    // 把三个值合成一个颜色
    private var currentColor: Color {
        Color(red: red, green: green, blue: blue)
    }

    var body: some View {
        VStack(spacing: 24) {

            // MARK: - 颜色预览圆形
            Circle()
                .fill(currentColor)
                .frame(width: 150, height: 150)
                .shadow(color: currentColor.opacity(0.6), radius: 20)
                .overlay(
                    Circle().stroke(.white, lineWidth: 4)
                )
                .animation(.easeInOut, value: red)
                .animation(.easeInOut, value: green)
                .animation(.easeInOut, value: blue)

            // 显示当前颜色的数值
            Text("R:\(Int(red*255)) G:\(Int(green*255)) B:\(Int(blue*255))")
                .font(.system(.body, design: .monospaced)) // 等宽字体，看着整齐
                .foregroundStyle(.secondary)

            // MARK: - 颜色滑块
            VStack(spacing: 16) {
                colorSlider(label: "红色", value: $red, color: .red)
                colorSlider(label: "绿色", value: $green, color: .green)
                colorSlider(label: "蓝色", value: $blue, color: .blue)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
            )

            // MARK: - 随机颜色按钮
            Button {
                // withAnimation 让变化有动画效果
                withAnimation(.spring()) {
                    red = Double.random(in: 0...1)
                    green = Double.random(in: 0...1)
                    blue = Double.random(in: 0...1)
                }
            } label: {
                Label("随机颜色 🎲", systemImage: "dice")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(currentColor.gradient)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Spacer()
        }
        .padding()
        .navigationTitle("颜色游乐场")
    }

    /// 创建一个颜色滑块（这是一个自定义的小组件）
    /// - Parameters:
    ///   - label: 滑块前面显示的文字
    ///   - value: 绑定到哪个 @State 变量
    ///   - color: 滑块的颜色
    private func colorSlider(
        label: String,
        value: Binding<Double>,
        color: Color
    ) -> some View {
        HStack {
            Text(label)
                .frame(width: 40)
                .foregroundStyle(color)
                .fontWeight(.medium)

            // Slider 是滑块组件，范围 0 到 1
            Slider(value: value, in: 0...1)
                .tint(color) // 设置滑块颜色

            // 显示百分比数值
            Text("\(Int(value.wrappedValue * 100))%")
                .frame(width: 45)
                .font(.system(.caption, design: .monospaced))
        }
    }
}

#Preview {
    NavigationStack {
        ColorPlaygroundView()
    }
}
