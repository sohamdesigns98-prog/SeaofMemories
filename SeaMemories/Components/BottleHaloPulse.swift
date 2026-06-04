//
//  BottleHaloPulse.swift
//  SeaMemories
//
//  Breathing intensity loop for the focused bottle line-art halo.
//

import Foundation

enum BottleHaloPulse {
    /// Oscillates ~0.72…1.0 — multiply with base focus halo intensity (~1.8s period).
    static func multiplier(at time: TimeInterval, phase: Double = 0) -> CGFloat {
        let t = time + phase * 4.0
        let wave = sin(t * 1.75)
        return 0.86 + 0.14 * CGFloat(wave)
    }
}
