//
//  OnboardingFlowView.swift
//  SeaMemories
//
//  Three quiet intro pages before the user chooses how to wander.
//

import SwiftUI

struct OnboardingFlowView: View {
    @Environment(AppState.self) private var appState
    @State private var pageIndex: Int = 0

    private let pages: [(text: String, button: String)] = [
        (
            "Water has memories.\nOpen bottle notes left by strangers at real places.",
            "Begin"
        ),
        (
            "Wander by time, place, or feeling.",
            "Continue"
        ),
        (
            "Leave a small bottle note of your own.",
            "Choose how to wander"
        )
    ]

    var body: some View {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()

            TabView(selection: $pageIndex) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    OnboardingPageView(
                        bodyText: page.text,
                        buttonTitle: page.button,
                        action: { advance(from: index) }
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }

    private func advance(from index: Int) {
        AppHaptics.light()
        if index < pages.count - 1 {
            withAnimation(AppMotion.standardSpring) {
                pageIndex = index + 1
            }
        } else {
            appState.completeOnboarding()
        }
    }
}

#Preview {
    OnboardingFlowView()
        .environment(AppState())
}
