//
//  Wander.swift
//  SeaMemories
//
//  How the user tunes the sea before entering — time, place, or emotion.
//

import CoreGraphics
import Foundation

enum WanderMode: Equatable, Hashable {
    case time
    case place
    case emotion
    case surprise
}

struct PlaceOption: Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let bottleCount: Int
    let moodSummary: String
    let distanceKm: Double
    let isOpenSea: Bool

    init(
        id: UUID = UUID(),
        name: String,
        bottleCount: Int,
        moodSummary: String,
        distanceKm: Double = 1.8,
        isOpenSea: Bool = false
    ) {
        self.id = id
        self.name = name
        self.bottleCount = bottleCount
        self.moodSummary = moodSummary
        self.distanceKm = distanceKm
        self.isOpenSea = isOpenSea
    }
}

enum WanderSelection: Equatable, Hashable {
    case time(String)
    case place(PlaceOption)
    case emotion(String)
    case surprise

    var mode: WanderMode {
        switch self {
        case .time:      return .time
        case .place:     return .place
        case .emotion:   return .emotion
        case .surprise:  return .surprise
        }
    }

    var detailLabel: String {
        switch self {
        case .time(let year):        return year
        case .place(let place):      return place.name
        case .emotion(let emotion):  return emotion
        case .surprise:              return "Just Wander"
        }
    }

    var seaSubtitle: String {
        return " "
        /*
        switch self {
        case .time(let year):
            return "drifting through \(year)"
        case .place(let place):
            if place.isOpenSea { return "open sea" }
            return "\(place.name) shore"
        case .emotion(let emotion):
            return "following \(emotion)"
        case .surprise:
            return "every bottle"
        }
         */
    }

    var wanderingBasedOnMessage: String {
        switch mode {
        case .time:      return "wandering based on time"
        case .place:     return "wandering based on place"
        case .emotion:   return "wandering based on emotion"
        case .surprise:  return "wandering with no filter"
        }
    }

    var seaLayoutSeed: UInt64 {
        switch mode {
        case .time:      return 0x74696D655F736561
        case .place:     return 0x706C616365735F73
        case .emotion:   return 0x656D6F74696F6E5F
        case .surprise:  return 0x7375727072697365
        }
    }

    var defaultSeaCameraOffset: CGSize {
        switch mode {
        case .time:      return .zero
        case .place:     return CGSize(width: 90, height: -50)
        case .emotion:   return CGSize(width: -70, height: 65)
        case .surprise:  return .zero
        }
    }

    var illustrationName: String {
        switch mode {
        case .time:      return WanderToggle.time.rawValue
        case .place:     return WanderToggle.places.rawValue
        case .emotion:   return WanderToggle.emotion.rawValue
        case .surprise:  return WanderToggle.surpriseMe.rawValue
        }
    }
}

enum WanderToggle: String, CaseIterable, Identifiable {
    case time = "Time"
    case places = "Places"
    case emotion = "Emotion"
    case surpriseMe = "surprise"

    var id: String { rawValue }
    var imageName: String { rawValue }

    var label: String {
        switch self {
        case .surpriseMe: return "Just Wander"
        default:          return rawValue
        }
    }

    var mode: WanderMode {
        switch self {
        case .time:       return .time
        case .places:     return .place
        case .emotion:    return .emotion
        case .surpriseMe: return .surprise
        }
    }

    var defaultSelection: WanderSelection {
        WanderCatalog.defaultSelection(for: mode)
    }
}

enum WanderCatalog {
    static let years: [String] = [
        "2016", "2017", "2018", "2019", "2020",
        "2021", "2022", "2023", "2024", "2025", "2026"
    ]

    static let emotions: [String] = [
        "fear", "nostalgia", "joy", "sadness", "love", "wonder"
    ]

    static let defaultYear = "2024"
    static let defaultEmotion = "nostalgia"

