//
//  FloatingBottleView.swift
//  SeaMemories
//
//  A bottle illustration positioned in the sea with a very subtle, looping
//  bobbing animation (max 4pt). Each bottle uses a phase offset so the
//  scatter feels alive but not synchronised.
//

import SwiftUI

struct FloatingBottleView: View {
    let bottle: Bottle
    /// Absolute center position within the parent container.
    let position: CGPoint
    /// 0...1 phase used to vary the bob delay across bottles.
    let phase: Double
    let onTap: () -> Void

    /// Slightly larger base size so bottles read clearly while still leaving
    /// breathing room between them. Per-bottle `scale` shrinks/grows from here.
    private let baseWidth: CGFloat = 76
    private let baseHeight: CGFloat = 162
    private let bobAmplitude: CGFloat = 4

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bobUp = false

    var body: some View {
        Button(action: onTap) {
            BottleAssetView(assetName: bottle.assetName)
                .frame(
                    width: baseWidth * bottle.scale,
                    height: baseHeight * bottle.scale
                )
                .rotationEffect(.degrees(bottle.rotation))
                .offset(y: bobUp ? -bobAmplitude : bobAmplitude)
        }
        .buttonStyle(.plain)
        .position(position)
        .accessibilityLabel("Bottle note: \(bottle.title)")
        .accessibilityAddTraits(.isButton)
        .onAppear(perform: startBobbing)
    }

    private func startBobbing() {
        guard !reduceMotion else {
            bobUp = false
            return
        }
        let duration = 2.6 + phase * 1.0
        let delay = phase * 1.6
        withAnimation(
            .easeInOut(duration: duration)
                .repeatForever(autoreverses: true)
                .delay(delay)
        ) {
            bobUp = true
        }
    }
}

#Preview {
    GeometryReader { proxy in
        let samples = Bottle.previewSamples
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()
            ForEach(Array(samples.enumerated()), id: \.element.id) { index, bottle in
                FloatingBottleView(
                    bottle: bottle,
                    position: CGPoint(
                        x: proxy.size.width / 2 + bottle.x,
                        y: proxy.size.height / 2 + bottle.y
                    ),
                    phase: Double(bottle.id.uuid.0) / 255.0,
                    onTap: {}
                )
                .id(index)
            }
        }
    }
}
