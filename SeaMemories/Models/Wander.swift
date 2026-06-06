//
//  Wander.swift
//  SeaMemories
//
//  How the user enters the sea — illustration names Time, Places, Emotion
//  are the single source of truth for labels and filtering.
//

import CoreGraphics
import Foundation

/// Carousel toggles; `rawValue` matches asset / imageset names exactly.
enum WanderToggle: String, CaseIterable, Identifiable {
    case time = "Time"
    case places = "Places"
    case emotion = "Emotion"

    var id: String { rawValue }

    var imageName: String { rawValue }

    var label: String { rawValue }

    var selection: WanderSelection {
        switch self {
        case .time:    return .time
        case .places:  return .places
        case .emotion: return .emotion
        }
    }
}

enum WanderSelection: Equatable, Hashable {
    case time
    case places
    case emotion

    /// Illustration and label name (Time, Places, Emotion).
    var illustrationName: String {
        switch self {
        case .time:    return WanderToggle.time.rawValue
        case .places:  return WanderToggle.places.rawValue
        case .emotion: return WanderToggle.emotion.rawValue
        }
    }

    var detailLabel: String { illustrationName }

    var seaSubtitle: String {
        "wandering · \(illustrationName)"
    }

    /// Short toast when switching wander on the home sea.
    var wanderingBasedOnMessage: String {
        switch self {
        case .time:    return "wandering based on time"
        case .places:  return "wandering based on place"
        case .emotion: return "wandering based on emotion"
        }
    }

    /// Mixed into procedural chunk seeds so each wander mode scatters differently.
    var seaLayoutSeed: UInt64 {
        switch self {
        case .time:    return 0x74696D655F736561
        case .places:  return 0x706C616365735F73
        case .emotion: return 0x656D6F74696F6E5F
        }
    }

    /// Default camera offset when switching wander on the home sea.
    var defaultSeaCameraOffset: CGSize {
        switch self {
        case .time:    return .zero
        case .places:  return CGSize(width: 90, height: -50)
        case .emotion: return CGSize(width: -70, height: 65)
        }
    }

    init?(illustrationName: String) {
        switch illustrationName {
        case WanderToggle.time.rawValue:    self = .time
        case WanderToggle.places.rawValue:  self = .places
        case WanderToggle.emotion.rawValue: self = .emotion
        default: return nil
        }
    }
}

enum WanderOptions {
    static let writePlaces: [String] = [
        "Circular Quay", "Kirribilli", "Bondi", "Newtown", "Hyde Park", "Ultimo", "Redfern", "Ashfield", "Haymarket", "Maroubra", "Wolli Creek", "Randwick", "Darling Harbour", "Lavender Bay", "Brighton Le Sands", "Parramatta", "Campbelltown", "Bankstown"
    ]
}
