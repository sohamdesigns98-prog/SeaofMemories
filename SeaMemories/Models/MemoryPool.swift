//
//  MemoryPool.swift
//  SeaMemories
//
//  Curated memories the procedural sea draws from. Each memory carries wander
//  metadata (time, place, feeling) so the sea can reflect how the user chose
//  to wander.
//

import Foundation

struct Memory: Equatable {
    let title: String
    let body: String
    let tag: String
    let timeTags: [String]
    let placeTags: [String]
    let feelingTags: [String]
}

@Observable
final class MemoryStore
{
    static var all: [Memory] = []
    static var bottleCount: Int = 0
    static func fillMemories() async
    {
        all = await FirestoreManager.fetchBottlesIntoMemories()
        bottleCount = all.count
    }
    static func getCount() -> Int
    {
        bottleCount += 1
        return bottleCount
        
    }
}

enum MemoryPool {

    /// Memories matching the user's wander dimension (Time, Places, Emotion).
    static func memories(
            from memories: [Memory],
            for selection: WanderSelection?
        ) -> [Memory] {
            guard let selection else {
                return memories
            }
            switch selection {
            case .time:
                return memories.filter { !$0.timeTags.isEmpty }
            case .places:
                return memories.filter { !$0.placeTags.isEmpty }
            case .emotion:
                return memories.filter { !$0.feelingTags.isEmpty }
            }
        }
    

    // MARK: - Private

    static func mem(
        _ title: String,
        _ body: String,
        tag: String,
        time: [String],
        place: [String],
        feeling: [String]
    ) -> Memory {
        Memory(
            title: title,
            body: body,
            tag: tag,
            timeTags: time,
            placeTags: place,
            feelingTags: feeling
        )
    }
}
