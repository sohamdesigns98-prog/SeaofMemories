//
//  Bottle.swift
//  SeaMemories
//
//  The core data model for a memory bottle. The infinite sea generates these
//  procedurally via `SeaWorld`; user-cast bottles are stored in `AppState`.
//

import CoreGraphics
import Foundation
import SwiftData

@Model
final class Bottle: Identifiable, Equatable {
    var id: UUID
    var assetName: String
    var title: String
    var body: String
    var tag: String
    /// Where the bottle note lives — mocked place label for Phase 2.
    var placeTag: String

    /// Horizontal world coordinate, in points.
    var x: CGFloat
    /// Vertical world coordinate, in points.
    var y: CGFloat
    /// Rotation in degrees applied to the bottle illustration.
    var rotation: Double
    /// Horizontal mirror for varied drift orientation.
    var isFlipped: Bool
    /// Visual scale multiplier applied to the base bottle frame.
    var scale: CGFloat
    var isSaved: Bool
    /// When the note was saved to the tidepool, if applicable.
    var savedAt: Date?

    init(
        id: UUID = UUID(),
        assetName: String,
        title: String,
        body: String,
        tag: String,
        x: CGFloat,
        y: CGFloat,
        rotation: Double = 0,
        isFlipped: Bool = false,
        scale: CGFloat = 1.0,
        isSaved: Bool = false,
        placeTag: String = "",
        savedAt: Date? = nil
    ) {
        self.id = id
        self.assetName = assetName
        self.title = title
        self.body = body
        self.tag = tag
        self.placeTag = placeTag
        self.x = x
        self.y = y
        self.rotation = rotation
        self.isFlipped = isFlipped
        self.scale = scale
        self.isSaved = isSaved
        self.savedAt = savedAt
    }
}

// MARK: - Preview helpers

extension Bottle {
    /// Cheap preview-only bottles. The real sea is built by `SeaWorld`.
    static var previewSamples: [Bottle] {
        [
            SeaWorld.bottle(forChunk: 0, 0),
            SeaWorld.bottle(forChunk: 1, 0),
            SeaWorld.bottle(forChunk: 0, 1),
            SeaWorld.bottle(forChunk: 1, 1),
            SeaWorld.bottle(forChunk: 2, 0),
            SeaWorld.bottle(forChunk: 2, 1)
        ].compactMap { $0 }
    }
}

@Model
final class TidepoolCollection: Identifiable {
    var id: UUID
    var name: String
    var bottleIDs: [UUID]
    var createdAt: Date

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.bottleIDs = []
        self.createdAt = Date()
    }
}
