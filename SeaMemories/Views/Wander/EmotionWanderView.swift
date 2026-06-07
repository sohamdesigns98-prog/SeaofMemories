//
//  EmotionWanderView.swift
//  SeaMemories
//
//  Follow a feeling into the sea.
//

import SwiftUI

struct EmotionWanderView: View {
    @Environment(AppState.self) private var appState
    let onBack: () -> Void

    @State private var selectedIndex: Int = WanderCatalog.emotions.firstIndex(of: WanderCatalog.defaultEmotion) ?? 1

    private var selectedEmotion: String {
        WanderCatalog.emotions[selectedIndex]
    }

    var body: some View {
        VStack(spacing: 0) {
            wanderTopBar(onBack: onBack)

            Text("Follow a feeling")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 20)

            WanderWheelPicker(items: WanderCatalog.emotions, selectedIndex: $selectedIndex)
                .padding(.horizontal, 24)
                .padding(.top, 28)

            Text(WanderCatalog.emotionMicrocopy(for: selectedEmotion))
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.whiteInk.opacity(0.55))
                .tracking(0.3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.top, 20)
                .animation(AppMotion.quickEase, value: selectedEmotion)

            Spacer(minLength: 0)

            InkButton(title: "Follow \(selectedEmotion.capitalized)") {
                AppHaptics.light()
                withAnimation(AppMotion.standardSpring) {
                    appState.completeWanderChoice(
                        mode: .emotion,
                        selection: .emotion(selectedEmotion)
                    )
                }
            }
            .padding(.bottom, 36)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }
}

#Preview {
    EmotionWanderView(onBack: {})
        .environment(AppState())
}
