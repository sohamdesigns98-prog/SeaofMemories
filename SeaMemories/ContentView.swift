//
//  ContentView.swift
//  SeaMemories
//
//  Root container that owns AppState and delegates to RootView.
//

import SwiftUI

struct ContentView: View {
    @State private var appState = AppState()

    var body: some View {
        RootView()
            .environment(appState)
    }
}

#Preview {
    ContentView()
}
