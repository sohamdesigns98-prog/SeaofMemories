//
//  WanderToggleCarousel.swift
//  SeaMemories
//
//  Horizontal carousel of wander toggle illustrations with labels.
//

import SwiftUI

struct WanderToggleCarousel: View {
    @Binding var selectedIndex: Int
    let onSelect: (WanderToggle) -> Void

    private let items = WanderToggle.allCases

    private enum Metrics {
        static let illustrationHeight: CGFloat = 200
        static let labelSpacing: CGFloat = 14
    }

    var body: some View {
        VStack(spacing: 16) {
            TabView(selection: $selectedIndex) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    carouselPage(for: item)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: Metrics.illustrationHeight + 40)

            PageDots(count: items.count, currentIndex: selectedIndex)
        }
    }

    private func carouselPage(for item: WanderToggle) -> some View {
        Button {
            AppHaptics.light()
            onSelect(item)
        } label: {
            VStack(spacing: Metrics.labelSpacing) {
                Image(item.imageName)
                    .renderingMode(.template)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(height: Metrics.illustrationHeight)
                    .foregroundStyle(AppColors.whiteInk)
                    .accessibilityHidden(true)

                Text(item.label)
                    .font(AppFonts.bodyEmphasis)
                    .foregroundStyle(AppColors.whiteInk)
                    .tracking(0.3)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Wander by \(item.label)")
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var index = 0
        var body: some View {
            ZStack {
                AppColors.seaBlue.ignoresSafeArea()
                WanderToggleCarousel(selectedIndex: $index, onSelect: { _ in })
            }
        }
    }
    return PreviewWrapper()
}
