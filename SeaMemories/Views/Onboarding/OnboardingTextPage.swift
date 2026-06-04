//
//  OnboardingTextPage.swift
//  SeaMemories
//
//  Swipeable onboarding title + typewriter body for one page.
//

import SwiftUI

struct OnboardingTextPage: View {
    let title: String
    let bodyText: String
    var animateBody: Bool = true

    private enum Metrics {
        static let contentMaxWidth: CGFloat = 270
        static let contentSpacing: CGFloat = 18
    }

    var body: some View {
        VStack(spacing: Metrics.contentSpacing) {
            Text(title)
                .font(AppFonts.onboardingTitle)
                .foregroundStyle(AppColors.inkBlue)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            TypewriterText(
                text: bodyText,
                font: AppFonts.onboardingBody,
                color: AppColors.inkBlue,
                skipAnimation: !animateBody,
                lineSpacing: 5,
                alignment: .center
            )
            .frame(maxWidth: Metrics.contentMaxWidth)
        }
        .frame(maxWidth: Metrics.contentMaxWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ZStack {
        AppColors.paper.ignoresSafeArea()
        OnboardingTextPage(
            title: "Water has\nmemories",
            bodyText: "Every place holds what happened there."
        )
    }
}
