# Sea of Bottle Notes — Prototype Build Plan

## Goal

Build a SwiftUI prototype based on the current Figma design.

The prototype should feel like a minimal illustrated memory object: bright blue sea/page, white hand-drawn bottle assets, quiet note reading, and simple emotional actions.

## Visual Direction

- Bright electric blue home background
- White hand-drawn bottle assets
- Warm off-white note reading screen
- Geist Mono for UI, note titles, note body, and buttons
- Caveat for handwritten title/accent text
- No navigation bars
- No tab bars
- No system sheets for main flows
- Minimal buttons
- Soft, playful motion

## Available Assets

These assets already exist in `Assets.xcassets`:

- `bottle_01`
- `bottle_02`
- `bottle_03`
- `bottle_04`
- `bottle_05`
- `bottle_06`
- `bottle_07`
- `bottle_08`
- `bottle_09`
- `rolled_note`

## Technical Scope

Use SwiftUI only for the first prototype.

Do not use:

- Supabase
- Backend
- Metal
- RealityKit
- AVAudioEngine
- Push notifications
- CoreMotion in the first pass

Use local sample data and local app state only.

---

# Phase 1 — Project Foundation

Create the foundation files:

- `SeaOfBottleNotesApp.swift`
- `AppState.swift`
- `Bottle.swift`
- `DesignSystem.swift`

## AppState Requirements

`AppState` should manage:

- current screen
- selected bottle
- all bottles in the sea
- saved bottles on the shore
- written bottles created by the user

Use simple enum-based navigation:

```swift
enum AppScreen {
    case home
    case bottleFocus
    case noteReading
    case writeBottle
    case shore
}
```

No `NavigationStack` chrome should appear visually in the app.

---

# Phase 2 — Design System

Create reusable style tokens in `DesignSystem.swift`.

## Colors

Define:

- electric blue background
- warm off-white note background
- blue ink
- dark note text
- white button fill
- soft gray secondary text

Suggested names:

```swift
enum AppColors {
    static let seaBlue = Color(...)
    static let paper = Color(...)
    static let inkBlue = Color(...)
    static let noteText = Color(...)
    static let softGray = Color(...)
}
```

## Fonts

Use:

- Geist Mono for body/buttons/interface
- Caveat for handwritten title/accent text

Suggested names:

```swift
enum AppFonts {
    static func mono(_ size: CGFloat) -> Font
    static func handwritten(_ size: CGFloat) -> Font
}
```

## Motion

Use one shared spring style:

```swift
.spring(response: 0.5, dampingFraction: 0.75)
```

Respect Reduce Motion later.

---

# Phase 3 — Bottle Model

Create a `Bottle` model.

## Bottle Properties

```swift
struct Bottle: Identifiable, Equatable {
    let id: UUID
    var assetName: String
    var title: String
    var body: String
    var tag: String
    var x: CGFloat
    var y: CGFloat
    var rotation: Double
    var scale: CGFloat
    var isSaved: Bool
}
```

## Sample Data

Create 9 sample bottles using:

- `bottle_01` through `bottle_09`

Each sample bottle should include:

- emotional title
- short memory body
- small memory tag
- fixed position matching the Figma scatter layout
- varied rotation and scale

Example titles:

- `The Bar in Newtown`
- `A Rainy Tuesday`
- `The Walk Home`
- `Garlic Bread`
- `Almost Goodbye`

---

# Phase 4 — HomeSeaView

Build the first screen.

## Requirements

- Full-screen electric blue background
- Caveat app title near top
- 9 hand-drawn bottle assets scattered organically
- Bottles should visually match the Figma layout
- Each bottle gently bobs with a different delay
- Bottom button: `Add bottle`
- Tap a bottle to select it and move to `BottleFocusView`

## Components Needed

- `HomeSeaView`
- `BottleAssetView`
- `FloatingBottleView`
- `InkButton`

## Interaction

When user taps a bottle:

1. light haptic feedback
2. set `appState.selectedBottle`
3. set screen to `.bottleFocus`

---

# Phase 5 — BottleFocusView

Build the second screen.

## Requirements

- Same electric blue background
- Selected bottle appears large and centered
- Bottle has a gentle idle bob
- Bottom button: `Open Note`
- Tap `Open Note` to move to `NoteReadingView`

## Interaction

When user taps `Open Note`:

