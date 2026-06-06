//
//  SaveRepository.swift
//  SeaMemories
//
//  Tidepool saves (stub). Replace with Firestore subcollection when backend is enabled.
//

import Foundation

@MainActor
final class SaveRepository {
    /// Stub — tidepool is session-local until Firestore is wired in.
    func fetchSavedBottles(userId: String) async throws -> [Bottle] {
        _ = userId
        return []
    }

    /// Stub — save stays in `AppState.savedBottles` until Firestore is wired in.
    func save(_ bottle: Bottle, userId: String) async throws {
        _ = bottle
        _ = userId
    }
}
