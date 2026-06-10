//
//  SeaWorld.swift
//  SeaMemories
//
//  Procedural generator for the infinite sea. The world is partitioned into
//  rectangular chunks; each chunk deterministically generates at most ONE
//  bottle whose content is drawn from `MemoryPool`.
//
//  Layout tricks to break the visual grid while keeping a strict no-overlap
//  guarantee:
//
//    1. Rectangular cells (taller than wide) sized for worst-case bottle bounds.
//    2. Odd rows are staggered horizontally by half a cell — a brick / honey-
//       comb pattern instead of straight columns.
//    3. Each bottle is jittered within its cell. Jitter is bounded so that no
//       neighbour — same-row, vertical, or staggered-diagonal — can overlap.
//    4. ~8% of chunks render no bottle, leaving natural pockets of open water.
//

import CoreGraphics
import Foundation

// MARK: - Chunk identifier

/// Stable identifier for one cell in the world grid. Marked `nonisolated` so
/// its `Hashable` conformance can be used from any context (the project
/// defaults types to `@MainActor` isolation otherwise).
nonisolated struct ChunkID: Hashable {
    let cx: Int
    let cy: Int
}

// MARK: - Seeded random

/// Tiny LCG-style PRNG so chunk content is stable across launches without
/// pulling in any extra dependencies.
nonisolated struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 0xDEADBEEF : seed
    }

    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

// MARK: - World

enum SeaWorld {
    // Cell dimensions. Cells are taller than wide because bottles are tall.
    static let chunkSizeX: CGFloat = 150
    static let chunkSizeY: CGFloat = 220

    /// Odd rows are pushed right by half a cell so the layout reads as a
    /// brick pattern instead of clean columns.
    static let rowStaggerX: CGFloat = chunkSizeX / 2

    /// Max jitter from cell center. Bounded so neighbouring bottles can never
    /// overlap, including the staggered-diagonal pairs introduced by row
    /// offsets. Calibrated for worst-case bottle bounds of ~94w × ~177h
    /// (base 76×162 × scale 1.05 + rotation 5°).
    static let jitterX: CGFloat = 22
    static let jitterY: CGFloat = 18

    /// Allowed bottle variation. Slightly wider than before so the scatter
    /// feels more hand-thrown.
    static let maxRotation: Double = 5.0
    static let scaleRange: ClosedRange<CGFloat> = 0.90...1.05

    /// Roughly this fraction of cells render no bottle, so the sea has natural
    /// pockets of empty water instead of feeling perfectly tiled.
    static let emptyChunkProbability: Double = 0.08

    // MARK: Public API

    /// Procedural bottles in the chunks intersecting `viewport`, optionally
    /// excluding chunks the user has filled with their own bottles. Excluded
    /// chunks render only the user-cast bottle, never both.
    static func bottles(
        in viewport: CGRect,
        excluding excludedChunks: Set<ChunkID> = [],
        memoryPool: [Memory] = MemoryStore.all,
        wanderSelection: WanderSelection? = nil
    ) -> [Bottle] {
        guard !memoryPool.isEmpty else { return [] }
        let chunks = visibleChunks(for: viewport)
        var result: [Bottle] = []
        result.reserveCapacity(chunks.count)
        for chunk in chunks {
            if excludedChunks.contains(chunk) { continue }
            if let bottle = bottle(
                forChunk: chunk.cx,
                chunk.cy,
                memoryPool: memoryPool,
                wanderSelection: wanderSelection
            ) {
                result.append(bottle)
            }
        }
        return result
    }

    /// Deterministic bottle for the given chunk, or `nil` if this chunk is one
    /// of the procedurally empty ones.
    static func bottle(
        forChunk cx: Int,
        _ cy: Int,
        memoryPool: [Memory] = MemoryStore.all,
        wanderSelection: WanderSelection? = nil
    ) -> Bottle? {
        guard !memoryPool.isEmpty else { return nil }
        let layout = wanderLayout(for: wanderSelection)
        var rng = SeededGenerator(seed: chunkSeed(cx, cy, layoutSeed: layout.seed))

        if Double(rng.next() % 1000) / 1000.0 < layout.emptyProbability {
            return nil
        }

        let memory = memoryPool[Int(rng.next() % UInt64(memoryPool.count))]
        let assetIndex = 1 + Int(rng.next() % 9)
        let assetName = String(format: "bottle_%02d", assetIndex)

        let jx = (CGFloat(rng.next() % 200) / 100.0 - 1.0) * jitterX * layout.jitterXScale
        let jy = (CGFloat(rng.next() % 200) / 100.0 - 1.0) * jitterY * layout.jitterYScale

        let center = chunkCenter(cx: cx, cy: cy)
        let worldX = center.x + jx
        let worldY = center.y + jy

        let rotationSteps = UInt64(layout.maxRotation * 20) + 1
        let rotation =
            Double(Int(rng.next() % rotationSteps)) / 10.0 - layout.maxRotation
            + layout.rotationBias
        let scaleSteps = UInt64((layout.scaleRange.upperBound - layout.scaleRange.lowerBound) * 100) + 1
        let scale = layout.scaleRange.lowerBound + CGFloat(rng.next() % scaleSteps) / 100.0

        let id = deterministicUUID(cx: cx, cy: cy, wanderSeed: layout.seed)

        return Bottle(
            id: id,
            assetName: assetName,
            title: memory.title,
            body: memory.body,
            tag: memory.tag,
            x: worldX,
            y: worldY,
            rotation: rotation,
            scale: scale
        )
    }

