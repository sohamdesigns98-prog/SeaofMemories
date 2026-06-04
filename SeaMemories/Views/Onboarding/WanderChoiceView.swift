//
//  WanderChoiceView.swift
//  SeaMemories
//
//  How do you want to wander? Carousel of Time, Places, Emotion toggles.
//

import SwiftUI

struct WanderChoiceView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedIndex: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            topBar

            Text("How do you\nwant to wander?")
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.top, 16)
                .padding(.horizontal, 24)

            Spacer(minLength: 20)

            WanderToggleCarousel(selectedIndex: $selectedIndex, onSelect: selectWander)

            Spacer(minLength: 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    private var topBar: some View {
        HStack {
            InkIconButton(
                systemName: "chevron.left",
                label: "Back",
                tint: AppColors.whiteInk.opacity(0.75),
                action: {
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        appState.revisitOnboarding()
                    }
                }
            )
            Spacer()
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
        .padding(.top, 8)
    }

    private func selectWander(_ toggle: WanderToggle) {
        withAnimation(AppMotion.standardSpring) {
            appState.selectWander(toggle.selection)
        }
    }
}

#Preview {
    WanderChoiceView()
        .environment(AppState())
}
