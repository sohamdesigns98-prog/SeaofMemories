//
//  OnboardingPageView.swift
//  SeaMemories
//
//  Single onboarding page — headline copy and one CTA.
//

import SwiftUI

struct OnboardingPageView: View {
    let bodyText: String
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text(bodyText)
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.horizontal, 36)

            Spacer()

            InkButton(title: buttonTitle, action: action)
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }
}

#Preview {
    OnboardingPageView(
        bodyText: "Water has memories.\nOpen bottle notes left by strangers at real places.",
        buttonTitle: "Begin",
        action: {}
    )
}
