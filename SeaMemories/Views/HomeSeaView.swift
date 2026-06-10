//
//  HomeSeaView.swift
//  SeaMemories
//
//  Home screen shell: sea canvas, top chrome, add-bottle control below.
//

import SwiftUI

struct HomeSeaView: View {
    @Environment(AppState.self) private var appState

    private let chromeSpacing: CGFloat = 10

    @State private var isSeaFocused = false

    var body: some View {
        VStack(spacing: 0) {
            topChrome
                .opacity(isSeaFocused ? 0 : 1)
                .allowsHitTesting(!isSeaFocused)

            GeometryReader { proxy in
                let safeBottom = proxy.safeAreaInsets.bottom
                let bottomInset = max(safeBottom, 8) + chromeSpacing
                let bottomChromeHeight =
                    SeaAddBottleButton.diameter
                    + bottomInset
                    + chromeSpacing
                let seaHeight = max(proxy.size.height - bottomChromeHeight, 0)
                let seaSize = CGSize(width: proxy.size.width, height: seaHeight)

                VStack(spacing: chromeSpacing) {
                    SeaCanvasView(
                        seaSize: seaSize,
                        onFocusPhaseChange: { focused in
                            withAnimation(AppMotion.standardSpring) {
                                isSeaFocused = focused
                            }
                        }
                    )

                    SeaAddBottleButton {
                        handleAddBottle()
                    }
                    .padding(.bottom, bottomInset - chromeSpacing)
                    .opacity(isSeaFocused ? 0 : 1)
                    .allowsHitTesting(!isSeaFocused)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .animation(AppMotion.standardSpring, value: isSeaFocused)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    // MARK: - Top chrome

    private var topChrome: some View {
        AppTopBar {
            InkSeaNavButton(
                title: "wander",
                chevron: .leading,
                action: handleWanderBack
            )
            .accessibilityLabel("Back to how do you want to wander")
        } trailing: {
            InkSeaNavButton(
                title: "Tidepool",
                chevron: .trailing,
                action: handleOpenTidepool
            )
            .accessibilityLabel("Open tidepool")
        }
    }

    // MARK: - Actions

    private func handleAddBottle() {
        withAnimation(AppMotion.standardSpring) {
            appState.openWriteBottle()
        }
    }

    private func handleWanderBack() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.wanderAgain()
        }
    }

    private func handleOpenTidepool() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.openShore()
        }
    }
}

#Preview {
    let state = AppState()
    state.completeWanderChoice(mode: .emotion, selection: .emotion("nostalgia"))
    return HomeSeaView()
        .environment(state)
}
