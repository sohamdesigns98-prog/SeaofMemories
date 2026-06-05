//
//  WanderSeaToast.swift
//  SeaMemories
//
//  Brief caption when the user switches wander mode on the home sea.
//

import SwiftUI

struct WanderSeaToast: View {
    let message: String

    var body: some View {
        Text(message)
            .font(AppFonts.body)
            .tracking(0.3)
            .foregroundStyle(AppColors.whiteInk.opacity(0.92))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(AppColors.whiteInk.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(AppColors.whiteInk.opacity(0.22), lineWidth: 1)
            )
            .allowsHitTesting(false)
            .accessibilityLabel(message)
    }
}

#Preview {
    ZStack {
        AppColors.seaBlue.ignoresSafeArea()
        WanderSeaToast(message: "wandering based on time")
    }
}
