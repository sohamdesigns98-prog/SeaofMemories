//
//  BottleDocument.swift
//  SeaMemories
//
//  Firestore document shape for public cast bottles and denormalized saves.
//

import CoreGraphics
import Foundation

struct BottleDocument: Codable, Equatable {
    var id: String
    var authorId: String
    var title: String
    var body: String
    var tag: String
    var placeTag: String
    var assetName: String
    var worldX: Double
    var worldY: Double
    var rotation: Double
    var scale: Double
    var wanderTime: [String]
    var wanderPlace: [String]
    var wanderFeeling: [String]
    var isPublic: Bool
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case authorId
        case title
        case body
        case tag
        case placeTag
        case assetName
        case worldX
        case worldY
        case rotation
        case scale
        case wanderTime
        case wanderPlace
        case wanderFeeling
        case isPublic
        case createdAt
    }

    func toBottle(isSaved: Bool = false) -> Bottle {
        Bottle(
            id: UUID(uuidString: id) ?? UUID(),
            assetName: assetName,
            title: title,
            body: body,
            tag: tag,
            x: CGFloat(worldX),
            y: CGFloat(worldY),
            rotation: rotation,
            scale: CGFloat(scale),
            isSaved: isSaved,
            placeTag: placeTag
        )
    }

    static func from(
        bottle: Bottle,
        authorId: String,
        wanderSelection: WanderSelection? = nil
    ) -> BottleDocument {
        BottleDocument(
            id: bottle.id.uuidString,
            authorId: authorId,
            title: bottle.title,
            body: bottle.body,
            tag: bottle.tag,
            placeTag: bottle.placeTag,
            assetName: bottle.assetName,
            worldX: Double(bottle.x),
            worldY: Double(bottle.y),
            rotation: bottle.rotation,
            scale: Double(bottle.scale),
            wanderTime: wanderTags(for: .time, selection: wanderSelection, bottle: bottle),
            wanderPlace: wanderTags(for: .place, selection: wanderSelection, bottle: bottle),
            wanderFeeling: wanderTags(for: .emotion, selection: wanderSelection, bottle: bottle),
            isPublic: true,
            createdAt: Date()
        )
    }

    private static func wanderTags(
        for dimension: WanderMode,
        selection: WanderSelection?,
        bottle: Bottle
    ) -> [String] {
        guard selection?.mode == dimension else { return [] }
        switch dimension {
        case .time:
            if case .time(let year) = selection { return [year] }
            return ["now"]
        case .place:
            if case .place(let place) = selection { return [place.name] }
            return bottle.placeTag.isEmpty ? ["open sea"] : [bottle.placeTag]
        case .emotion:
            if case .emotion(let emotion) = selection { return [emotion] }
            return [bottle.tag]
        case .surprise:
            return []
        }
    }
}

struct SavedBottleDocument: Codable, Equatable {
    var bottleId: String
    var savedAt: Date
    var title: String
    var body: String
    var tag: String
    var placeTag: String
    var assetName: String

    func toBottle() -> Bottle {
        Bottle(
            id: UUID(uuidString: bottleId) ?? UUID(),
            assetName: assetName,
            title: title,
            body: body,
            tag: tag,
            x: 0,
            y: 0,
            rotation: 0,
            scale: 1,
            isSaved: true,
            placeTag: placeTag
        )
    }

    static func from(bottle: Bottle) -> SavedBottleDocument {
        SavedBottleDocument(
            bottleId: bottle.id.uuidString,
            savedAt: Date(),
            title: bottle.title,
            body: bottle.body,
            tag: bottle.tag,
            placeTag: bottle.placeTag,
            assetName: bottle.assetName
        )
    }
}
