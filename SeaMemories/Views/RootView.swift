//
//  RootView.swift
//  SeaMemories
//
//  Entry gate: onboarding → wander choice → main shell.
//

import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                OnboardingFlowView()
                    .transition(.opacity)
            } else if appState.selectedWanderSelection == nil {
                WanderChoiceView()
                    .transition(.opacity)
            } else {
                MainShellView()
                    .transition(.opacity)
            }
        }
        .animation(AppMotion.standardSpring, value: appState.hasCompletedOnboarding)
        .animation(AppMotion.standardSpring, value: appState.selectedWanderSelection?.detailLabel)
    }
}

#Preview("Onboarding") {
    RootView()
        .environment(AppState())
}

#Preview("Wander choice") {
    let state = AppState()
    state.hasCompletedOnboarding = true
    return RootView()
        .environment(state)
}

#Preview("Main") {
    let state = AppState()
    state.hasCompletedOnboarding = true
    state.selectedWanderSelection = .feeling("calm")
    return RootView()
        .environment(state)
}
