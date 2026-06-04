//
//  OnboardingIntroView.swift
//  SeaMemories
//
//  Poster-like onboarding screen: centered copy column, fixed button,
//  dots above CTA, ocean decoration pinned to the bottom edge.
//

import SwiftUI

struct OnboardingIntroView: View {
    let title: String
    let bodyText: String
    let buttonTitle: String
    let pageIndex: Int
    let pageCount: Int
    var onBack: (() -> Void)? = nil
    let action: () -> Void

    private enum Metrics {
        static let contentMaxWidth: CGFloat = 270
        static let buttonWidth: CGFloat = 165
        static let titleBodySpacing: CGFloat = 14
        static let dotsButtonSpacing: CGFloat = 10
        static let topInset: CGFloat = 56
        /// CTA sits above the upper portion of the bottom wave art.
        static let buttonClearanceOverWaves: CGFloat = 0.38
    }

    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            let topPadding = max(safeTop + 12, Metrics.topInset)
            let waveHeight = OnboardingArtwork.height(forScreenWidth: geo.size.width)
            let buttonBottomPadding =
                waveHeight * Metrics.buttonClearanceOverWaves + geo.safeAreaInsets.bottom

            ZStack {
                OceanDecorationLayer()

                VStack(spacing: 0) {
                    topChrome(topPadding: topPadding)

                    VStack(spacing: Metrics.titleBodySpacing) {
                        Text(title)
                            .font(AppFonts.onboardingTitle)
                            .foregroundStyle(AppColors.whiteInk)
                            .multilineTextAlignment(.center)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(bodyText)
                            .font(AppFonts.onboardingBody)
                            .foregroundStyle(AppColors.whiteInk)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: Metrics.contentMaxWidth)
                    .padding(.top, onBack == nil ? 8 : 4)

                    Spacer(minLength: 0)

                    VStack(spacing: Metrics.dotsButtonSpacing) {
                        if pageCount > 1 {
                            PageDots(count: pageCount, currentIndex: pageIndex)
                        }

                        InkButton(title: buttonTitle, isFullWidth: true, action: action)
                            .frame(width: Metrics.buttonWidth)
                    }
                    .padding(.bottom, buttonBottomPadding)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private func topChrome(topPadding: CGFloat) -> some View {
        if let onBack {
            HStack {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.whiteInk.opacity(0.75),
                    action: onBack
                )
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, topPadding)
        } else {
            Color.clear
                .frame(height: topPadding)
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    OnboardingIntroView(
        title: "Water has\nmemories",
        bodyText: """
        Every place holds what happened there.

        A bench. A kitchen at 3am. A street you used to walk.

        Someone was there before you. They felt something. They left it in the water. This is where those moments live.
        """,
        buttonTitle: "Enter the sea",
        pageIndex: 0,
        pageCount: 4,
        action: {}
    )
}
