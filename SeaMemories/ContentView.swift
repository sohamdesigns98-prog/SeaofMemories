//
//  ContentView.swift
//  SeaMemories
//
//  Root container that owns AppState and delegates to RootView.
//

import SwiftUI
import FirebaseCore

struct ContentView: View {
    @State private var appState = AppState()
    @State private var backend = BackendCoordinator()

    init()
    {
        FirebaseApp.configure()
        Task
        {
            await MemoryStore.fillMemories()
        }
    }

    var body: some View {
        RootView()
            .environment(appState)
            .environment(backend)
            .task {
                appState.backend = backend
                await backend.bootstrap(into: appState)
            }
    }
}

#Preview {
    ContentView()
}