    static let openSea = PlaceOption(
        name: "Open Sea",
        bottleCount: 0,
        moodSummary: "let bottles drift freely",
        isOpenSea: true
    )

    static let popularShores: [PlaceOption] = [
        PlaceOption(name: "Sydney Opera House", bottleCount: 42, moodSummary: "mostly wonder"),
        PlaceOption(name: "Circular Quay", bottleCount: 38, moodSummary: "mostly waiting"),
        PlaceOption(name: "Bondi Beach", bottleCount: 36, moodSummary: "mostly joy"),
        PlaceOption(name: "Darling Harbour", bottleCount: 34, moodSummary: "mostly excitement"),
        PlaceOption(name: "The Rocks", bottleCount: 31, moodSummary: "mostly nostalgia"),
        PlaceOption(name: "Sydney Harbour Bridge", bottleCount: 29, moodSummary: "mostly courage"),
        PlaceOption(name: "Royal Botanic Garden", bottleCount: 27, moodSummary: "mostly calm"),
        PlaceOption(name: "Hyde Park", bottleCount: 25, moodSummary: "quiet comfort"),
    ]

    static let everydayShores: [PlaceOption] = [
        PlaceOption(name: "Central Station", bottleCount: 33, moodSummary: "mostly goodbyes"),
        PlaceOption(name: "Newtown", bottleCount: 30, moodSummary: "nostalgia, first times, 3am"),
        PlaceOption(name: "Redfern", bottleCount: 24, moodSummary: "mostly change"),
        PlaceOption(name: "Glebe Market", bottleCount: 23, moodSummary: "mostly bittersweet"),
        PlaceOption(name: "Kirribilli", bottleCount: 21, moodSummary: "mostly longing"),
        PlaceOption(name: "Lavender Bay", bottleCount: 20, moodSummary: "mostly softness"),
        PlaceOption(name: "Manly Beach", bottleCount: 22, moodSummary: "mostly freedom"),
        PlaceOption(name: "Parramatta", bottleCount: 19, moodSummary: "mostly becoming"),
        PlaceOption(name: "Haymarket", bottleCount: 18, moodSummary: "mostly restless"),
        PlaceOption(name: "Maroubra Beach", bottleCount: 17, moodSummary: "mostly release"),
    ]

    static var allPlaces: [PlaceOption] {
        popularShores + everydayShores
    }

    /// All selectable place shores in wander flow.
    static var mockPlaces: [PlaceOption] { allPlaces }

    static var defaultPlace: PlaceOption { popularShores[0] }

    static func timeMicrocopy(for year: String) -> String {
        switch year {
        case "2016":
            return "Older notes from beginnings and almost-forgotten places."
        case "2020":
            return "Notes from a strange, paused kind of year."
        case "2023":
            return "Recent enough to still feel close."
        default:
            return "Bottle notes from this year will surface first."
        }
    }

    static func emotionMicrocopy(for emotion: String) -> String {
        switch emotion {
        case "fear":
            return "Notes about uncertainty, courage, and what people never said."
        case "nostalgia":
            return "Notes that feel like old light and remembered places."
        case "joy":
            return "Small bright moments people wanted to keep."
        case "sadness":
            return "Quiet notes from softer, heavier days."
        case "love":
            return "Notes about people, places, and moments that stayed."
        case "wonder":
            return "Notes that made the ordinary feel strange."
        default:
            return "Follow this feeling into the sea."
        }
    }

    static func defaultSelection(for mode: WanderMode) -> WanderSelection {
        switch mode {
        case .time:      return .time(defaultYear)
        case .place:     return .place(defaultPlace)
        case .emotion:   return .emotion(defaultEmotion)
        case .surprise:  return .surprise
        }
    }
}

enum WanderOptions {
    static let writePlaces: [String] = [
        "somewhere nearby",
        "open sea",
        "library steps",
        "bus stop",
        "old street"
    ]
}
