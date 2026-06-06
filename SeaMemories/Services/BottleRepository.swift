//
//  BottleRepository.swift
//  SeaMemories
//
//  Public cast bottles (stub). Replace with Firestore when backend is enabled.
//

import CoreGraphics
import Foundation

enum BottleRepositoryError: LocalizedError {
    case invalidDocument

    var errorDescription: String? {
        switch self {
        case .invalidDocument:
            return "The bottle document could not be decoded."
        }
    }
}

struct FetchPublicBottlesRequest {
    var wanderSelection: WanderSelection?
    var viewport: CGRect?
    var limit: Int = 50
}

final class BottleRepository {
    /// Stub — returns no remote bottles until Firestore is wired in.
    func fetchPublicBottles(_ request: FetchPublicBottlesRequest = FetchPublicBottlesRequest()) async throws -> [Bottle] {
        _ = request
        return []
    }

    /// Stub — cast stays local in `AppState.writtenBottles` until Firestore is wired in.
    func cast(
        _ bottle: Bottle,
        authorId: String,
        wanderSelection: WanderSelection?
    ) async throws {
        _ = bottle
        _ = authorId
        _ = wanderSelection
    }
}
