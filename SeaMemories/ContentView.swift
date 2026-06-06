//
//  ContentView.swift
//  SeaMemories
//
//  Root container that owns AppState and delegates to RootView.
//

import SwiftUI
import FirebaseCore

//initialize Firebase
class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    return true
  }
}

struct ContentView: View {
    @State private var appState = AppState()
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate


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
    }
}

#Preview {
    ContentView()
}
