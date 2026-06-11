//
//  RootView.swift
//  SeaMemories
//
//  Entry gate: onboarding → wander choice → main shell.
//

import SwiftUI
import SwiftData


struct RootView: View {
    @Environment(AppState.self) private var appState
    @AppStorage("onboardingIsDone")
    private var onboardingIsDone = false
    @Environment(\.modelContext) private var modelContext
    
    @State private var showDebugMenu: Bool = false



    var body: some View {
        ZStack()
        {
            Group {
                if !onboardingIsDone {
                    OnboardingFlowView()
                        .transition(.opacity)
                } else if !appState.hasCompletedWanderChoice {
                    WanderChoiceView()
                        .transition(.opacity)
                } else {
                    MainShellView()
                        .transition(.opacity)
                }
            }
            .animation(AppMotion.standardSpring, value: onboardingIsDone)
            .animation(AppMotion.standardSpring, value: appState.hasCompletedWanderChoice)
            .task
            {
                appState.loadSavedBottlesForTidepool(modelContext: modelContext)
                appState.loadTidepoolCollections(modelContext: modelContext)

            }
            /*
            VStack()
            {
                Spacer()
                HStack()
                {
                    Spacer()
                    Button("DEBUG MENU")
                    {
                        showDebugMenu = true
                    }
                    .sheet(isPresented: $showDebugMenu)
                    {
                        DebugMenu()
                    }
                    .frame(width: 100, height: 50)
                    .opacity(0.2)
                }
            }
            .ignoresSafeArea()
            */
            appState.loadSavedBottlesForTidepool(modelContext: modelContext)
            appState.loadTidepoolCollections(modelContext: modelContext)
        }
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
    state.completeWanderChoice(mode: .emotion, selection: .emotion("nostalgia"))
    return RootView()
        .environment(state)
}
