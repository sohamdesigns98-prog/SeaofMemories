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
    private let topBarHeight: CGFloat = 36

    @State private var isSeaFocused = false
    @State private var isHelpPresented = false

    var body: some View {
        GeometryReader { proxy in
            let safeTop = proxy.safeAreaInsets.top
            let safeBottom = proxy.safeAreaInsets.bottom
            let topInset = max(safeTop - 12, 0)
            let bottomInset = max(safeBottom, 8) + chromeSpacing

            let topChromeHeight = topInset + topBarHeight
            let bottomChromeHeight =
                SeaAddBottleButton.diameter
                + bottomInset
                + chromeSpacing

            let seaHeight = proxy.size.height - topChromeHeight - bottomChromeHeight
            let seaSize = CGSize(width: proxy.size.width, height: max(seaHeight, 0))

            ZStack(alignment: .top) {
                VStack(spacing: chromeSpacing) {
                    Color.clear
                        .frame(height: topChromeHeight)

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

                topChrome
                    .frame(maxWidth: .infinity, alignment: .top)
                    .padding(.top, topInset)
                    .opacity(isSeaFocused ? 0 : 1)
                    .allowsHitTesting(!isSeaFocused)
            }
            .animation(AppMotion.standardSpring, value: isSeaFocused)
            .frame(width: proxy.size.width, height: proxy.size.height)
            .background(AppColors.seaBlue.ignoresSafeArea())
        }
        .sheet(isPresented: $isHelpPresented) {
            SeaHelpSheet()
        }
    }

    // MARK: - Top chrome

    private var topChrome: some View {
        HStack {
            Button(action: handleWanderBack) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .regular))
                    Text("wander")
                        .font(AppFonts.body)
                }
                .foregroundStyle(AppColors.whiteInk.opacity(0.85))
                .padding(.vertical, 4)
                .padding(.horizontal, 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to how do you want to wander")

            Spacer()

            InkIconButton(
                systemName: "questionmark.circle",
                label: "How to use the sea",
                tint: AppColors.whiteInk.opacity(0.75),
                size: 15,
                action: {
                    AppHaptics.light()
                    isHelpPresented = true
                }
            )
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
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
}

#Preview {
    let state = AppState()
    state.completeWanderChoice(mode: .emotion, selection: .emotion("nostalgia"))
    return HomeSeaView()
        .environment(state)
}
