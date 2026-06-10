//
//  WanderToggleCarousel.swift
//  SeaMemories
//
//  Vertical slider of wander toggle illustrations — label shows only when centered.
//

import SwiftUI

private struct WanderSliderViewportCenterKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct WanderToggleCarousel: View {
    @Binding var selectedIndex: Int
    let onSelect: (WanderToggle) -> Void

    @State private var viewportCenterY: CGFloat = 0

    private let items = WanderToggle.allCases

    private enum Metrics {
        static let motifHeight: CGFloat = 84
        static let labelSpacing: CGFloat = 18
        static let labelLineHeight: CGFloat = 16
        static let rowSpacing: CGFloat = 44
        static let itemRowHeight: CGFloat = motifHeight + labelSpacing + labelLineHeight + rowSpacing
        static let visibleRows: CGFloat = 3
        static let pickerWidth: CGFloat = 152
        static let focusedScale: CGFloat = 1.14
    }

    var body: some View {
        GeometryReader { proxy in
            let centerY = proxy.size.height / 2

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    Color.clear.frame(height: centerY - Metrics.itemRowHeight / 2)

                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        sliderItem(for: item, index: index)
                            .id(index)
                    }

                    Color.clear.frame(height: centerY - Metrics.itemRowHeight / 2)
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: scrollIndexBinding, anchor: .center)
            .background {
                GeometryReader { viewportProxy in
                    Color.clear.preference(
                        key: WanderSliderViewportCenterKey.self,
                        value: viewportProxy.frame(in: .global).midY
                    )
                }
            }
        }
        .frame(width: Metrics.pickerWidth, height: Metrics.itemRowHeight * Metrics.visibleRows)
        .frame(maxWidth: .infinity)
        .onPreferenceChange(WanderSliderViewportCenterKey.self) { viewportCenterY = $0 }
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

    private func sliderItem(for item: WanderToggle, index: Int) -> some View {
        let isFocused = index == selectedIndex

        return VStack(spacing: Metrics.labelSpacing) {
            Image(item.imageName)
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(height: Metrics.motifHeight)
                .foregroundStyle(AppColors.whiteInk)
                .visualEffect { content, geometryProxy in
                    let presentation = motifPresentation(
                        geometryProxy: geometryProxy,
                        isFocused: isFocused
                    )
                    return content
                        .opacity(presentation.opacity)
                        .scaleEffect(presentation.scale)
                }
                .accessibilityHidden(true)

            Text(item.label)
                .font(AppFonts.bodyEmphasis)
                .foregroundStyle(AppColors.whiteInk)
                .tracking(0.3)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .frame(height: Metrics.labelLineHeight)
                .opacity(isFocused ? 1 : 0)
        }
        .frame(width: Metrics.pickerWidth, height: Metrics.itemRowHeight, alignment: .top)
        .contentShape(Rectangle())
        .onTapGesture {
            AppHaptics.light()
            withAnimation(AppMotion.standardSpring) {
                selectedIndex = index
            }
            onSelect(item)
        }
        .accessibilityLabel("Wander by \(item.label)")
        .accessibilityAddTraits(isFocused ? .isSelected : [])
        .animation(AppMotion.quickEase, value: isFocused)
    }

    private func motifPresentation(
        geometryProxy: GeometryProxy,
        isFocused: Bool
    ) -> (opacity: Double, scale: CGFloat) {
        let rowMidY = geometryProxy.frame(in: .global).midY
        let distance = abs(rowMidY - viewportCenterY)
        let progress = min(distance / (Metrics.itemRowHeight * 0.85), 1)

        if isFocused || progress < 0.08 {
            return (1.0, Metrics.focusedScale)
        }

        return (
            1.0 - Double(progress) * 0.74,
            Metrics.focusedScale - progress * (Metrics.focusedScale - 0.76)
        )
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
