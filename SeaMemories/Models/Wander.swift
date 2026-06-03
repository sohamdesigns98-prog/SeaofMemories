//
//  Wander.swift
//  SeaMemories
//
//  How the user chooses to enter the sea — by time, place, feeling, or surprise.
//

import Foundation

enum WanderMode: String, CaseIterable, Identifiable {
    case time
    case place
    case feeling
    case surprise

    var id: String { rawValue }

    var title: String {
        switch self {
        case .time:     return "Time"
        case .place:    return "Place"
        case .feeling:  return "Feeling"
        case .surprise: return "Surprise Me"
        }
    }

    var subtitle: String {
        switch self {
        case .time:     return "Find notes from a certain kind of moment."
        case .place:    return "Find notes tied to real places."
        case .feeling:  return "Find notes by emotion."
        case .surprise: return "Let the sea choose."
        }
    }
}

enum WanderSelection: Equatable, Hashable {
    case time(String)
    case place(String)
    case feeling(String)
    case surprise

    var mode: WanderMode {
        switch self {
        case .time:     return .time
        case .place:    return .place
        case .feeling:  return .feeling
        case .surprise: return .surprise
        }
    }

    /// Short label for the sea subtitle, e.g. "comfort" or "late night".
    var detailLabel: String {
        switch self {
        case .time(let value):     return value
        case .place(let value):    return value
        case .feeling(let value):  return value
        case .surprise:            return "surprise"
        }
    }

    /// Full subtitle shown under the sea title.
    var seaSubtitle: String {
        switch self {
        case .surprise:
            return "surprise current"
        default:
            return "wandering by \(mode.rawValue) · \(detailLabel)"
        }
    }
}

enum WanderOptions {
    static let time: [String] = [
        "now", "late night", "rainy day", "first time", "years ago"
    ]

    static let place: [String] = [
        "near me", "somewhere familiar", "somewhere far",
        "a place people miss", "open sea"
    ]

    static let feeling: [String] = [
        "comfort", "wonder", "nostalgia", "calm", "bittersweet", "strange"
    ]

    static let writePlaces: [String] = [
        "somewhere nearby", "open sea", "library steps", "bus stop", "old street"
    ]
}
