//
//  WanderChoiceView.swift
//  SeaMemories
//
//  How do you want to wander? — icon carousel, then tune before entering the sea.
//

import SwiftUI

private enum WanderEntryStep {
    case modeChoice
    case time
    case place
    case emotion
}

struct WanderChoiceView: View {
    @Environment(AppState.self) private var appState
    @State private var step: WanderEntryStep = .modeChoice
    @State private var selectedIndex: Int = 0

    var body: some View {
        Group {
            switch step {
            case .modeChoice:
                modeChoiceScene
            case .time:
                TimeWanderView(onBack: { withAnimation(AppMotion.standardSpring) { step = .modeChoice } })
            case .place:
                PlaceWanderView(onBack: { withAnimation(AppMotion.standardSpring) { step = .modeChoice } })
            case .emotion:
                EmotionWanderView(onBack: { withAnimation(AppMotion.standardSpring) { step = .modeChoice } })
            }
        }
        .animation(AppMotion.standardSpring, value: stepKey)
    }

    private var stepKey: String {
        switch step {
        case .modeChoice: return "mode"
        case .time:       return "time"
        case .place:      return "place"
        case .emotion:    return "emotion"
        }
    }

    private var modeChoiceScene: some View {
        VStack(spacing: 0) {
            wanderTopBar {
                withAnimation(AppMotion.standardSpring) {
                    appState.revisitOnboarding()
                }
            }

            Text("How do you\nwant to wander?")
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.top, 16)
                .padding(.horizontal, 24)

            Spacer(minLength: 20)

            WanderToggleCarousel(selectedIndex: $selectedIndex, onSelect: selectWander)

            Spacer(minLength: 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    private func selectWander(_ toggle: WanderToggle) {
        withAnimation(AppMotion.standardSpring) {
            switch toggle.mode {
            case .time:    step = .time
            case .place:   step = .place
            case .emotion: step = .emotion
            }
        }
    }
}

#Preview {
    WanderChoiceView()
        .environment(AppState())
}
