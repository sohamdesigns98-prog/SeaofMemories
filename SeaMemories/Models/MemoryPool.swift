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

enum MemoryPool {
    static let all: [Memory] = [
        mem("The Bar in Newtown",
            "We sat by the window and watched it rain on King Street. You laughed at something I said and I forgot the rest of the night, but not that.",
            tag: "a goodbye", time: ["late night", "rainy day"], place: ["somewhere familiar"], feeling: ["bittersweet", "nostalgia"]),
        mem("A Rainy Tuesday",
            "I missed the bus on purpose just to keep walking. The puddles felt like little mirrors of a sky I wasn't ready to leave yet.",
            tag: "a rainy day", time: ["rainy day", "now"], place: ["open sea"], feeling: ["calm", "wonder"]),
        mem("The Walk Home",
            "Streetlights flickered like they were breathing with me. I called no one. I just listened to my own footsteps and felt strangely full.",
            tag: "something small", time: ["late night", "now"], place: ["somewhere familiar"], feeling: ["calm", "comfort"]),
        mem("Garlic Bread",
            "She made it from scratch and it tasted like Sundays. We ate it standing up in the kitchen and it was the best meal of the year.",
            tag: "I noticed this", time: ["now"], place: ["somewhere familiar"], feeling: ["comfort", "nostalgia"]),
        mem("Almost Goodbye",
            "I almost said it at the airport. I didn't. The plane took off without the sentence and I've been carrying it ever since.",
            tag: "a goodbye", time: ["years ago"], place: ["somewhere far"], feeling: ["bittersweet"]),
        mem("First Snow",
            "I was nine. I pressed my whole hand to the window and the cold went all the way down to my elbow. I thought the world was making a secret just for me.",
            tag: "a first time", time: ["first time", "years ago"], place: ["somewhere familiar"], feeling: ["wonder"]),
        mem("The Yellow Kitchen",
            "My grandmother's kitchen smelled like cinnamon and old tea. I miss the way the light landed on the counter at four o'clock.",
            tag: "I miss this", time: ["years ago"], place: ["a place people miss", "somewhere familiar"], feeling: ["nostalgia"]),
        mem("Nothing Happened",
            "We just sat. The kettle boiled twice because I forgot it. Nothing happened. It's still one of the best afternoons I've had.",
            tag: "something small", time: ["now"], place: ["somewhere familiar"], feeling: ["calm", "comfort"]),
        mem("Bridge at Dusk",
            "The sky went pink and then orange and then a colour I don't have a name for. I stayed until I was the only one left on the bridge.",
            tag: "I noticed this", time: ["late night"], place: ["open sea"], feeling: ["wonder", "calm"]),
        mem("The Dog at the Window",
            "Every morning, the same dog watched me leave. I don't know whose he was. I think about him more than I'd admit.",
            tag: "I noticed this", time: ["now"], place: ["near me"], feeling: ["comfort", "strange"]),
        mem("Cold Hands",
            "You took my hands and held them between yours like they were something fragile. We didn't speak. The bus came and I almost didn't get on it.",
            tag: "a goodbye", time: ["late night", "rainy day"], place: ["bus stop"], feeling: ["bittersweet"]),
        mem("An Empty Pool",
            "The pool at the end of the summer was already turning brown. I dipped my toes in anyway. It felt like saying thank you to something.",
            tag: "something small", time: ["years ago"], place: ["somewhere familiar"], feeling: ["nostalgia", "calm"]),
        mem("The Last Train",
            "Just me and a man reading a paperback. He smiled when I sat down. We never spoke. I still hope his book was good.",
            tag: "something small", time: ["late night"], place: ["open sea"], feeling: ["calm", "strange"]),
        mem("Saturday Cartoons",
            "I haven't watched them in years, but I remember the cereal turning the milk pink and thinking that was the most magical thing in the world.",
            tag: "I miss this", time: ["years ago", "first time"], place: ["somewhere familiar"], feeling: ["nostalgia", "wonder"]),
        mem("Calling Home",
            "I called my mum from a payphone in a country she'd never been to. She cried. I pretended I wasn't crying too.",
            tag: "I miss this", time: ["years ago"], place: ["somewhere far"], feeling: ["bittersweet", "nostalgia"]),
        mem("The Pier",
            "We bought hot chips and walked to the end of the pier. The wind kept stealing them. We laughed until our cheeks hurt.",
            tag: "something small", time: ["now"], place: ["open sea", "near me"], feeling: ["comfort", "wonder"]),
        mem("Found Pen",
            "I found a pen on the train with someone's handwriting on the cap. I kept it for a year before I lost it again.",
            tag: "I noticed this", time: ["now"], place: ["open sea"], feeling: ["strange", "wonder"]),
        mem("A First Kiss",
            "We were standing under a streetlight and a moth kept circling us. I remember the moth more than the kiss, which feels wrong but isn't.",
            tag: "a first time", time: ["first time", "late night"], place: ["old street"], feeling: ["wonder", "bittersweet"]),
        mem("Quiet Library",
            "The librarian smiled at me every Thursday for two years. I never asked her name. I hope she's somewhere with good light.",
            tag: "I miss this", time: ["years ago"], place: ["library steps", "a place people miss"], feeling: ["nostalgia", "calm"]),
        mem("Burnt Toast",
            "Dad made breakfast every Sunday and the toast was always a little burnt. I'd give a lot for one more burnt slice.",
            tag: "I miss this", time: ["years ago"], place: ["somewhere familiar"], feeling: ["nostalgia", "comfort"]),
        mem("An Unsent Text",
            "I typed it out three times and deleted it three times. Then I went outside and the air was cold enough to feel like an answer.",
            tag: "a goodbye", time: ["late night", "now"], place: ["near me"], feeling: ["bittersweet", "calm"]),
        mem("Sand in the Car",
            "We never quite got the sand out. For months it was a tiny souvenir under our shoes, of a day I keep coming back to.",
            tag: "something small", time: ["years ago"], place: ["somewhere far", "open sea"], feeling: ["nostalgia"]),
        mem("Late Bus Home",
            "It rained the whole way and the windows fogged up. I drew a small heart with my finger and didn't wipe it off.",
            tag: "a rainy day", time: ["rainy day", "late night"], place: ["bus stop"], feeling: ["calm", "bittersweet"]),
        mem("First Apartment",
            "I sat on the floor and ate noodles from the pot. I didn't have a chair yet. It was the proudest I'd ever been.",
            tag: "a first time", time: ["first time", "now"], place: ["near me"], feeling: ["wonder", "comfort"]),
        mem("Songs in the Car",
            "He played me his favourite song twice in a row because I missed the chorus the first time. I learned it that week.",
            tag: "something small", time: ["now", "late night"], place: ["somewhere familiar"], feeling: ["comfort", "wonder"]),
        mem("Wet Sneakers",
            "I jumped in the puddle because no one was looking. My socks were wet for hours and I felt eight years old again.",
            tag: "a rainy day", time: ["rainy day", "first time"], place: ["open sea"], feeling: ["wonder", "comfort"]),
        mem("The Unmade Bed",
            "Some mornings I leave it unmade on purpose. It feels like leaving a small note for myself: you were here, you slept, that's enough.",
            tag: "I noticed this", time: ["now"], place: ["near me"], feeling: ["calm", "comfort"])
    ]

    /// Memories matching the user's wander selection. Returns the full pool for
    /// surprise or when no selection is set.
    static func memories(for selection: WanderSelection?) -> [Memory] {
        guard let selection else { return all }
        switch selection {
        case .feeling(let feeling):
            return all.filter { $0.feelingTags.contains(feeling) }
        case .time(let time):
            return all.filter { $0.timeTags.contains(time) }
        case .place(let place):
            return all.filter { $0.placeTags.contains(place) }
        case .surprise:
            return all
        }
    }

    // MARK: - Private

    private static func mem(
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
