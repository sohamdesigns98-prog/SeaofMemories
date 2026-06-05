//
//  SeaAddBottleButton.swift
//  SeaMemories
//
//  Round frosted-glass plus control for casting a new bottle.
//

import SwiftUI

struct SeaAddBottleButton: View {
    let action: () -> Void

    static let diameter: CGFloat = Metrics.diameter

    private enum Metrics {
        static let diameter: CGFloat = 64
        static let iconSize: CGFloat = 24
    }

    @State private var glowIntensity: CGFloat = 0
    @State private var isActivating = false

    var body: some View {
        ZStack {
            Circle()
                .fill(AppColors.whiteInk.opacity(0.18 * glowIntensity))
                .frame(
                    width: Metrics.diameter * (1 + 0.28 * glowIntensity),
                    height: Metrics.diameter * (1 + 0.28 * glowIntensity)
                )
                .blur(radius: 14)

            Circle()
                .stroke(AppColors.whiteInk.opacity(0.5 * glowIntensity), lineWidth: 2)
                .frame(
                    width: Metrics.diameter * (1 + 0.12 * glowIntensity),
                    height: Metrics.diameter * (1 + 0.12 * glowIntensity)
                )
                .blur(radius: 1)

            ZStack {
                Circle()
                    .fill(AppColors.whiteInk.opacity(0.12))

                Circle()
                    .fill(.ultraThinMaterial)
                    .opacity(0.55)

                Circle()
                    .strokeBorder(AppColors.whiteInk.opacity(0.3), lineWidth: 1)

                Image(systemName: "plus")
                    .font(.system(size: Metrics.iconSize, weight: .medium))
                    .foregroundStyle(AppColors.whiteInk.opacity(0.95))
            }
            .frame(width: Metrics.diameter, height: Metrics.diameter)
            .shadow(
                color: AppColors.whiteInk.opacity(0.08 + 0.22 * glowIntensity),
                radius: 8 + 14 * glowIntensity,
                y: 2
            )
            .scaleEffect(1 - 0.04 * glowIntensity)
        }
        .contentShape(Circle())
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: 24,
            pressing: { pressing in
                guard !isActivating else { return }
                if pressing {
                    AppHaptics.light()
                    withAnimation(.easeOut(duration: 0.14)) {
                        glowIntensity = 0.85
                    }
                } else {
                    withAnimation(.easeOut(duration: 0.18)) {
                        glowIntensity = 0
                    }
                }
            },
            perform: {
                activate()
            }
        )
        .accessibilityLabel("Add a bottle")
        .accessibilityHint("Write and cast your own note")
        .accessibilityAddTraits(.isButton)
    }

    private func activate() {
        guard !isActivating else { return }
        isActivating = true
        AppHaptics.medium()

        withAnimation(.easeOut(duration: 0.2)) {
            glowIntensity = 1.15
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(200))
            action()
            withAnimation(.easeOut(duration: 0.2)) {
                glowIntensity = 0
            }
            isActivating = false
        }
    }
}

#Preview {
    ZStack {
        AppColors.seaBlue.ignoresSafeArea()
        SeaAddBottleButton {}
    }
}
