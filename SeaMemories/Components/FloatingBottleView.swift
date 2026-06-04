//
//  FloatingBottleView.swift
//  SeaMemories
//
//  A bottle drifting in the sea. Press to wiggle with haptic feedback.
//

import SwiftUI

struct FloatingBottleView: View {
    let bottle: Bottle
    /// Absolute center position within the parent container.
    let position: CGPoint
    /// 0...1 phase used to vary swim timing across bottles.
    let phase: Double
    let onTap: () -> Void

    private let baseWidth: CGFloat = 76
    private let baseHeight: CGFloat = 162

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var wiggleRotation: Double = 0
    @State private var isTouching = false

    var body: some View {
        Group {
            if reduceMotion {
                bottleVisual(swim: .init(x: 0, y: 0, rotation: 0))
            } else {
                TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
                    let swim = OceanSwimMotion.sample(
                        at: timeline.date.timeIntervalSinceReferenceDate,
                        phase: phase,
                        verticalScale: 0.85,
                        horizontalScale: 0.9,
                        rotationScale: 0.85
                    )
                    bottleVisual(swim: isTouching ? .init(x: 0, y: 0, rotation: 0) : swim)
                }
            }
        }
        .position(position)
    }

    @ViewBuilder
    private func bottleVisual(swim: OceanSwimMotion.Sample) -> some View {
        BottleAssetView(assetName: bottle.assetName)
            .frame(
                width: baseWidth * bottle.scale,
                height: baseHeight * bottle.scale
            )
            .rotationEffect(.degrees(bottle.rotation + wiggleRotation + swim.rotation))
            .offset(x: swim.x, y: swim.y)
            .contentShape(Rectangle())
            .onLongPressGesture(
                minimumDuration: 0,
                maximumDistance: 28,
                pressing: { pressing in
                    if pressing {
                        beginTouch()
                    } else {
                        isTouching = false
                    }
                },
                perform: {
                    onTap()
                }
            )
            .accessibilityLabel("Bottle note: \(bottle.title)")
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Press to select")
    }

    private func beginTouch() {
        guard !isTouching else { return }
        isTouching = true
        AppHaptics.bottleTap()
        playWiggle()
    }

    private func playWiggle() {
        guard !reduceMotion else { return }

        withAnimation(.easeInOut(duration: 0.07)) {
            wiggleRotation = 11
        }
        withAnimation(.easeInOut(duration: 0.09).delay(0.07)) {
            wiggleRotation = -9
        }
        withAnimation(.easeInOut(duration: 0.08).delay(0.16)) {
            wiggleRotation = 7
        }
        withAnimation(.easeInOut(duration: 0.1).delay(0.24)) {
            wiggleRotation = -4
        }
        withAnimation(.easeInOut(duration: 0.12).delay(0.34)) {
            wiggleRotation = 0
        }
    }
}

#Preview {
    GeometryReader { proxy in
        let samples = Bottle.previewSamples
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()
            ForEach(Array(samples.enumerated()), id: \.element.id) { index, bottle in
                FloatingBottleView(
                    bottle: bottle,
                    position: CGPoint(
                        x: proxy.size.width / 2 + bottle.x,
                        y: proxy.size.height / 2 + bottle.y
                    ),
                    phase: Double(bottle.id.uuid.0) / 255.0,
                    onTap: {}
                )
                .id(index)
            }
        }
    }
}
