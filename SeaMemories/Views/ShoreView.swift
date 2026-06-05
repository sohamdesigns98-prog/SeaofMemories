//
//  ShoreView.swift
//  SeaMemories
//
//  Notes that washed up for you and stayed. Same blue visual language
//  as the home sea, but only saved bottles.
//

import SwiftUI

struct ShoreView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()

            if appState.savedBottles.isEmpty {
                emptyState
            } else {
                savedScatter
            }

            VStack(spacing: 0) {
                topBar
                Spacer()
                InkButton(title: "Back to sea") {
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        appState.goHome()
                    }
                }
                .padding(.bottom, 32)
            }
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        ZStack {
            VStack(spacing: 4) {
                Text("Shore")
                    .font(AppFonts.logo)
                    .foregroundStyle(AppColors.whiteInk)
                Text("Notes that washed up for you.")
                    .font(AppFonts.caption)
                    .tracking(0.3)
                    .foregroundStyle(AppColors.whiteInk.opacity(0.6))
                if !appState.savedBottles.isEmpty {
                    Text("\(appState.savedBottles.count) kept")
                        .font(AppFonts.caption)
                        .tracking(0.4)
                        .foregroundStyle(AppColors.whiteInk.opacity(0.45))
                }
            }
            .accessibilityElement(children: .combine)

            HStack {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.whiteInk.opacity(0.75),
                    action: {
                        AppHaptics.light()
                        withAnimation(AppMotion.standardSpring) {
                            appState.goBack()
                        }
                    }
                )
                Spacer()
            }
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
        .padding(.top, 28)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 10) {
            Text("No bottles kept yet.")
                .font(AppFonts.bodyEmphasis)
                .foregroundStyle(AppColors.whiteInk.opacity(0.85))
            Text("When something stays with you, keep it here.")
                .font(AppFonts.caption)
                .tracking(0.4)
                .foregroundStyle(AppColors.whiteInk.opacity(0.55))
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Saved scatter

    private var savedScatter: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(Array(appState.savedBottles.enumerated()), id: \.element.id) { index, bottle in
                    FloatingBottleView(
                        bottle: bottle,
                        position: position(for: index, in: proxy.size),
                        phase: Double(index) / Double(max(appState.savedBottles.count, 1)),
                        onSelect: { handleTap(on: bottle) },
                        onHoldBegan: {},
                        onHoldProgress: { _ in },
                        onHoldEnded: {},
                        onOpen: { handleTap(on: bottle) }
                    )
                }
            }
        }
    }

    private func position(for index: Int, in size: CGSize) -> CGPoint {
        let columns = 3
        let col = index % columns
        let row = index / columns
        let xJitter = CGFloat((index * 7) % 5) * 0.012
        let yJitter = CGFloat((index * 11) % 5) * 0.012
        let x = 0.20 + CGFloat(col) * 0.30 + xJitter
        let y = 0.32 + CGFloat(row) * 0.20 + yJitter
        return CGPoint(x: x * size.width, y: y * size.height)
    }

    // MARK: - Actions

    private func handleTap(on bottle: Bottle) {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.openNoteFromShore(bottle)
        }
    }
}

#Preview("With saved bottles") {
    let state = AppState()
    state.savedBottles = Array(Bottle.previewSamples.prefix(3))
    state.setScreenStackForTesting([.home, .bottleFocus, .shore])
    return ShoreView()
        .environment(state)
}

#Preview("Empty shore") {
    let state = AppState()
    state.setScreenStackForTesting([.home, .bottleFocus, .shore])
    return ShoreView()
        .environment(state)
}
