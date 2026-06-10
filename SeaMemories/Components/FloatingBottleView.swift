//
//  FloatingBottleView.swift
//  SeaMemories
//
//  A bottle drifting in the sea. Tap to select; long-press to open.
//

import SwiftUI

enum FloatingBottleMetrics {
    static let baseWidth: CGFloat = 62
    static let baseHeight: CGFloat = 132
    static let selectedScale: CGFloat = 1.08
    static let focusGrowScale: CGFloat = 1.14
}

private enum HoldHintMetrics {
    static let spacingBelowBottle: CGFloat = 12
    static let labelWidth: CGFloat = 96
}

struct FloatingBottleView: View {
    let bottle: Bottle
    /// Absolute center position within the parent container.
    let position: CGPoint
    /// 0...1 phase used to vary swim timing across bottles.
    let phase: Double
    var isSelected: Bool = false
    var isHolding: Bool = false
    var holdGlowIntensity: CGFloat = 0
    let onSelect: () -> Void
    let onHoldBegan: () -> Void
    let onHoldProgress: (CGFloat) -> Void
    let onHoldEnded: () -> Void
    let onOpen: () -> Void
    var longPressDuration: Double = 0.65

    private let baseWidth = FloatingBottleMetrics.baseWidth
    private let baseHeight = FloatingBottleMetrics.baseHeight

    private var frameWidth: CGFloat { baseWidth * bottle.scale }
    private var frameHeight: CGFloat { baseHeight * bottle.scale }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var wiggleRotation: Double = 0
    @State private var isPressing = false
    @State private var holdProgressTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            bottleMotionLayer

            holdToOpenHint
                .offset(y: frameHeight / 2 + holdHintOffsetY)
        }
        .position(position)
        .onDisappear {
            holdProgressTask?.cancel()
        }
    }

    @ViewBuilder
    private var bottleMotionLayer: some View {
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
                bottleVisual(swim: isPressing ? .init(x: 0, y: 0, rotation: 0) : swim)
            }
        }
    }

    private var holdHintOffsetY: CGFloat {
        HoldHintMetrics.spacingBelowBottle + AppFonts.captionLineHeight / 2
    }

    @ViewBuilder
    private func bottleVisual(swim: OceanSwimMotion.Sample) -> some View {
        BottleAssetView(assetName: bottle.assetName)
            .frame(width: frameWidth, height: frameHeight)
            .scaleEffect(x: bottle.isFlipped ? -1 : 1, y: 1)
            .bottleLineArtGlow(intensity: holdGlowIntensity)
            .rotationEffect(.degrees(bottle.rotation + wiggleRotation + swim.rotation))
            .offset(x: swim.x, y: swim.y)
            .contentShape(Rectangle())
            .onTapGesture {
                if !isSelected {
                    onSelect()
                }
            }
            .onLongPressGesture(
                minimumDuration: longPressDuration,
                maximumDistance: 28,
                pressing: { pressing in
                    if pressing {
                        beginPress()
                    } else {
                        endPress(cancelled: true)
                    }
                },
                perform: {
                    endPress(cancelled: false)
                    onOpen()
                }
            )
            .accessibilityLabel("Bottle note: \(bottle.title)")
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(isSelected ? "Long press to open" : "Tap to select")
    }

    private var holdToOpenHint: some View {
        Text("hold to open")
            .font(AppFonts.caption)
            .foregroundStyle(AppColors.whiteInk.opacity(0.65))
            .tracking(0.4)
            .multilineTextAlignment(.center)
            .frame(width: HoldHintMetrics.labelWidth)
            .opacity(showHoldToOpenHint ? 1 : 0)
            .animation(AppMotion.quickEase, value: showHoldToOpenHint)
            .allowsHitTesting(false)
            .accessibilityHidden(!showHoldToOpenHint)
    }

    private var showHoldToOpenHint: Bool {
        isSelected && !isHolding
    }

    private func beginPress() {
        guard !isPressing else { return }
        isPressing = true
        if !isSelected {
            onSelect()
        }
        onHoldBegan()
        AppHaptics.bottleTap()
        playWiggle()
        startHoldProgressTracking()
    }

    private func endPress(cancelled: Bool) {
        isPressing = false
        holdProgressTask?.cancel()
        holdProgressTask = nil
        if cancelled {
            onHoldEnded()
        }
    }

    private func startHoldProgressTracking() {
        holdProgressTask?.cancel()
        let duration = longPressDuration
        holdProgressTask = Task { @MainActor in
            let start = ContinuousClock.now
            while !Task.isCancelled {
                let elapsed = start.duration(to: .now)
                let seconds = Double(elapsed.components.seconds)
                    + Double(elapsed.components.attoseconds) / 1e18
                let progress = min(1, CGFloat(seconds / duration))
                onHoldProgress(progress)
                if progress >= 1 { break }
                try? await Task.sleep(for: .milliseconds(16))
            }
        }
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

private extension AppFonts {
    static let captionLineHeight: CGFloat = 12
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
                    isSelected: index == 0,
                    onSelect: {},
                    onHoldBegan: {},
                    onHoldProgress: { _ in },
                    onHoldEnded: {},
                    onOpen: {}
                )
                .id(index)
            }
        }
    }
}
