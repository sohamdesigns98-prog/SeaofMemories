//
//  BottleFocusView.swift
//  SeaMemories
//
//  Anticipation screen: selected bottle enlarged on the blue sea, with
//  Open Note and Drop a bottle actions. Opening a note tilts the bottle
//  and triggers a cork-pop haptic before the reading view appears.
//

import SwiftUI

struct BottleFocusView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bobUp: Bool = false
    @State private var hasAppeared: Bool = false
    @State private var openTilt: Double = 0
    @State private var isOpening: Bool = false

    var body: some View {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()

            if let bottle = appState.selectedBottle {
                bottleStage(for: bottle)
            }

            VStack {
                topBar
                Spacer()
                if !isOpening {
                    bottomActions
                }
            }
        }
        .onAppear { hasAppeared = true }
    }

    // MARK: - Bottle stage

    private func bottleStage(for bottle: Bottle) -> some View {
        BottleAssetView(assetName: bottle.assetName)
            .frame(width: 220, height: 440)
            .rotationEffect(.degrees(bottle.rotation * 0.4 + openTilt))
            .offset(y: bobUp && !isOpening ? -10 : (isOpening ? 20 : 10))
            .scaleEffect(hasAppeared ? 1 : 0.85)
            .opacity(hasAppeared ? 1 : 0)
            .accessibilityLabel("Bottle: \(bottle.title)")
            .accessibilityAddTraits(.isImage)
            .onAppear(perform: startBobbing)
            .animation(AppMotion.standardSpring, value: hasAppeared)
            .animation(reduceMotion ? nil : AppMotion.standardSpring, value: openTilt)
    }

    private func startBobbing() {
        guard !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
            bobUp = true
        }
    }

    // MARK: - Chrome

    private var topBar: some View {
        HStack {
            Button(action: handleBack) {
                Text("← back to sea")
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
                    Text("shore")
                    Text("→")
                }
                .font(AppFonts.body)
                .foregroundStyle(.white.opacity(0.85))
                .padding(.vertical, 8)
                .padding(.horizontal, 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open shore")
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
        .padding(.top, 8)
    }

    private var bottomActions: some View {
        VStack(spacing: 10) {
            InkButton(title: "Open Note", action: handleOpenNote)
            InkButton(title: "Drop a bottle", action: handleDropBottle)
        }
        .padding(.bottom, 24)
    }

    // MARK: - Actions

    private func handleBack() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.goHome()
        }
    }

    private func handleOpenShore() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.openShore()
        }
    }

    private func handleOpenNote() {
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

    private func handleDropBottle() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.openWriteBottle()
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
