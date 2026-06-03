# Sea of Bottle Notes — MVP Product Requirements Document

**Version:** 2.0 Prototype MVP  
**Platform:** iOS 17+, iPhone portrait  
**Build Tool:** Xcode + SwiftUI  
**Prototype Tool:** Cursor  
**Visual Direction:** Hand-drawn blue ink on paper  
**Fonts:** Geist Mono for body/interface, Caveat for handwritten accents  
**Assets:** `bottle_01` to `bottle_09`, `rolled_note`

---

## 1. Product Summary

**Sea of Bottle Notes** is a quiet, reflective exploration app where young adults discover anonymous memories inside hand-drawn bottles, respond with their own small moments, and save meaningful notes to a personal shore.

The app is not a feed, journal, or social network. It is a small emotional place: a blue-ink paper sea where scattered bottles invite curiosity, tenderness, and playful discovery.

---

## 2. MVP Statement

An app that provides a playful way for young adults who want to explore without feeling overwhelmed by discovering bottled memories and sharing little moments of their own.

---

## 3. Design Direction

The prototype uses a deliberately simple visual world:

- Deep electric blue background for the main sea screens
- Warm off-white paper background for note-reading moments
- White hand-drawn bottle illustrations on blue
- Blue ink text and illustration on paper
- Minimal UI chrome
- No tab bar, no navigation bar, no profiles, no avatars
- Buttons are simple rectangular paper-like actions
- Motion is gentle, slow, and tactile

The app should feel like a handmade memory object rather than a conventional mobile interface.

---

## 4. Core Experience Loop

```text
Open app
↓
See scattered bottles
↓
Tap a bottle
↓
Bottle comes forward
↓
Open note
↓
Read anonymous memory
↓
Choose: save, echo, release
↓
Write/cast your own bottle or return to sea
```

The first prototype should prove this loop before adding backend, authentication, or advanced effects.

---

## 5. MVP Screens

### 5.1 Home / Sea

**Purpose:** Let users discover bottles through visual curiosity.

**Layout:**
- Full-screen blue background
- App title near top in Caveat
- 7–9 hand-drawn bottles scattered organically
- White bottle illustrations using assets `bottle_01` to `bottle_09`
- One primary button at bottom: `Add bottle`

**Interactions:**
- Tap a bottle → selected bottle opens in focus screen
- Tap `Add bottle` → opens Write Bottle screen
- Gentle bobbing animation on each bottle
- Optional: each bottle has a slightly different rotation, scale, and delay

**Prototype data:**
- Use local sample memories
- No backend for v1

---

### 5.2 Bottle Focus Screen

**Purpose:** Create anticipation before reading the note.

**Layout:**
- Full-screen blue background
- One selected bottle centered and enlarged
- Bottom button: `Open Note`

**Interactions:**
- Tap `Open Note` → opens Note Reading screen
- Bottle may subtly float or tilt
- Soft haptic feedback on tap

---

### 5.3 Note Reading Screen

**Purpose:** Deliver the emotional memory moment.

**Layout:**
- Warm off-white rounded paper card/background
- Small `rolled_note` asset near top
- Memory title in blue Geist Mono
- Note body in Geist Mono
- Main action button at bottom

**Content:**
- Note title
- Note body
- Optional memory tag

**Interactions:**
- Typewriter reveal for note body in first read
- Actions for final prototype:
  - `Save to Shore`
  - `Echo Back`
  - `Release`

**V1 simplification:**
- If design currently has one button, implement one button first, then expand into three actions.

---

### 5.4 Write Bottle Screen

**Purpose:** Let users write and cast their own small memory.

**Layout:**
- Blue or off-white background depending on final visual fit
- Small bottle or rolled note illustration
- Text input using Geist Mono
- Optional Caveat prompt
- Memory tag picker
- Button: `Seal Bottle`

**Rules:**
- Max 280 characters for prototype, unless changed to 240 later
- No images
- No formatting
- Local-only save for prototype

**Interactions:**
- User writes note
- User chooses a tag or keeps default tag
- Tap `Seal Bottle`
- Note animates into bottle / bottle drifts away
- Return to Home / Sea

---

### 5.5 Shore Screen

**Purpose:** Store saved memories in a quiet personal collection.

**Layout:**
- Same visual language as Home
- Saved bottles displayed as a scattered collection or simple grid
- Tiny anchor or saved indicator can be added later

**Interactions:**
- Tap saved bottle → re-read note instantly
- Release/remove from shore optional for prototype

