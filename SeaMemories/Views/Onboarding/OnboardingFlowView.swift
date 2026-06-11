//
//  OnboardingFlowView.swift
//  SeaMemories
//
//  Paper + blue border art; centered copy, typewriter body, outline CTA.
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
    @State private var highestPageReached: Int = 0
    @State private var showDebugMenu: Bool = false
    
    @AppStorage("onboardingIsDone")
    private var onboardingIsDone = false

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
            headline: "Find a bottle\nOpen and read it",
            body: """
            Each note belongs to a place and a feeling. The sea surfaces what you need, when you need it.
            """,
            button: "Continue"
        ),
        OnboardingPageContent(
            headline: "You're never\nthe first to feel this",
            body: """
            Anonymous notes from real people at real places. Find what someone left. Leave what you can't keep.
            """,
            button: "Continue"
        ),
        OnboardingPageContent(
            headline: "Add yours\nto the water",
            body: """
            Write anything. A moment, a place, a feeling you couldn't hold alone. Leave it for whoever needs it.
            """,
            button: "Start wondering"
        )
    ]

    private enum Metrics {
        static let contentMaxWidth: CGFloat = 270
        static let contentSpacing: CGFloat = 18
        static let buttonWidth: CGFloat = 165
        static let tabContentHeight: CGFloat = 320
        static let illustrationClearanceRatio: CGFloat = 0.58
        static let illustrationClearancePadding: CGFloat = 20
    }

    var body: some View {
        GeometryReader { geo in
            let illustrationClearance =
                OnboardingArtwork.height(forScreenWidth: geo.size.width)
                * Metrics.illustrationClearanceRatio
                + Metrics.illustrationClearancePadding
                + geo.safeAreaInsets.bottom

            ZStack {
                OceanDecorationLayer()

                VStack(spacing: 0) {
                    Spacer(minLength: max(geo.safeAreaInsets.top + 12, 20))

                    centeredContent

                    Spacer(minLength: illustrationClearance)
                }

                if pageIndex > 0 {
                    backButton(topInset: geo.safeAreaInsets.top)
                }
                
                //show debug menu
                /*
                VStack()
                {
                    Spacer()
                    HStack()
                    {
                        Spacer()
                        Button("hello")
                        {
//                            showDebugMenu = true
                        }
                        .sheet(isPresented: $showDebugMenu)
                        {
                            DebugMenu()
                        }
                        .frame(width: 100, height: 50)
                        .opacity(0.01)
                    }
                }
                */
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .onChange(of: pageIndex) { _, newValue in
            highestPageReached = max(highestPageReached, newValue)
        }
    }

    private var centeredContent: some View {
        VStack(spacing: Metrics.contentSpacing) {
            TabView(selection: $pageIndex) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    OnboardingTextPage(
                        title: page.headline,
                        bodyText: page.body,
                        animateBody: index >= highestPageReached
                    )
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: Metrics.tabContentHeight)

            InkButton(
                title: pages[pageIndex].button,
                variant: .outline,
                isFullWidth: true,
                action: { advance(from: pageIndex) }
            )
            .frame(width: Metrics.buttonWidth)

            PageDots(count: pages.count, currentIndex: pageIndex, style: .onPaper)
        }
        .frame(maxWidth: Metrics.contentMaxWidth)
        .padding(.horizontal, 32)
    }

    private func backButton(topInset: CGFloat) -> some View {
        VStack {
            HStack {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.inkBlue.opacity(0.75),
                    action: goBackPage
                )
                Spacer()
            }
            .padding(.horizontal, AppLayout.topBarHorizontalPadding)
            .padding(.top, AppLayout.topBarEdgePadding(safeAreaTop: topInset))
            Spacer()
        }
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
            highestPageReached = max(highestPageReached, index + 1)
            withAnimation(AppMotion.standardSpring) {
                pageIndex = index + 1
            }
        } else {
            onboardingIsDone.toggle()
        }
    }
}

#Preview {
    OnboardingFlowView()
        .environment(AppState())
}
