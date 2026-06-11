//
//  WanderWheelPicker.swift
//  SeaMemories
//
//  Apple Clock-style wheel — selected item centered and larger, neighbors faded.
//

import SwiftUI

struct WanderWheelPicker: View {
    let items: [String]
    @Binding var selectedIndex: Int

    private let rowHeight: CGFloat = 44
    private let visibleRows = 5

    var body: some View {
        GeometryReader { proxy in
            let centerY = proxy.size.height / 2

            ScrollViewReader { scrollProxy in
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(AppColors.whiteInk.opacity(0.08))
                        .frame(height: rowHeight)
                        .padding(.horizontal, 8)

                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            Color.clear.frame(height: centerY - rowHeight / 2)

                            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                                wheelRow(item: item, index: index)
                                    .id(index)
                            }

                            Color.clear.frame(height: centerY - rowHeight / 2)
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollPosition(id: scrollIndexBinding, anchor: .center)
                }
                .onAppear {
                    scrollToSelectedIndex(using: scrollProxy, animated: false)
                    // LazyVStack may not have laid out the target row on the first pass.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        scrollToSelectedIndex(using: scrollProxy, animated: false)
                    }
                }
                .onChange(of: selectedIndex) { oldIndex, newIndex in
                    guard oldIndex != newIndex else { return }
                    scrollToSelectedIndex(using: scrollProxy, animated: true)
                }
            }
        }
        .frame(height: rowHeight * CGFloat(visibleRows))
        .accessibilityElement(children: .contain)
    }

    private var scrollIndexBinding: Binding<Int?> {
        Binding(
            get: { selectedIndex },
            set: { newValue in
                guard let newValue, newValue != selectedIndex else { return }
                selectedIndex = newValue
                AppHaptics.soft()
            }
        )
    }

    private func scrollToSelectedIndex(using scrollProxy: ScrollViewProxy, animated: Bool) {
        guard items.indices.contains(selectedIndex) else { return }
        let action = {
            scrollProxy.scrollTo(selectedIndex, anchor: .center)
        }
        if animated {
            withAnimation(AppMotion.standardSpring, action)
        } else {
            DispatchQueue.main.async(execute: action)
        }
    }

    private func wheelRow(item: String, index: Int) -> some View {
        let distance = abs(index - selectedIndex)
        let scale = max(0.82, 1.12 - CGFloat(distance) * 0.12)
        let opacity = max(0.28, 1.0 - CGFloat(distance) * 0.22)

        return Text(displayText(for: item))
            .font(index == selectedIndex ? AppFonts.noteTitle : AppFonts.body)
            .foregroundStyle(AppColors.whiteInk.opacity(opacity))
            .scaleEffect(scale)
            .frame(height: rowHeight)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                AppHaptics.soft()
                withAnimation(AppMotion.standardSpring) {
                    selectedIndex = index
                }
            }
            .accessibilityAddTraits(index == selectedIndex ? .isSelected : [])
    }

    private func displayText(for item: String) -> String {
        if WanderCatalog.emotions.contains(item) {
            return item.capitalized
        }
        return item
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var index = WanderCatalog.emotions.firstIndex(of: WanderCatalog.defaultEmotion) ?? 1
        var body: some View {
            ZStack {
                AppColors.seaBlue.ignoresSafeArea()
                WanderWheelPicker(items: WanderCatalog.emotions, selectedIndex: $index)
                    .padding(.horizontal, 32)
            }
        }
    }
    return PreviewWrapper()
}
