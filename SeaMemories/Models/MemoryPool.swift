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

    /// Memories shaped by wander tuning. Falls back to all when `allowFallback` and no matches.
    static func memories(
        from memories: [Memory],
        for selection: WanderSelection?,
        allowFallback: Bool = true
    ) -> [Memory] {
        print("started memories()")
        guard let selection else { return memories }
        print("passed through guard")
        
        var filtered: [Memory] = []
        
        for memory in memories
        {
            print()
            print()
            print("time = \(memory.timeTags), emotion = \(memory.feelingTags), place = \(memory.placeTags)")
            print(["\(selection.detailLabel)"])
            
            switch selection
            {
                case .surprise:
                    filtered.append(memory)
                case .emotion:
                if (memory.feelingTags[0].uppercased() == "\(selection.detailLabel.uppercased())")
                    {
                        filtered.append(memory)
                        print("this has been added!")
                    }
                case .time:
                    if (memory.timeTags == ["\(selection.detailLabel)"])
                    {
                        filtered.append(memory)
                        print("this has been added!")
                    }
                case .place:
                    if (memory.placeTags == ["\(selection.detailLabel)"])
                    {
                        filtered.append(memory)
                        print("this has been added!")
                    }
            }
            
        }

        print("ts is how many memories are in filtered: \(filtered.count)")
        for memory in filtered
        {
            print(memory.feelingTags)
        }

        if filtered.isEmpty, allowFallback {
            return memories
        }
        
        return filtered
    }

    private static func matchesTime(_ memory: Memory, year: String) -> Bool {
        let haystack = "\(memory.title) \(memory.body) \(memory.tag)".lowercased()
        if haystack.contains(year) { return true }
        switch year {
        case "2016", "2017", "2018", "2019":
            return memory.timeTags.contains("years ago") || memory.timeTags.contains("first time")
        case "2020", "2021", "2022":
            return memory.timeTags.contains("years ago")
        case "2023", "2024", "2025", "2026":
            return memory.timeTags.contains("now") || memory.timeTags.contains("late night")
        default:
            return !memory.timeTags.isEmpty
        }
    }

    private static func matchesEmotion(_ memory: Memory, emotion: String) -> Bool {
        if memory.feelingTags.contains(where: { $0.lowercased() == emotion }) {
            return true
        }
        let haystack = "\(memory.title) \(memory.body) \(memory.tag)".lowercased()
        switch emotion {
        case "fear":
            return haystack.contains("uncertain") || haystack.contains("goodbye") || haystack.contains("miss")
        case "nostalgia":
            return memory.feelingTags.contains("nostalgia") || memory.tag.lowercased().contains("miss")
        case "joy":
            return memory.feelingTags.contains("joy") || memory.tag.contains("small") || haystack.contains("laugh")
        case "sadness":
            return memory.feelingTags.contains("bittersweet") || haystack.contains("sick") || haystack.contains("gone")
        case "love":
            return memory.feelingTags.contains("comfort") || haystack.contains("loved") || haystack.contains("people")
        case "wonder":
            return memory.feelingTags.contains("wonder") || haystack.contains("gentle") || haystack.contains("noticed")
        default:
            return false
        }
    }

    private static func matchesPlace(_ memory: Memory, place: PlaceOption) -> Bool {
        let name = place.name.lowercased()
        let haystack = "\(memory.title) \(memory.body) \(memory.tag)".lowercased()
        if haystack.contains(name) { return true }

        switch place.name {
        case "Sydney Opera House":
            return haystack.contains("opera") || haystack.contains("harbour")
        case "Circular Quay":
            return haystack.contains("quay") || haystack.contains("ferry")
        case "Bondi Beach", "Manly Beach", "Maroubra Beach":
            return haystack.contains("beach") || haystack.contains("sand") || haystack.contains("swim")
        case "Darling Harbour":
            return haystack.contains("harbour") || haystack.contains("water")
        case "The Rocks":
            return haystack.contains("rocks") || haystack.contains("laneway")
        case "Sydney Harbour Bridge":
            return haystack.contains("bridge") || haystack.contains("harbour")
        case "Royal Botanic Garden", "Hyde Park":
            return haystack.contains("garden") || haystack.contains("park") || haystack.contains("green")
        case "Central Station":
            return haystack.contains("station") || haystack.contains("train") || haystack.contains("goodbye")
        case "Newtown":
            return haystack.contains("newtown") || haystack.contains("king street")
        case "Redfern":
            return haystack.contains("redfern")
        case "Glebe Market":
            return haystack.contains("glebe") || haystack.contains("market")
        case "Kirribilli", "Lavender Bay":
            return haystack.contains("kirribilli") || haystack.contains("lavender") || haystack.contains("bay")
        case "Parramatta":
            return haystack.contains("parramatta") || haystack.contains("west")
        case "Haymarket":
            return haystack.contains("market") || haystack.contains("chinatown")
        default:
            return memory.placeTags.contains(where: { haystack.contains($0.lowercased()) })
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
