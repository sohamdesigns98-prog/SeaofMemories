//
//  HomeSeaView.swift
//  SeaMemories
//
//  Home screen shell: wander toggles on top, sea canvas, add-bottle control below.
//

import SwiftUI

struct HomeSeaView: View {
    @Environment(AppState.self) private var appState

    private let chromeSpacing: CGFloat = 10
    private let toggleTopExtraPadding: CGFloat = 12
    private let toggleBarHideDelay: Duration = .seconds(3.5)

    @State private var isToggleBarVisible = true
    @State private var isSeaFocused = false
    @State private var wanderToastMessage: String?
    @State private var toggleBarRevealTask: Task<Void, Never>?
    @State private var wanderToastTask: Task<Void, Never>?

    var body: some View {
        GeometryReader { proxy in
            let safeTop = proxy.safeAreaInsets.top
            let safeBottom = proxy.safeAreaInsets.bottom
            let topInset = max(safeTop, 8) + chromeSpacing + toggleTopExtraPadding
            let bottomInset = max(safeBottom, 8) + chromeSpacing

            let topChromeHeight =
                topInset
                + SeaWanderToggleBar.trackHeight
                + chromeSpacing
            let bottomChromeHeight =
                SeaAddBottleButton.diameter
                + bottomInset
                + chromeSpacing

            let seaHeight = proxy.size.height - topChromeHeight - bottomChromeHeight
            let seaSize = CGSize(width: proxy.size.width, height: max(seaHeight, 0))

            ZStack {
                VStack(spacing: chromeSpacing) {
                    SeaWanderToggleBar(
                        selection: appState.selectedWanderSelection,
                        onSelect: { toggle in
                            handleWanderSelect(toggle)
                        }
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, topInset - chromeSpacing)
                    .opacity(isToggleBarVisible && !isSeaFocused ? 1 : 0)
                    .offset(y: isToggleBarVisible && !isSeaFocused ? 0 : -20)
                    .allowsHitTesting(isToggleBarVisible && !isSeaFocused)

                    SeaCanvasView(
                        seaSize: seaSize,
                        onPanActivity: hideToggleBarForScrolling,
                        onPanEnded: scheduleToggleBarReveal,
                        onFocusPhaseChange: { focused in
                            withAnimation(AppMotion.standardSpring) {
                                isSeaFocused = focused
                            }
                            if focused {
                                toggleBarRevealTask?.cancel()
                                isToggleBarVisible = false
                            } else {
                                scheduleToggleBarReveal()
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

                if let message = wanderToastMessage, !isSeaFocused {
                    VStack {
                        WanderSeaToast(message: message)
                            .padding(
                                .top,
                                topInset + SeaWanderToggleBar.trackHeight + chromeSpacing + 4
                            )
                        Spacer()
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .animation(AppMotion.standardSpring, value: isToggleBarVisible)
            .animation(AppMotion.standardSpring, value: wanderToastMessage)
            .animation(AppMotion.standardSpring, value: isSeaFocused)
            .frame(width: proxy.size.width, height: proxy.size.height)
            .background(AppColors.seaBlue.ignoresSafeArea())
        }
        .onDisappear {
            toggleBarRevealTask?.cancel()
            wanderToastTask?.cancel()
        }
    }

    // MARK: - Toggle bar visibility

    private func hideToggleBarForScrolling() {
        toggleBarRevealTask?.cancel()
        guard isToggleBarVisible else { return }
        isToggleBarVisible = false
    }

    private func scheduleToggleBarReveal() {
        toggleBarRevealTask?.cancel()
        toggleBarRevealTask = Task { @MainActor in
            try? await Task.sleep(for: toggleBarHideDelay)
            guard !Task.isCancelled else { return }
            isToggleBarVisible = true
        }
    }

    // MARK: - Actions

    private func handleAddBottle() {
        withAnimation(AppMotion.standardSpring) {
            appState.openWriteBottle()
        }
    }

    private func handleWanderSelect(_ toggle: WanderToggle) {
        let selection = toggle.selection
        guard appState.selectedWanderSelection != selection else { return }

        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.switchWanderOnSea(selection)
        }
        showWanderToast(selection.wanderingBasedOnMessage)
    }

    private func showWanderToast(_ message: String) {
        wanderToastTask?.cancel()
        wanderToastMessage = message
        wanderToastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            wanderToastMessage = nil
        }
    }
}

#Preview {
    let state = AppState()
    state.selectedWanderSelection = .emotion
    return HomeSeaView()
        .environment(state)
}