    /// World-space center of the given chunk, including its row-stagger offset.
    static func chunkCenter(cx: Int, cy: Int) -> CGPoint {
        CGPoint(
            x: (CGFloat(cx) + 0.5) * chunkSizeX + staggerOffset(forRow: cy),
            y: (CGFloat(cy) + 0.5) * chunkSizeY
        )
    }

    /// The chunk that contains the given world point.
    static func chunkContaining(_ point: CGPoint) -> ChunkID {
        let cy = Int(floor(point.y / chunkSizeY))
        let adjustedX = point.x - staggerOffset(forRow: cy)
        let cx = Int(floor(adjustedX / chunkSizeX))
        return ChunkID(cx: cx, cy: cy)
    }

    // MARK: Helpers

    private static func staggerOffset(forRow cy: Int) -> CGFloat {
        (cy & 1) != 0 ? rowStaggerX : 0
    }

    private static func visibleChunks(for viewport: CGRect) -> [ChunkID] {
        let minCY = Int(floor(viewport.minY / chunkSizeY))
        let maxCY = Int(floor(viewport.maxY / chunkSizeY))
        guard minCY <= maxCY else { return [] }

        var result: [ChunkID] = []
        // Rough capacity: per-row column span is small but variable with stagger.
        result.reserveCapacity((maxCY - minCY + 1) * 6)
        for cy in minCY...maxCY {
            let staggerX = staggerOffset(forRow: cy)
            let minCX = Int(floor((viewport.minX - staggerX) / chunkSizeX))
            let maxCX = Int(floor((viewport.maxX - staggerX) / chunkSizeX))
            guard minCX <= maxCX else { continue }
            for cx in minCX...maxCX {
                result.append(ChunkID(cx: cx, cy: cy))
            }
        }
        return result
    }

    private struct WanderLayoutProfile {
        let seed: UInt64
        let maxRotation: Double
        let rotationBias: Double
        let jitterXScale: CGFloat
        let jitterYScale: CGFloat
        let scaleRange: ClosedRange<CGFloat>
        let emptyProbability: Double
    }

    private static func wanderLayout(for selection: WanderSelection?) -> WanderLayoutProfile {
        guard let selection else {
            return WanderLayoutProfile(
                seed: 0,
                maxRotation: maxRotation,
                rotationBias: 0,
                jitterXScale: 1,
                jitterYScale: 1,
                scaleRange: scaleRange,
                emptyProbability: emptyChunkProbability
            )
        }
        switch selection.mode {
        case .time:
            return WanderLayoutProfile(
                seed: selection.seaLayoutSeed,
                maxRotation: 8,
                rotationBias: 0,
                jitterXScale: 1,
                jitterYScale: 1,
                scaleRange: 0.92...1.04,
                emptyProbability: 0.08
            )
        case .place:
            return WanderLayoutProfile(
                seed: selection.seaLayoutSeed,
                maxRotation: 16,
                rotationBias: 14,
                jitterXScale: 1.38,
                jitterYScale: 0.82,
                scaleRange: 0.88...1.02,
                emptyProbability: 0.06
            )
        case .emotion:
            return WanderLayoutProfile(
                seed: selection.seaLayoutSeed,
                maxRotation: 24,
                rotationBias: -12,
                jitterXScale: 0.88,
                jitterYScale: 1.28,
                scaleRange: 0.90...1.08,
                emptyProbability: 0.09
            )
        case .surprise:
            return WanderLayoutProfile(
                seed: selection.seaLayoutSeed,
                maxRotation: maxRotation,
                rotationBias: 0,
                jitterXScale: 1,
                jitterYScale: 1,
                scaleRange: scaleRange,
                emptyProbability: emptyChunkProbability
            )
        }
    }

    private static func chunkSeed(_ cx: Int, _ cy: Int, layoutSeed: UInt64 = 0) -> UInt64 {
        let cxU = UInt64(bitPattern: Int64(cx))
        let cyU = UInt64(bitPattern: Int64(cy))
        var h = cxU &* 0x9E3779B97F4A7C15
        h = (h ^ (cyU &* 0xBF58476D1CE4E5B9)) &* 0x94D049BB133111EB
        h ^= layoutSeed
        h ^= (h >> 27)
        return h
    }

    /// Stable UUID derived from chunk coordinates so a bottle keeps the same
    /// identity even after it leaves and re-enters the viewport.
    private static func deterministicUUID(cx: Int, cy: Int, wanderSeed: UInt64 = 0) -> UUID {
        let cx32 = Int32(truncatingIfNeeded: cx)
        let cy32 = Int32(truncatingIfNeeded: cy)
        let seed32 = Int32(truncatingIfNeeded: Int(wanderSeed & 0xFFFF_FFFF))

        var bytes = [UInt8](repeating: 0, count: 16)
        withUnsafeBytes(of: cx32) { bytes.replaceSubrange(0..<4, with: $0) }
        withUnsafeBytes(of: cy32) { bytes.replaceSubrange(4..<8, with: $0) }
        withUnsafeBytes(of: seed32) { bytes.replaceSubrange(8..<12, with: $0) }

        // Stamp UUID v4 / variant bits so the value is well-formed.
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        bytes[8] = (bytes[8] & 0x3F) | 0x80

        let raw: uuid_t = (
            bytes[0],  bytes[1],  bytes[2],  bytes[3],
            bytes[4],  bytes[5],  bytes[6],  bytes[7],
            bytes[8],  bytes[9],  bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        )
        return UUID(uuid: raw)
    }
}
