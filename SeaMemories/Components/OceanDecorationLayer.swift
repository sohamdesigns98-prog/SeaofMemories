//
//  OceanDecorationLayer.swift
//  SeaMemories
//
//  Onboarding background: sea blue fill plus bottom-anchored wave artwork.
//  Does not participate in foreground layout.
//

import SwiftUI

enum OnboardingArtwork {
    /// Width-to-height ratio of `onboarding.pdf` (measured from asset).
    static let widthToHeight: CGFloat = 393 / 340

    static func height(forScreenWidth width: CGFloat) -> CGFloat {
        width / widthToHeight
    }
}

struct OceanDecorationLayer: View {
    var tint: Color = AppColors.whiteInk

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColors.seaBlue

            Image("onboarding")
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .aspectRatio(OnboardingArtwork.widthToHeight, contentMode: .fit)
                .foregroundStyle(tint)
                .frame(maxWidth: .infinity, alignment: .bottom)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    OceanDecorationLayer()
}
