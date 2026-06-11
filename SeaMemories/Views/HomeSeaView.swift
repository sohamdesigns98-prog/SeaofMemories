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
    private let bottleCountLineHeight: CGFloat = 20
    private let chromeRevealDelay: Duration = .seconds(3)

    @State private var isSeaFocused = false
    @State private var isTopChromeVisible = true
    @State private var chromeRevealTask: Task<Void, Never>?

    private var showsHeaderChrome: Bool {
        isTopChromeVisible && !isSeaFocused
    }

    var body: some View {
        ZStack(alignment: .top) {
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
                        onPanActivity: handleSeaPanActivity,
                        onPanEnded: handleSeaPanEnded,
                        onFocusPhaseChange: { focused in
                            withAnimation(AppMotion.standardSpring) {
                                isSeaFocused = focused
                            }
                            if focused {
                                chromeRevealTask?.cancel()
                            } else {
                                scheduleChromeReveal()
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

            headerChrome
                .opacity(showsHeaderChrome ? 1 : 0)
                .allowsHitTesting(showsHeaderChrome)
        }
        .animation(AppMotion.quickEase, value: showsHeaderChrome)
        .animation(AppMotion.standardSpring, value: isSeaFocused)
        .animation(AppMotion.quickEase, value: appState.wanderSeaSubtitle)
        .animation(AppMotion.quickEase, value: appState.bottleCountFeedback)
        .background(AppColors.seaBlue.ignoresSafeArea())
        .onAppear {
            isTopChromeVisible = true
        }
        .onDisappear {
            chromeRevealTask?.cancel()
        }
    }

    private var headerChrome: some View {
        VStack(spacing: 0) {
            topChrome
            wanderSubtitleLine
            bottleCountLine
        }
    }

    private var wanderSubtitleLine: some View {
        Text(appState.wanderSeaSubtitle)
            .font(AppFonts.caption)
            .foregroundStyle(AppColors.whiteInk.opacity(0.55))
            .tracking(0.4)
            .frame(maxWidth: .infinity)
            .frame(height: bottleCountLineHeight)
            .padding(.top, 2)
    }

    private var bottleCountLine: some View {
        Text(appState.seaBottleCountLine)
            .font(AppFonts.caption)
            .foregroundStyle(AppColors.whiteInk.opacity(0.45))
            .tracking(0.4)
            .textCase(.lowercase)
            .frame(maxWidth: .infinity)
            .frame(height: bottleCountLineHeight)
            .padding(.top, 2)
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

    // MARK: - Chrome visibility

    private func handleSeaPanActivity() {
        chromeRevealTask?.cancel()
        guard isTopChromeVisible else { return }
        isTopChromeVisible = false
    }

    private func handleSeaPanEnded() {
        scheduleChromeReveal()
    }

    private func scheduleChromeReveal() {
        chromeRevealTask?.cancel()
        chromeRevealTask = Task { @MainActor in
            try? await Task.sleep(for: chromeRevealDelay)
            guard !Task.isCancelled, !isSeaFocused else { return }
            isTopChromeVisible = true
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