1. light haptic feedback
2. set screen to `.noteReading`

---

# Phase 6 — NoteReadingView

Build the third screen.

## Requirements

- Warm off-white paper background
- `rolled_note` asset at top
- Note title in blue Geist Mono
- Note body in Geist Mono
- Body appears with typewriter animation
- Buttons:
  - `Save to Shore`
  - `Echo Back`
  - `Release`

## Actions

### Save to Shore

- Add selected bottle to saved bottles
- Avoid duplicates
- Trigger soft haptic
- Stay on note screen or show subtle saved state

### Echo Back

- Move to `WriteBottleView`

### Release

- Return to `HomeSeaView`

---

# Phase 7 — ShoreView

Build the saved bottles screen.

## Requirements

- Same visual language as home
- Shows saved bottles only
- Empty state if no saved bottles
- Tap saved bottle to reread note
- Back action to home

## Interaction

When user taps saved bottle:

1. set selected bottle
2. move to `NoteReadingView`
3. skip typewriter animation if desired for rereading

---

# Phase 8 — WriteBottleView

Build the compose flow.

## Requirements

- User can write a memory
- Max 280 characters
- Choose a tag from 6 options
- Button: `Seal Bottle`
- Minimal interface
- No heavy form styling

## Suggested Tags

- `a rainy day`
- `a goodbye`
- `something small`
- `I noticed this`
- `a first time`
- `I miss this`

## Seal Action

On seal:

1. create a new `Bottle`
2. assign random asset from `bottle_01` through `bottle_09`
3. assign fixed/new scatter position
4. animate bottle drifting upward like it is entering the sea
5. return to `HomeSeaView`
6. new bottle appears in the sea

---

# Phase 9 — Micro-interactions

Add polish only after the main flow compiles.

## Add

- bottle bobbing
- soft tap haptics
- open note haptic
- save haptic
- typewriter reveal
- seal/cast animation
- subtle button press animation

## Reduce Motion

If Reduce Motion is enabled:

- disable bottle bobbing
- show note body instantly
- simplify cast animation
- avoid repeated looping motion

---

# Build Order

Cursor should build in this exact order:

1. `AppState` and `Bottle` model
2. `DesignSystem`
3. static `HomeSeaView`
4. bottle tap to `BottleFocusView`
5. `Open Note` to `NoteReadingView`
6. save to Shore logic
7. `ShoreView`
8. `WriteBottleView`
9. cast animation
10. polish animations and haptics

Do not build everything at once.

Each phase should compile before moving to the next.

---

# First Cursor Prompt

Use this prompt first:

```text
Read PRD.md and PLAN.md fully before coding.

Build only Phase 1 to Phase 4 first.

Use SwiftUI only. Use local sample data only. Do not add backend, Supabase, Metal, RealityKit, audio, push notifications, or CoreMotion.

Assets already exist in Assets.xcassets:
bottle_01 through bottle_09 and rolled_note.

Fonts:
- Geist Mono for UI/body text
- Caveat for handwritten title/accent text

Create:
- AppState.swift
- Bottle.swift
- DesignSystem.swift
- HomeSeaView.swift
- BottleAssetView.swift
- FloatingBottleView.swift
- InkButton.swift

The first goal is a compiling home screen that visually matches the Figma direction: electric blue background, handwritten title, 9 scattered white bottle assets, and an Add bottle button.
```

---

# Second Cursor Prompt

Use this after Phase 1 to Phase 4 compile:

```text
Continue from the existing code.

Now build Phase 5 and Phase 6.

Add BottleFocusView and NoteReadingView.

Flow:
Tap bottle on HomeSeaView → BottleFocusView → Open Note → NoteReadingView.

NoteReadingView should use warm off-white background, rolled_note asset at top, note title, note body with typewriter animation, and buttons: Save to Shore, Echo Back, Release.

Keep code simple and compile after changes.
```

---

# Third Cursor Prompt

Use this after note reading works:

```text
Continue from the existing code.

Now build Phase 7 and Phase 8.

Add ShoreView and WriteBottleView.

Save to Shore should store selected bottles in AppState without duplicates.
ShoreView should show saved bottles and allow rereading.

WriteBottleView should let the user write a memory, choose a tag, seal it, animate the bottle being cast, and return to HomeSeaView with the new bottle added.

Keep everything local. Make sure it compiles.
```

