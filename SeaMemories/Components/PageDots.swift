//
//  PageDots.swift
//  SeaMemories
//
//  Minimal page indicator — small dots, no system chrome.
//

import SwiftUI

enum PageDotsStyle {
    case onSea
    case onPaper
}

struct PageDots: View {
    let count: Int
    let currentIndex: Int
    var style: PageDotsStyle = .onSea

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == currentIndex ? activeColor : inactiveColor)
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

    private var activeColor: Color {
        switch style {
        case .onSea:   return AppColors.whiteInk
        case .onPaper: return AppColors.inkBlue
        }
    }

    private var inactiveColor: Color {
        switch style {
        case .onSea:   return AppColors.whiteInk30
        case .onPaper: return AppColors.inkBlue.opacity(0.25)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()
            PageDots(count: 4, currentIndex: 1, style: .onSea)
        }
        .frame(height: 80)
        ZStack {
            AppColors.paper.ignoresSafeArea()
            PageDots(count: 4, currentIndex: 1, style: .onPaper)
        }
        .frame(height: 80)
    }
}
