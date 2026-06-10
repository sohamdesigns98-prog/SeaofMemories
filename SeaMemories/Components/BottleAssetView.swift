//
//  BottleAssetView.swift
//  SeaMemories
//
//  Renders a single hand-drawn bottle illustration from Assets.xcassets,
//  template-rendered so it can be tinted by the design system (cream white
//  on the blue sea by default). This
//

import SwiftUI

struct BottleAssetView: View {
    let assetName: String
    var contentMode: ContentMode = .fit
    /// Tint applied to the template-rendered illustration.
    var tint: Color = AppColors.bottleCream

    var body: some View {
        Image(assetName)
            .renderingMode(.template)
            .resizable()
            .interpolation(.high)
            .aspectRatio(contentMode: contentMode)
            .foregroundStyle(tint)
            .accessibilityHidden(true)
    }
}

#Preview {
    ZStack {
        AppColors.seaBlue.ignoresSafeArea()
        HStack(spacing: 16) {
            BottleAssetView(assetName: "bottle_01")
                .frame(width: 66, height: 132)
            BottleAssetView(assetName: "bottle_05")
                .frame(width: 66, height: 132)
            BottleAssetView(assetName: "bottle_09")
                .frame(width: 66, height: 132)
        }
    }
}