---

## 6. Assets

The following assets must be added to the Xcode Asset Catalog:

```text
bottle_01
bottle_02
bottle_03
bottle_04
bottle_05
bottle_06
bottle_07
bottle_08
bottle_09
rolled_note
```

**Recommended settings:**
- Use vector PDF assets if possible
- Enable Preserve Vector Data
- Use template rendering only if recoloring is needed
- Otherwise use original rendering

---

## 7. Typography

### Geist Mono
Used for:
- Note body
- Button labels
- Memory titles
- Interface text

### Caveat
Used for:
- App title
- Handwritten prompts
- Small emotional labels

Example usage:

```swift
.font(.custom("GeistMono-Regular", size: 14))
.font(.custom("Caveat-Regular", size: 28))
```

Final font file names must match the names added to the Xcode project and `Info.plist`.

---

## 8. Color System

```text
Sea Blue: #124CFF or close to current Figma blue
Paper White: #F8F7F1
Ink Blue: same as Sea Blue
Soft Grey: #A7A7A7
Text Black: #1E1E1E
```

SwiftUI constants should be stored in one file, for example `DesignSystem.swift`.

---

## 9. Data Model

```swift
struct Bottle: Identifiable, Codable, Equatable {
    let id: UUID
    var assetName: String
    var title: String
    var body: String
    var tag: String
    var isSaved: Bool
}
```

Sample data should be included locally for the prototype.

---

## 10. App State

Use a single app state object:

```swift
@Observable
final class AppState {
    var bottles: [Bottle]
    var savedBottles: [Bottle]
    var selectedBottle: Bottle?
    var currentScreen: AppScreen
}
```

Suggested screens:

```swift
enum AppScreen {
    case home
    case focus
    case note
    case write
    case shore
}
```

---

## 11. Prototype Architecture

Suggested file structure:

```text
SeaOfBottleNotes/
├── SeaOfBottleNotesApp.swift
├── AppState.swift
├── Models/
│   └── Bottle.swift
├── Views/
│   ├── HomeSeaView.swift
│   ├── BottleFocusView.swift
│   ├── NoteReadingView.swift
│   ├── WriteBottleView.swift
│   └── ShoreView.swift
├── Components/
│   ├── BottleAssetView.swift
│   ├── InkButton.swift
│   ├── TypewriterText.swift
│   └── PaperCard.swift
└── Design/
    └── DesignSystem.swift
```

---

## 12. Interaction Requirements

### Bottle Bobbing
Each bottle should gently move up and down with a different delay.

### Bottle Tap
Tapping a bottle should:
- trigger light haptic feedback
- store selected bottle in app state
- transition to focus screen

### Open Note
Opening a note should:
- show `rolled_note`
- reveal text through typewriter animation
- allow user to return, save, echo, or release

### Save to Shore
Saving should:
- add bottle to `savedBottles`
- avoid duplicates
- show subtle feedback

### Cast Bottle
Casting should:
- create a new local bottle
- animate it away
- add it to the sea
- clear the text input

---

## 13. Accessibility Requirements

- All tappable elements minimum 44×44pt
- Bottles must have accessibility labels such as: `Bottle note: The Bar in Newtown`
- Buttons must have clear labels
- Typewriter animation should respect Reduce Motion
- If Reduce Motion is enabled, show the full note instantly
- Text should remain readable at larger Dynamic Type sizes where possible

---

## 14. Out of Scope for First Prototype

Do not build these in v1:

- Supabase backend
- Authentication
- Push notifications
- Reporting/moderation
- Metal water
- RealityKit bottles
- Audio engine
- Complex onboarding
- Real sharing/export card
- Multi-device sync

These can be added after the emotional loop works.

---

## 15. First Cursor Build Goal

The first Cursor task should produce a complete SwiftUI prototype where the user can:

1. Open the app to the Home / Sea screen
2. See the 9 bottle assets scattered on blue
3. Tap one bottle
4. See it enlarged on a focus screen
5. Open the note
6. Read a sample memory on the paper screen
7. Save it to Shore
8. Add a new bottle locally

The prototype must compile in Xcode before visual polish continues.

---

## 16. Success Criteria

The MVP prototype is successful when:

- The app visually matches the Figma direction
- The bottle discovery interaction feels clear
- The note-reading moment feels emotionally quiet and memorable
- The app can be demoed without explanation
- The core loop works using local data
- The code is simple enough to continue iterating

