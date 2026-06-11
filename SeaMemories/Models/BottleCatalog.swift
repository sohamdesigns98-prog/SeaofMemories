//
//  BottleCatalog.swift
//  SeaMemories
//
//  Updated bottle illustrations in Assets.xcassets (bottle_01 … bottle_09).
//

import Foundation

enum BottleCatalog {
    static let assetNames: [String] = (1...9).map { String(format: "bottle_%02d", $0) }

    static var defaultAssetName: String { assetNames[0] }

    static func assetName(from rng: inout SeededGenerator) -> String {
        assetNames[Int(rng.next() % UInt64(assetNames.count))]
    }

    static func randomAsset() -> String {
        assetNames.randomElement() ?? defaultAssetName
    }

    static func orientation(
        from rng: inout SeededGenerator,
        maxRotation: Double,
        bias: Double = 0
    ) -> (rotation: Double, isFlipped: Bool) {
        let rotationSteps = UInt64(maxRotation * 20) + 1
        let rotation =
            Double(Int(rng.next() % rotationSteps)) / 10.0 - maxRotation + bias
        let isFlipped = rng.next() % 2 == 0
        return (rotation, isFlipped)
    }
}
