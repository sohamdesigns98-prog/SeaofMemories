//
//  OceanSwimMotion.swift
//  SeaMemories
//
//  Phase-offset sine drift so bottles feel like they are floating in current.
//

import CoreGraphics
import Foundation

enum OceanSwimMotion {
    struct Sample {
        var x: CGFloat
        var y: CGFloat
        var rotation: Double
    }

    /// `phase` should be 0...1 per bottle for desynced motion.
    static func sample(
        at time: TimeInterval,
        phase: Double,
        verticalScale: CGFloat = 1,
        horizontalScale: CGFloat = 1,
        rotationScale: Double = 1
    ) -> Sample {
        let p = time + phase * 12.0
        let y = CGFloat(sin(p * 0.9)) * 5.5 * verticalScale
        let x = CGFloat(sin(p * 0.65 + 1.35)) * 4 * horizontalScale
        let rotation = sin(p * 0.52 + 0.75) * 3.2 * rotationScale
        return Sample(x: x, y: y, rotation: rotation)
    }
}
