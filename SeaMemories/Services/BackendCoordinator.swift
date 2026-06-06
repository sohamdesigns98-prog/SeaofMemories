//
//  BackendCoordinator.swift
//  SeaMemories
//
//  Wires auth, tidepool sync, and cast persistence. Called once on launch.
//

import CoreGraphics
import Foundation
import Observation

enum BackendCoordinatorError: LocalizedError {
    case notReady

    var errorDescription: String? {
        switch self {
        case .notReady:
            return "Backend services are not ready yet."
        }
    }
}

@MainActor
@Observable
final class BackendCoordinator {
    let auth = AuthService()
    let bottles = BottleRepository()
    let saves = SaveRepository()

    private(set) var isBootstrapped = false
    private(set) var lastError: Error?

    /// Ensures local anonymous id and hydrates tidepool (stub: no remote data yet).
    func bootstrap(into appState: AppState) async {
        do {
            try await auth.ensureAnonymousUser()
            try await hydrateSavedBottles(into: appState)
            isBootstrapped = true
            lastError = nil
        } catch {
            lastError = error
            #if DEBUG
            print("[Backend] bootstrap failed: \(error.localizedDescription)")
            #endif
        }
    }

    func hydrateSavedBottles(into appState: AppState) async throws {
        let userId = try auth.requireUserID()
        let remote = try await saves.fetchSavedBottles(userId: userId)
        appState.mergeSavedBottles(from: remote)
    }

    func persistSave(_ bottle: Bottle, wanderSelection: WanderSelection?) async {
        do {
            let userId = try auth.requireUserID()
            try await saves.save(bottle, userId: userId)
        } catch {
            lastError = error
            #if DEBUG
            print("[Backend] persist save failed: \(error.localizedDescription)")
            #endif
        }
    }

    func persistCast(_ bottle: Bottle, wanderSelection: WanderSelection?) async {
        do {
            let userId = try auth.requireUserID()
            try await bottles.cast(bottle, authorId: userId, wanderSelection: wanderSelection)
        } catch {
            lastError = error
            #if DEBUG
            print("[Backend] persist cast failed: \(error.localizedDescription)")
            #endif
        }
    }

    func fetchPublicBottles(
        wanderSelection: WanderSelection?,
        viewport: CGRect?
    ) async throws -> [Bottle] {
        try await bottles.fetchPublicBottles(
            FetchPublicBottlesRequest(
                wanderSelection: wanderSelection,
                viewport: viewport,
                limit: 50
            )
        )
    }
}
