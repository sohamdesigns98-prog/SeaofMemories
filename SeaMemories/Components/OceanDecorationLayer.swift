//
//  OceanDecorationLayer.swift
//  SeaMemories
//
//  Onboarding background: paper fill with bottom-anchored border artwork.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum OnboardingArtwork {
    /// Width ÷ height of `onboarding` (from bundle image when available).
    static var widthToHeight: CGFloat {
        #if canImport(UIKit)
        if let image = UIImage(named: "onboarding"), image.size.height > 0 {
            return image.size.width / image.size.height
        }
        #endif
        return 1.15
    }

    static func height(forScreenWidth width: CGFloat) -> CGFloat {
        width / widthToHeight
    }
}

struct OceanDecorationLayer: View {
    var backgroundColor: Color = AppColors.paper
    var artworkTint: Color = AppColors.inkBlue

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                backgroundColor

                Image("onboarding")
                    .renderingMode(.template)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .foregroundStyle(artworkTint)
                    .frame(width: geo.size.width)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    OceanDecorationLayer()
}
