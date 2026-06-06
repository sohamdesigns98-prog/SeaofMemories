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
//    static let shared = MemoryStore()

    static var all: [Memory] = []
    static func fillMemories() async
    {
        all = await FirestoreManager.fetchBottlesIntoMemories()
    }

    
//    memories = FirestoreManager.fetchBottlesIntoMemories()
}

enum MemoryPool {
//    var all: [Memory] = [
//        mem(
//            "The Ferry Home",
//            """
//            Every Friday, my dad used to take the ferry home from Circular Quay instead of the train, even though it took longer. He said the city looked kinder from the water.
//
//            After he passed, I avoided the harbour for almost a year. Then one evening, I missed my train and ended up walking toward the wharf without thinking. The ferry pulled away just as the Opera House lights came on, and for a second, I could almost hear him beside me saying, "See? Worth the detour."
//
//            I still take the ferry when I miss him. Not because it brings him back, exactly. But because it lets me sit with the version of myself who was loved by him.
//            """,
//            tag: "I miss this",
//            time: ["years ago", "now"],
//            place: ["open sea", "a place people miss"],
//            feeling: ["nostalgia", "comfort"]
//        ),
//        mem(
//            "Jacaranda Season",
//            """
//            We met under the jacarandas in Kirribilli, which always made the whole street look like it had been softened by a dream.
//
//            She used to collect the fallen flowers and press them into whatever book she was reading. I teased her for being dramatic, but secretly I loved it. She said some things were too beautiful to leave on the ground.
//
//            Years later, I found one of those flowers inside an old notebook. It had turned brown and paper-thin, but I remembered everything: her laugh, the purple on the pavement, the way she looked at me like I was something worth keeping.
//
//            We didn't last. But every spring, when the jacarandas bloom, I forgive us a little more.
//            """,
//            tag: "a first time",
//            time: ["first time", "years ago"],
//            place: ["somewhere familiar"],
//            feeling: ["bittersweet", "nostalgia"]
//        ),
//        mem(
//            "The Bench at Coogee",
//            """
//            Mum hated the sand but loved the sea. She would sit on the same bench at Coogee every Sunday morning with a takeaway coffee, complaining about the wind while refusing to leave.
//
//            When she got sick, we came less often. Then not at all.
//
//            The first time I returned after the funeral, someone else was sitting on her bench. I felt ridiculous for being upset, like grief had made me territorial over public furniture.
//
//            So I sat on the grass instead. I watched the waves fold into themselves again and again, and I realised Mum never loved that bench because it was hers. She loved it because it reminded her that everything keeps moving.
//
//            Even when you don't want it to.
//            """,
//            tag: "I miss this",
//            time: ["years ago", "now"],
//            place: ["open sea", "a place people miss"],
//            feeling: ["nostalgia", "calm", "comfort"]
//        ),
//        mem(
//            "The Apartment Above Newtown",
//            """
//            Our first apartment was above a Thai restaurant on King Street. The windows rattled when buses passed, the shower only worked when it felt generous, and the whole place smelled faintly of basil and rain.
//
//            We were broke, always tired, and convinced we were building a life.
//
//            On hot nights, we'd sit on the floor because we didn't own a proper couch yet. We'd eat noodles from the containers and talk about the future like it was a place we could move into if we just loved each other hard enough.
//
//            We don't speak anymore. But sometimes when I pass that building, I look up at the window and feel grateful for those two kids. They had no idea what they were doing.
//
//            But they were trying.
//            """,
//            tag: "a first time",
//            time: ["first time", "years ago"],
//            place: ["old street", "somewhere familiar"],
//            feeling: ["nostalgia", "bittersweet"]
//        ),
//        mem(
//            "The Birthday Call",
//            """
//            My brother used to call me every year on my birthday at exactly 8:12am, because that was the time I was born. He never said anything sentimental. Usually just, "Still alive?" and then he'd laugh before I could answer.
//
//            The first birthday after he died, I walked through Hyde Park with my phone in my hand, waiting for something impossible.
//
//            At 8:12, the phone stayed silent.
//
//            But a magpie landed near the path and tilted its head at me like it had something to say. I started laughing and crying at the same time, right there under the fig trees.
//
//            Now I go back every year. I don't believe the magpie was him. Not really.
//
//            But I like that grief sometimes has a sense of humour.
//            """,
//            tag: "I miss this",
//            time: ["years ago", "now"],
//            place: ["near me", "somewhere familiar"],
//            feeling: ["bittersweet", "nostalgia"]
//        ),
//        mem(
//            "Rain at Town Hall",
//            """
//            We said goodbye outside Town Hall Station in the rain. Not movie rain. Sydney rain. Chaotic, sideways, impossible to look graceful in.
//
//            He was moving to Melbourne. I said I was happy for him because I didn't know how to say, "Please choose me instead."
//
//            He hugged me for too long. Or maybe not long enough. I still can't decide.
//
//            For months after, every time it rained in the city, I thought about that moment. How close I came to saying something honest. How strange it is that entire lives can bend around sentences we never speak.
//
//            I hope he was happy there. I really do.
//
//            But sometimes, when the sky opens over George Street, I still wonder.
//            """,
//            tag: "a goodbye",
//            time: ["rainy day", "years ago"],
//            place: ["near me", "bus stop"],
//            feeling: ["bittersweet", "calm"]
//        ),
//        mem(
//            "The Blue Mountains Detour",
//            """
//            After my breakup, my best friend showed up at my door with two coffees and said, "We're going somewhere with trees."
//
//            We caught the train from Central to the Blue Mountains without a plan. I spent most of the ride staring out the window, pretending I was fine. She didn't force me to talk. She just handed me tissues before I admitted I needed them.
//
//            At Echo Point, the air felt colder and cleaner than anything I had felt in months. I cried looking at the Three Sisters, which felt dramatic, but my friend only said, "Good. Let the mountains have some of it."
//
//            I think that was the day I started coming back to myself.
//
//            Not all at once. Just enough to notice the view.
//            """,
//            tag: "something small",
//            time: ["years ago"],
//            place: ["somewhere far"],
//            feeling: ["calm", "comfort"]
//        ),
//        mem(
//            "The Cake Shop in Ashfield",
//            """
//            My grandmother used to take me to a cake shop in Ashfield after school. She always ordered a vanilla slice and then pretended she was only having "one bite," which somehow meant half of mine too.
//
//            Her English was never perfect, and my childhood patience was worse. I used to get embarrassed when she mixed up words. Now I would give anything to hear her mispronounce "cappuccino" again.
//
//            The shop changed owners years ago. The tables are different. The vanilla slice doesn't taste the same.
//
//            But once, I sat by the window and caught myself cutting the pastry the way she taught me: carefully, so the custard wouldn't spill everywhere.
//
//            Memory lives in the hands, I think.
//            """,
//            tag: "I miss this",
//            time: ["years ago", "first time"],
//            place: ["somewhere familiar"],
//            feeling: ["nostalgia", "comfort"]
//        ),
//        mem(
//            "Sunday at Paddy's Markets",
//            """
//            When I was little, Sunday meant Paddy's Markets. Dad would bargain badly, Mum would pretend not to know us, and I would trail behind carrying fruit I was too small to carry.
//
//            The best part was always the ride home. The car smelled like mangoes, coriander, and plastic bags. Mum would pass pieces of lychee to the back seat, and Dad would hum along to songs he didn't know the words to.
//
//            I didn't understand then that we didn't have much money. I only knew the boot was full, my parents were laughing, and the city felt generous.
//
//            Now when I walk through Haymarket, I still feel that old kind of richness.
//
//            The kind that has nothing to do with having enough, and everything to do with being together.
//            """,
//            tag: "something small",
//            time: ["years ago", "first time"],
//            place: ["near me", "somewhere familiar"],
//            feeling: ["nostalgia", "comfort", "wonder"]
//        ),
//        mem(
//            "The Last Swim",
//            """
//            My grandfather swam at Bondi Icebergs every winter morning until he was eighty-two. He said cold water kept a person honest.
//
//            The last time I went with him, he moved slowly down the steps, one hand on the rail, pretending not to need help. I offered anyway. He gave me that look — the one that meant love, pride, and annoyance all at once.
//
//            After the swim, we sat wrapped in towels, watching the ocean throw itself against the pool wall. He told me, very casually, that he wasn't afraid of dying. "I've had enough breakfasts by the sea," he said.
//
//            I didn't know what to do with that sentence then.
//
//            I do now.
//            """,
//            tag: "a goodbye",
//            time: ["years ago"],
//            place: ["open sea"],
//            feeling: ["bittersweet", "calm"]
//        ),
//        mem(
//            "The Voice Note",
//            """
//            She used to send me voice notes while walking along Glebe Foreshore. Half the time, I couldn't hear her properly because of the wind, but I saved them all.
//
//            After we broke up, I deleted our photos first. Then the messages. But I couldn't delete the voice notes. Her laugh lived there. The tiny pauses. The way she said my name when she was distracted by a dog or a sunset.
//
//            One evening, I played one by accident while walking the same path. For a moment, past and present folded into each other, and there she was again, walking beside me in the wind.
//
//            I deleted it after that.
//
//            Not because I stopped loving her.
//
//            Because I finally wanted to hear the world as it was.
//            """,
//            tag: "a goodbye",
//            time: ["years ago", "now"],
//            place: ["open sea", "somewhere familiar"],
//            feeling: ["bittersweet", "nostalgia"]
//        ),
//        mem(
//            "The Empty Seat at the SCG",
//            """
//            My father explained cricket to me every summer, and every summer I forgot the rules just enough for him to explain them again.
//
//            We always sat in the same section at the SCG. He brought sandwiches wrapped in foil and acted offended by stadium prices, even though he secretly loved buying chips at halftime.
//
//            The first match I went to without him, I bought two tickets out of habit. I told myself it was a mistake, but I knew it wasn't.
//
//            The seat beside me stayed empty the whole afternoon.
//
//            Some people inherit jewellery. Some inherit houses. I inherited a love for a game I barely understand, and the ache of turning to explain something to someone who is no longer there.
//            """,
//            tag: "I miss this",
//            time: ["years ago", "now"],
//            place: ["somewhere familiar"],
//            feeling: ["nostalgia", "bittersweet"]
//        ),
//        mem(
//            "Late Night at Darling Harbour",
//            """
//            At nineteen, Darling Harbour felt glamorous. We'd go there after shifts, still smelling like coffee and fryer oil, and sit by the water pretending we weren't exhausted.
//
//            My friends and I made huge promises there. We would travel together. Start businesses. Never become boring. Never lose touch.
//
//            Of course, life did what life does. People moved. Fell in love. Fell apart. Became tired in different cities.
//
//            Last week, one of them sent an old photo of us by the harbour, all bad hair and bright faces. I stared at it longer than I expected.
//
//            We didn't keep every promise.
//
//            But for a while, under those city lights, we really believed we would.
//
//            And that counts for something.
//            """,
//            tag: "a first time",
//            time: ["late night", "first time", "years ago"],
//            place: ["open sea", "near me"],
//            feeling: ["nostalgia", "wonder"]
//        ),
//        mem(
//            "The Opal Card",
//            """
//            He kept my spare Opal card in his wallet because I was always forgetting mine. It became one of those tiny intimacies you don't notice until they're gone.
//
//            After we separated, he mailed it back in a plain envelope. No note. Just the card.
//
//            I found myself crying over it at the kitchen table, which felt absurd. It was plastic. It had twelve dollars and forty cents on it. But it had lived in his pocket. It had moved through the city with him. It had been part of the small machinery of us.
//
//            I still use it sometimes.
//
//            Not because I need to.
//
//            Because some things carry more than balance.
//            """,
//            tag: "something small",
//            time: ["now", "years ago"],
//            place: ["near me", "bus stop"],
//            feeling: ["bittersweet", "nostalgia"]
//        ),
//        mem(
//            "Lavender Bay at Dusk",
//            """
//            I found Lavender Bay by accident during the worst year of my life.
//
//            I had been walking with no destination, the way you do when home feels too small for your sadness. The sky was turning peach over the harbour, and the city looked impossibly gentle from across the water.
//
//            I sat there until the lights came on.
//
//            Nothing was fixed when I stood up. The person I loved was still gone. The future was still uncertain. My chest still hurt.
//
//            But for the first time in weeks, I wanted to see tomorrow's sky.
//
//            That felt like enough.
//            """,
//            tag: "I noticed this",
//            time: ["late night", "now"],
//            place: ["open sea"],
//            feeling: ["calm", "wonder"]
//        )
//    ]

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
