//
//  OnboardingFlowView.swift
//  SeaMemories
//
//  Four intro pages before the user chooses how to wander.
//

import SwiftUI

private struct OnboardingPageContent {
    let headline: String
    let body: String
    let button: String
}

struct OnboardingFlowView: View {
    @Environment(AppState.self) private var appState
    @State private var pageIndex: Int = 0

    private let pages: [OnboardingPageContent] = [
        OnboardingPageContent(
            headline: "Water has\nmemories",
            body: """
            Every place holds what happened there.

            A bench. A kitchen at 3am. A street you used to walk.

            Someone was there before you. They felt something. They left it in the water. This is where those moments live.
            """,
            button: "Enter the sea"
        ),
        OnboardingPageContent(
            headline: "Find a bottle\nOpen it\nRead it",
            body: """
            Each note belongs to a place and a feeling. The sea surfaces what you need, when you need it.
            """,
            button: "Continue"
        ),
        OnboardingPageContent(
            headline: "You're never the first to feel this",
            body: """
            Anonymous notes from real people at real places. Find what someone left. Leave what you can't keep.
            """,
            button: "Continue"
        ),
        OnboardingPageContent(
            headline: "Add yours to the water",
            body: """
            Write anything. A moment, a place, a feeling you couldn't hold alone. Leave it for whoever needs it.
            """,
            button: "Start Wondering"
        )
    ]

    var body: some View {
        TabView(selection: $pageIndex) {
            ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                OnboardingIntroView(
                    title: page.headline,
                    bodyText: page.body,
                    buttonTitle: page.button,
                    pageIndex: index,
                    pageCount: pages.count,
                    onBack: index > 0 ? { goBackPage() } : nil,
                    action: { advance(from: index) }
                )
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    private func goBackPage() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            pageIndex = max(0, pageIndex - 1)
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
