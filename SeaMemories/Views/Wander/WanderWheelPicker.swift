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

            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(AppColors.whiteInk.opacity(0.08))
                    .frame(height: rowHeight)
                    .padding(.horizontal, 8)

                ScrollViewReader { scrollProxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            Color.clear.frame(height: centerY - rowHeight / 2)

                            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                                wheelRow(item: item, index: index, centerY: centerY)
                                    .id(index)
                            }

                            Color.clear.frame(height: centerY - rowHeight / 2)
                        }
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .onChange(of: selectedIndex) { _, newIndex in
                        withAnimation(AppMotion.quickEase) {
                            scrollProxy.scrollTo(newIndex, anchor: .center)
                        }
                    }
                    .onAppear {
                        scrollProxy.scrollTo(selectedIndex, anchor: .center)
                    }
                }
            }
        }
        .frame(height: rowHeight * CGFloat(visibleRows))
        .accessibilityElement(children: .contain)
    }

    private func wheelRow(item: String, index: Int, centerY: CGFloat) -> some View {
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
        @State private var index = 4
        var body: some View {
            ZStack {
                AppColors.seaBlue.ignoresSafeArea()
                WanderWheelPicker(items: WanderCatalog.years, selectedIndex: $index)
                    .padding(.horizontal, 32)
            }
        }
    }
    return PreviewWrapper()
}
