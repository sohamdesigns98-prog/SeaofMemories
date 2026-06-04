//
//  BottleLineArtGlow.swift
//  SeaMemories
//
//  Intense halo around focused bottle line art (selected bottle only).
//

import SwiftUI

struct BottleLineArtGlowModifier: ViewModifier {
    var intensity: CGFloat = 1

    func body(content: Content) -> some View {
        let outer = 0.32 * intensity
        let mid = 0.52 * intensity
        let inner = 0.72 * intensity
        ZStack {
            content
                .opacity(outer)
                .blur(radius: 14)
                .scaleEffect(1.07)
            content
                .opacity(mid)
                .blur(radius: 7)
                .scaleEffect(1.04)
            content
                .opacity(inner)
                .blur(radius: 2.5)
                .scaleEffect(1.015)
            content
        }
        .compositingGroup()
        .shadow(color: AppColors.whiteInk.opacity(0.72 * intensity), radius: 8)
        .shadow(color: AppColors.whiteInk.opacity(0.5 * intensity), radius: 18)
        .shadow(color: AppColors.whiteInk.opacity(0.28 * intensity), radius: 32)
    }
}

extension View {
    func bottleLineArtGlow(intensity: CGFloat = 1) -> some View {
        modifier(BottleLineArtGlowModifier(intensity: intensity))
    }
}
