//
//  AuthService.swift
//  SeaMemories
//
//  Local anonymous user id (stub). Replace with Firebase Anonymous Auth when ready.
//

import Foundation

enum AuthServiceError: LocalizedError {
    case missingUser

    var errorDescription: String? {
        switch self {
        case .missingUser:
            return "No authenticated user is available."
        }
    }
}

@MainActor
final class AuthService {
    private static let userDefaultsKey = "seamemories.anonymousUserID"

    var userID: String? {
        UserDefaults.standard.string(forKey: Self.userDefaultsKey)
    }

    var isSignedIn: Bool {
        userID != nil
    }

    /// Ensures a stable local anonymous id exists. Safe to call on every launch.
    func ensureAnonymousUser() async throws {
        if userID != nil { return }
        UserDefaults.standard.set(UUID().uuidString, forKey: Self.userDefaultsKey)
    }

    func requireUserID() throws -> String {
        guard let userID else { throw AuthServiceError.missingUser }
        return userID
    }
}
