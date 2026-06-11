//
//  MainShellView.swift
//  SeaMemories
//
//  Main app shell: HomeSeaView stays mounted so camera position persists.
//  Other flows render as overlays on top.
//

import SwiftUI

struct MainShellView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ZStack {
            HomeSeaView()
                .opacity(appState.currentScreen == .home ? 1 : 0)
                .allowsHitTesting(appState.currentScreen == .home)

            switch appState.currentScreen {
            case .home:
                EmptyView()
            case .bottleFocus:
                BottleFocusView()
                    .transition(.opacity)
            case .noteReading:
                NoteReadingView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            case .writeBottle:
                WriteBottleView()
                    .transition(.opacity)
            case .shore:
                TidepoolView()
                    .transition(.opacity)
                
           
            }
        }
        .animation(AppMotion.standardSpring, value: appState.currentScreen)
    }
}

#Preview {
    MainShellView()
        .environment(AppState())
}
