//
//  SeaWanderToggleBar.swift
//  SeaMemories
//
//  Compact segmented wander toggle — small Time / Places / Emotion icons.
//

import SwiftUI

struct SeaWanderToggleBar: View {
    let selection: WanderSelection?
    let onSelect: (WanderToggle) -> Void

    @Namespace private var segmentNamespace

    private let items = WanderToggle.allCases

    /// Height of the toggle track (exclude safe area).
    static let trackHeight: CGFloat = Metrics.trackHeight

    private enum Metrics {
        static let trackHeight: CGFloat = 40
        static let trackCornerRadius: CGFloat = 8
        static let segmentCornerRadius: CGFloat = 6
        static let segmentWidth: CGFloat = 44
        static let segmentSpacing: CGFloat = 2
        static let iconHeight: CGFloat = 22
        static let innerPadding: CGFloat = 3

        static func barWidth(segmentCount: Int) -> CGFloat {
            CGFloat(segmentCount) * segmentWidth
                + CGFloat(max(segmentCount - 1, 0)) * segmentSpacing
                + 2 * innerPadding
        }
    }

    var body: some View {
        HStack(spacing: Metrics.segmentSpacing) {
            ForEach(items) { item in
                toggleSegment(for: item, isSelected: selection?.mode == item.mode)
            }
        }
        .padding(Metrics.innerPadding)
        .background(
            RoundedRectangle(cornerRadius: Metrics.trackCornerRadius, style: .continuous)
                .fill(AppColors.whiteInk.opacity(0.14))
        )
        .frame(width: Metrics.barWidth(segmentCount: items.count), height: Metrics.trackHeight)
    }

    private func toggleSegment(for item: WanderToggle, isSelected: Bool) -> some View {
        Button {
            onSelect(item)
        } label: {
            Image(item.imageName)
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(height: Metrics.iconHeight)
                .foregroundStyle(isSelected ? AppColors.inkBlue : AppColors.whiteInk.opacity(0.42))
                .frame(width: Metrics.segmentWidth)
                .frame(height: Metrics.trackHeight - Metrics.innerPadding * 2)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: Metrics.segmentCornerRadius, style: .continuous)
                            .fill(AppColors.whiteInk)
                            .matchedGeometryEffect(id: "segmentPill", in: segmentNamespace)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Wander by \(item.label)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var selection: WanderSelection? = .place(WanderCatalog.openSea)
        var body: some View {
            ZStack {
                AppColors.seaBlue.ignoresSafeArea()
                VStack {
                    SeaWanderToggleBar(selection: selection) { toggle in
                        selection = toggle.defaultSelection
                    }
                    .padding(.top, 48)
                    Spacer()
                }
            }
        }
    }
    return PreviewWrapper()
}
