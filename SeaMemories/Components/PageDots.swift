//
//  PageDots.swift
//  SeaMemories
//
//  Minimal onboarding page indicator — small dots, no system chrome.
//

import SwiftUI

struct PageDots: View {
    let count: Int
    let currentIndex: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == currentIndex ? AppColors.whiteInk : AppColors.whiteInk30)
                    .frame(
                        width: index == currentIndex ? 5 : 4,
                        height: index == currentIndex ? 5 : 4
                    )
                    .animation(AppMotion.quickEase, value: currentIndex)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(currentIndex + 1) of \(count)")
    }
}

#Preview {
    ZStack {
        AppColors.seaBlue.ignoresSafeArea()
        PageDots(count: 4, currentIndex: 1)
    }
}
