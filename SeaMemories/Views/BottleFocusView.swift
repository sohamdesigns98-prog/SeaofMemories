//
//  BottleFocusView.swift
//  SeaMemories
//
//  Focused bottle with a line-art halo. Pull down on the bottle to open the note.
//

import SwiftUI

enum BottleFocusPresentation {
    /// Pull down to open; full chrome.
    case interactive
    /// Sea long-press ritual: grow bottle, halo, auto-open note.
    case seaRitual
}

struct BottleFocusView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @GestureState private var pullTranslation: CGFloat = 0

    var presentation: BottleFocusPresentation = .interactive
    /// When presented as a sea overlay, dismiss without resetting navigation stack.
    var onDismiss: (() -> Void)? = nil

    @State private var hasAppeared: Bool = false
    @State private var focusGrow: CGFloat = 0.94
    @State private var openTilt: Double = 0
    @State private var isOpening: Bool = false
    @State private var ritualStarted: Bool = false

    private enum Metrics {
        static let bottleWidth: CGFloat = 200
        static let bottleHeight: CGFloat = 400
        static let seaRitualGrow: CGFloat = 1.06
        static let openThreshold: CGFloat = 96
        static let maxPull: CGFloat = 130
    }

    private var isSeaRitual: Bool { presentation == .seaRitual }

    var body: some View {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()

            if let bottle = appState.selectedBottle {
                bottleStage(for: bottle)
            }

            if !isSeaRitual {
                VStack {
                    topBar
                    Spacer()
                    if !isOpening {
                        pullHint
                    }
                }
            }
        }
        .onAppear {
            hasAppeared = true
            if isSeaRitual {
                beginSeaRitual()
            }
        }
    }

    // MARK: - Bottle stage

    private func bottleStage(for bottle: Bottle) -> some View {
        let progress = min(1, pullTranslation / Metrics.openThreshold)
        let baseLineGlow = isSeaRitual ? 1.12 : (1.05 + progress * 0.45)
        let phase = Double(bottle.id.uuid.0) / 255.0

        return Group {
            if reduceMotion {
                bottleStageContent(
                    bottle: bottle,
                    swim: .init(x: 0, y: 0, rotation: 0),
                    lineGlowIntensity: baseLineGlow
                )
            } else {
                TimelineView(.animation(minimumInterval: 1 / 30)) { timeline in
                    let time = timeline.date.timeIntervalSinceReferenceDate
                    let swim = idleSwim(phase: phase, at: time)
                    let pulse = BottleHaloPulse.multiplier(at: time, phase: phase)
                    bottleStageContent(
                        bottle: bottle,
                        swim: swim,
                        lineGlowIntensity: baseLineGlow * pulse
                    )
                }
            }
        }
        .scaleEffect(isSeaRitual ? focusGrow : (hasAppeared ? 1 : 0.85))
        .opacity(hasAppeared ? 1 : 0)
        .animation(AppMotion.standardSpring, value: hasAppeared)
        .animation(AppMotion.bottleOpen, value: focusGrow)
        .animation(reduceMotion ? nil : AppMotion.standardSpring, value: openTilt)
        .animation(.easeOut(duration: 0.12), value: pullTranslation)
    }

    @ViewBuilder
    private func bottleStageContent(
        bottle: Bottle,
        swim: OceanSwimMotion.Sample,
        lineGlowIntensity: CGFloat
    ) -> some View {
        let bottleView = BottleAssetView(assetName: bottle.assetName, tint: AppColors.whiteInk)
            .frame(width: Metrics.bottleWidth, height: Metrics.bottleHeight)
            .bottleLineArtGlow(intensity: lineGlowIntensity)
            .rotationEffect(.degrees(bottle.rotation * 0.4 + openTilt + swim.rotation))
            .offset(x: swim.x, y: bottleVerticalOffset + swim.y)
            .contentShape(Rectangle())
            .accessibilityLabel("Bottle: \(bottle.title)")
            .accessibilityHint(isSeaRitual ? "Opening note" : "Pull down to open the note")
            .accessibilityAddTraits(.isImage)
            .accessibilityAction(named: "Open note") {
                completeOpen()
            }

        if isSeaRitual {
            bottleView
        } else {
            bottleView.gesture(pullGesture)
        }
    }

    private func idleSwim(phase: Double, at time: TimeInterval) -> OceanSwimMotion.Sample {
        guard !isOpening, pullTranslation <= 0 else {
            return .init(x: 0, y: 0, rotation: 0)
        }
        return OceanSwimMotion.sample(
            at: time,
            phase: phase,
            verticalScale: 1.15,
            horizontalScale: 0.55,
            rotationScale: 0.7
        )
    }

    private var bottleVerticalOffset: CGFloat {
        if isOpening { return 20 }
        if pullTranslation > 0 { return 10 + pullTranslation }
        return 0
    }

    private var pullGesture: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($pullTranslation) { value, state, _ in
                guard !isOpening else { return }
                state = min(max(0, value.translation.height), Metrics.maxPull)
            }
            .onEnded { value in
                guard !isOpening else { return }
                if value.translation.height >= Metrics.openThreshold {
                    completeOpen()
                }
            }
    }

    private var pullHint: some View {
        let progress = min(1, pullTranslation / Metrics.openThreshold)
        return Text("Pull to open")
            .font(AppFonts.body)
            .tracking(0.3)
            .foregroundStyle(AppColors.whiteInk.opacity(0.85 - progress * 0.25))
            .padding(.bottom, 32)
            .accessibilityHidden(true)
    }

    // MARK: - Chrome

    private var topBar: some View {
        HStack {
            Button(action: handleBack) {
                Text("← Back to sea")
                    .font(AppFonts.body)
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.vertical, 8)
                    .padding(.horizontal, 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to sea")

            Spacer()

            Button(action: handleOpenShore) {
                HStack(spacing: 4) {
                    Text("Tidepool")
                    Text("→")
                }
                .font(AppFonts.body)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open tidepool")
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
        .padding(.top, 8)
    }

    // MARK: - Actions

    private func handleBack() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            if let onDismiss {
                onDismiss()
            } else {
                appState.goHome()
            }
        }
    }

    private func handleOpenShore() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.openShore()
        }
    }

    private func beginSeaRitual() {
        guard !ritualStarted else { return }
        ritualStarted = true

        withAnimation(AppMotion.bottleOpen) {
            focusGrow = Metrics.seaRitualGrow
        }

        guard !reduceMotion else {
            completeOpen()
            return
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(520))
            completeOpen()
        }
    }

    private func completeOpen() {
        guard !isOpening else { return }
        isOpening = true
        appState.beginOpeningNote()

        if reduceMotion {
            AppHaptics.success()
            appState.openNoteFromFocus()
            return
        }

        withAnimation(.easeInOut(duration: 0.35)) {
            openTilt = 18
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 280_000_000)
            AppHaptics.success()
            try? await Task.sleep(nanoseconds: 220_000_000)
            withAnimation(AppMotion.standardSpring) {
                appState.openNoteFromFocus()
            }
        }
    }
}

#Preview {
    let state = AppState()
    state.selectedBottle = Bottle.previewSamples.first
    state.setScreenStackForTesting([.home, .bottleFocus])
    return BottleFocusView()
        .environment(state)
}
