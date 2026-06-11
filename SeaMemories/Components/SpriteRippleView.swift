//
//  SpriteRippleView.swift
//  SeaMemories
//
//  One-shot sprite ripple — ripple01 through ripple16.
//

import SwiftUI

struct SpriteRippleView: View {
    var onComplete: (() -> Void)? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var frameIndex = 0

    private let frames = (1...16).map { String(format: "ripple%02d", $0) }
    private let frameDuration: Duration = .milliseconds(50)

    private enum Metrics {
        static let size: CGFloat = 140
        static let opacity: Double = 0.52
    }

    var body: some View {
        Image(frames[frameIndex])
            .resizable()
            .interpolation(.high)
            .aspectRatio(contentMode: .fit)
            .frame(width: Metrics.size, height: Metrics.size)
            .opacity(Metrics.opacity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task { await playAnimation() }
    }

    @MainActor
    private func playAnimation() async {
        if reduceMotion {
            onComplete?()
            return
        }

        for index in 1..<frames.count {
            try? await Task.sleep(for: frameDuration)
            guard !Task.isCancelled else { return }
            frameIndex = index
        }

        try? await Task.sleep(for: frameDuration)
        guard !Task.isCancelled else { return }
        onComplete?()
    }
}

#Preview {
    ZStack {
        AppColors.seaBlue.ignoresSafeArea()
        SpriteRippleView()
    }
}
