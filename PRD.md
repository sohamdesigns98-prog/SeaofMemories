# Sea of Bottle Notes — Product Requirements Document

**Version:** 4.0 — Current Client Build  
**Last updated:** 10 June 2026  
**App version:** 1.0 (Marketing)  
**Platform:** iOS 17.6+, iPhone portrait  
**Build tool:** Xcode + SwiftUI  
**Persistence:** SwiftData (`Bottle` model) + in-memory session state  
**Backend:** Firebase (Anonymous Auth + Firestore) — partial integration  
**Visual direction:** Hand-drawn blue ink on paper  
**Fonts:** Geist Mono (UI + notes), Publico Text Roman (display), Caveat SemiBold (sea hints)  
**Assets:** `bottle_01`–`bottle_09`, onboarding + wander illustrations  

**Build status:** ✅ Compiles and runs on device (Debug-iphoneos, June 2026)

---

## 1. Product Summary

**Sea of Bottle Notes** is a quiet, reflective exploration app where young adults discover anonymous memories inside hand-drawn bottles, save meaningful notes to a personal **tidepool**, and cast their own small moments into a shared sea.

The app is not a feed, journal, or social network. It is a small emotional place: a blue-ink paper sea where scattered bottles invite curiosity, tenderness, and playful discovery.

---

## 2. MVP Statement

An app that provides a playful way for young adults who want to explore without feeling overwhelmed — by discovering bottled memories and sharing little moments of their own.

---

## 3. Design Direction

- Deep electric blue background for sea screens (`#1551F2` / `AppColors.seaBlue`)
- Warm off-white paper background for note-reading moments (`AppColors.paper`)
- Hand-drawn bottle illustrations (`BottleAssetView`) on blue and paper
- Blue ink text on paper; minimal UI chrome via shared `AppTopBar`
- No tab bar, no system navigation bar, no profiles, no avatars
- Sharp rectangular paper-like buttons (`InkButton`)
- Motion is gentle, slow, and tactile; respects Reduce Motion

---

## 4. Core Experience Loop

```text
Open app
↓
Onboarding (persisted) → choose how to wander
  Time | Places | Emotion | Just Wander
↓
Tune selection (year / place / emotion) — skipped for Just Wander
↓
Pan infinite sea → tap to select → long-press to open
↓
Focus ritual (sea overlay) → note reading
↓
Add to tidepool | let it drift
↓
Cast your own bottle (+ button) or open tidepool from home / note / focus
↓
Tidepool: drag cards to shuffle → tap to re-read → remove if desired
↓
Return to sea
```

---

## 5. Screens (current build)

### 5.1 Onboarding

- Multi-step flow (`OnboardingFlowView`)
- Introduces app tone before first sea visit
- Completion persisted via `@AppStorage("onboardingIsDone")` (survives relaunch)
- `RootView` gates on `onboardingIsDone`, not in-memory `AppState` alone

### 5.2 Wander Choice

- Entry screen: **How do you want to wander?** (`WanderChoiceView`)
- **Vertical scroll carousel** (`WanderToggleCarousel`) with snap-to-center and focus enlargement
- Four modes:
  - **Time** → `TimeWanderView` (year wheel picker)
  - **Places** → `PlaceWanderView` (place wheel picker)
  - **Emotion** → `EmotionWanderView` (emotion wheel picker)
  - **Just Wander** (`WanderMode.surprise`) — no filter; open sea
- **?** help button (top-right) opens `SeaHelpSheet`
- No back button on mode choice (invisible spacer preserves title alignment)
- Completing a sub-picker calls `AppState.completeWanderChoice(mode:selection:)`

### 5.3 Home / Sea

**Purpose:** Discover bottles through visual curiosity in an infinite pannable world.

**Layout:**
- Full-screen blue background
- **Top chrome** (overlays sea via `ZStack`):
  - **← wander** (left) — returns to wander choice (`wanderAgain()`)
  - **Tidepool →** (right) — opens tidepool
- **Bottle count line** below top bar (`seaBottleCountLine`):
  - Default: `"N bottles drifting"`
  - After cast: `"+1 bottle joined the sea"` for 2 seconds
- `SeaCanvasView`: infinite procedural sea
- Round glass **+** button (`SeaAddBottleButton`, bottom) → write/cast flow

**Chrome behaviour:**
- Top nav + bottle count **hide while panning**; reappear after **3 seconds** idle
- Chrome also hides during bottle focus phase; + button fades when a bottle is in focus

**Interactions:**
- Pan in all directions; camera offset persists in `AppState.cameraOffset`
- Tap bottle → select (scale 1.08, halo, others dimmed); **"hold to open"** hint below selection
- Selection auto-clears after **3 seconds** or on pan
- Long-press (~0.65s) → hold progress halo → sea ritual overlay → note reading
- Background tap → clear selection
- Wander re-entry via **← wander** (not an in-sea toggle bar)

**Data:**
- Procedural bottles from `SeaWorld` + filtered `MemoryPool` / `MemoryStore.all`
- `MemoryStore.fillMemories()` loads remote memories via `FirestoreManager.fetchBottlesIntoMemories()` on launch
- User-cast bottles from `AppState.writtenBottles` replace procedural bottles in occupied chunks
- Sea bottle count = `MemoryStore.all.count + writtenBottles.count`

### 5.4 Bottle Focus Screen

**Purpose:** Anticipation before reading; entry to tidepool and write flows.

**Layout:**
- Full-screen blue; enlarged bottle (164×328 pt) with bob + line-art halo pulse
- `AppTopBar`: **← Back to sea** (left), **Tidepool →** (right)
- Pull-down hint when interactive
- `BottleFocusPresentation.seaRitual` for long-press-from-sea path (auto-open, minimal chrome)

**Interactions:**
- Pull down on bottle → open note (interactive path)
- Haptic feedback; respects Reduce Motion
- Sea ritual: grow + tilt → auto-navigate to note

### 5.5 Note Reading Screen

**Purpose:** Deliver the emotional memory moment.

**Layout:**
- Warm paper background (`AppColors.paper`)
- **Header:** `BottleAssetView` (bottle illustration, not rolled note)
- **Title:** Publico (`AppFonts.logo`)
- **Emotion tag:** capitalized via `displayEmotion()` (Geist caption)
- **Place tag:** shown when `placeTag` is non-empty (kept from earlier build)
- Divider → typewriter body on first read; instant when opened from tidepool
- Fixed action row pinned above bottom safe area

**Top bar:**
- **← Back**
- **"Added to tidepool."** flash (top-right, after save)
- **Tidepool →** link (hidden when `noteOrigin == .shore`)

**Actions (from sea — `noteOrigin == .home`):**
- **Add to tidepool** — saves via SwiftData + `AppState.savedBottles`; label becomes **Added to tidepool** when saved; button disables (no duplicates)
- **Let it drift** — dismiss without saving

**Actions (from tidepool — `noteOrigin == .shore`):**
- **Remove from tidepool** — confirmation modal → deletes from SwiftData + tidepool list → navigates back

**Persistence:**
- Save: `saveSelectedToShore(modelContext:)` sets `isSaved`, `savedAt`, appends to `savedBottles`, optional Firestore persist
- Remove: `removeFromTidepool(_:modelContext:)` clears save state and deletes SwiftData record

### 5.6 Tidepool (saved notes)

**Purpose:** Personal collection of kept notes.

**Implementation:** `TidepoolView` in `ShoreView.swift` (navigation enum remains `.shore`).

**Layout:**
- Same blue sea background
- Title **Tidepool** / subtitle **NOTES YOU KEPT**
- **Stacked paper cards** (`PaperNoteCard`) — no page dots
- Wander tabs at bottom (PLACES / TIME / EMOTIONS) — switches wander mode via `switchWanderOnSea`

**Card preview (top card):**
- Bottle illustration + Publico title + capitalized emotion tag
- Empty state: **nothing here yet**

**Interactions:**
- **Drag top card** away (threshold ~80 pt) → shuffle to back of stack with exit animation, haptic, page sound
- **Tap top card** → re-read note (`openNoteFromShore`, typewriter skipped)
- Local `cards` array synced with `savedBottles` on add/remove (newest on top)
- **← Back** → previous screen on stack

**Persistence:**
- Tidepool hydrated on launch: `loadSavedBottlesForTidepool(modelContext:)` fetches all `Bottle` from SwiftData
- Backend scaffold: `users/{uid}/saves/{bottleId}` in Firestore (via `SaveRepository` / `BackendCoordinator`)

### 5.7 Write Bottle Screen

**Purpose:** Compose and cast a memory into the sea.

**Entry copy:** **What's your story?**

**Flow:** compose → choose place → cast animation → success → return to sea

**Rules:**
- Max **280 characters**
- Emotion tag chips + place picker (`WanderWheelPicker` patterns)
- Supports “leave a note back” when prompted from another bottle (`noteBackParentBottleID`)
- Cast places bottle in nearest free world chunk via `nextCastBottle()`
- `commitCastBottle()` adds to `writtenBottles`, shows count feedback, persists via `BackendCoordinator` + `FirestoreManager.newBottle`

---

## 6. Navigation Architecture

```text
SeaMemoriesApp
└── ContentView                    (Firebase configure, MemoryStore.fillMemories, backend bootstrap)
    └── RootView
        ├── OnboardingFlowView     (if !onboardingIsDone)
        ├── WanderChoiceView       (if !hasCompletedWanderChoice)
        └── MainShellView          (HomeSeaView always mounted)
            ├── .home              → HomeSeaView (visible)
            ├── .bottleFocus       → BottleFocusView overlay
            ├── .noteReading       → NoteReadingView overlay
            ├── .writeBottle       → WriteBottleView overlay
            └── .shore             → TidepoolView overlay
```

- Screen stack in `AppState.screenStack` (not `NavigationStack`)
- `noteOrigin` tracks whether note came from sea (`.home`) or tidepool (`.shore`)
- `HomeSeaView` stays mounted so `cameraOffset` survives overlay navigation

---

## 7. Data Model

### Bottle (SwiftData `@Model`)

```swift
@Model final class Bottle: Identifiable, Equatable {
    var id: UUID
    var assetName: String       // bottle_01 … bottle_09
    var title: String
    var body: String
    var tag: String             // emotion / write tag
    var placeTag: String
    var x, y: CGFloat           // world coordinates (points)
    var rotation: Double
    var isFlipped: Bool         // horizontal mirror for drift variety
    var scale: CGFloat
    var isSaved: Bool
    var savedAt: Date?          // tidepool save timestamp
}
```

### Memory (procedural / remote pool)

```swift
struct Memory: Equatable {
    let title, body, tag: String
    let timeTags, placeTags, feelingTags: [String]
}
```

Loaded into `MemoryStore.all` from Firestore at launch; filtered by `MemoryPool.memories(for:allowFallback:)`.

### NoteBack (local, not yet synced)

Short reply left on someone else's bottle — session state in `AppState.notesBack`.

### AppState (key fields)

| Field | Purpose |
|-------|---------|
| `screenStack` | Overlay navigation |
| `selectedBottle` | Focus + note context |
| `savedBottles` | Tidepool (SwiftData + Firestore sync) |
| `writtenBottles` | User casts this session |
| `cameraOffset` | Pan position on home sea |
| `selectedWanderSelection` | Time / Places / Emotion / Just Wander filter |
| `noteOrigin` | Typewriter skip + tidepool-specific actions |
| `bottleCountFeedback` | Transient "+1 bottle joined the sea" copy |
| `backend` | `BackendCoordinator` for auth + sync |

---

## 8. Procedural Sea (`SeaWorld`)

| Parameter | Value |
|-----------|-------|
| Chunk size | 150 × 220 pt |
| Row stagger | Half cell (brick pattern) |
| Base max rotation | ±28° (wander layouts vary up to ±30°) |
| Scale range | 0.88–1.0 (wander-specific overrides) |
| Empty chunk probability | ~6–9% (per wander layout) |
| Sea bottle frame | 62 × 132 pt base (`FloatingBottleMetrics`) |
| Focus bottle frame | 164 × 328 pt |

- At most one bottle per chunk; deterministic per chunk seed
- `BottleCatalog` assigns asset + rotation + `isFlipped` per bottle
- User-cast bottles exclude their chunk from procedural generation
- Wander mode changes layout seed, jitter, and memory pool filter
- **Just Wander** (`surprise`): no metadata filter; default layout

**Drift:** `OceanSwimMotion` + `TimelineView` per bottle; parent must not apply blocking `.animation()` on drift layer.

---

## 9. Typography & Color

See `Design/DesignSystem.swift`:

| Token | Use |
|-------|-----|
| **Publico Text Roman** | Logo, tidepool/note titles, onboarding titles |
| **Geist Mono** | UI, note body, buttons, captions |
| **Caveat SemiBold** | Handwritten sea hints ("hold to open") |
| `seaBlue` / `inkBlue` | `#1551F2` |
| `paper` / `paperSoft` | Note reading + card surfaces |
| `bottleCream`, `inkDark`, `mutedGray` | Illustrations + secondary text |

Shared layout tokens: `AppTopBar`, `AppLayout.iconHitTarget`, `AppRadius.sheet`, `AppMotion.standardSpring`.

---

## 10. Interaction Requirements

| Interaction | Requirement |
|-------------|-------------|
| Bottle drift | Per-bottle phase via `OceanSwimMotion`; disabled with Reduce Motion |
| Select bottle | Light haptic; 1.08 scale; halo; "hold to open" hint |
| Selection timeout | Clears after 3 s idle or on pan |
| Long-press open | 0.65 s hold progress → sea ritual → note |
| Typewriter | Skipped on tidepool re-read; respects Reduce Motion |
| Add to tidepool | No duplicates; top-bar confirmation flash; SwiftData insert |
| Remove from tidepool | Confirmation modal; SwiftData delete |
| Cast bottle | Upward animation; `+1 bottle joined the sea` feedback 2 s |
| Tidepool shuffle | Drag top card; haptic + system sound 1104; no page dots |
| Pan chrome | Hide top nav + count; reveal after 3 s |

---

## 11. Accessibility

- Minimum 44×44 pt tap targets (`AppLayout.iconHitTarget`)
- Bottle accessibility labels include note title / shuffle hint
- Reduce Motion disables bobbing, typewriter, and ritual animations
- Dynamic Type supported where practical
- Remove confirmation overlay marked as modal

---

## 12. Backend Requirements (partial integration)

**Stack:** Firebase Anonymous Auth + Firestore (project: `seamemoriesa`)

### 12.1 Create anonymous users

- On launch, `BackendCoordinator.bootstrap` → `AuthService.ensureAnonymousUser()`
- `uid` is stable identity for saves and casts
- No sign-up UI

### 12.2 Fetch public bottles / memories

- `FirestoreManager.fetchBottlesIntoMemories()` → `MemoryStore.all` on app init
- Collection: `bottles/{bottleId}` (public reads)
- Hybrid sea: remote memories merge with procedural placement via `SeaWorld`
- Offline: empty or cached pool until fetch completes

### 12.3 Cast bottles

- `commitCastBottle()` → `BackendCoordinator.persistCast` + `FirestoreManager.newBottle`
- Client supplies bottle UUID; fields include title, body, tag, placeTag, assetName, world x/y, rotation, scale, wander metadata
- Max 280 characters enforced in client

### 12.4 Save bottles (tidepool)

- **Local (live):** SwiftData `Bottle` records with `isSaved == true`
- **Remote (scaffold):** `users/{uid}/saves/{bottleId}` via `SaveRepository`
- Hydrate: `loadSavedBottlesForTidepool` + `BackendCoordinator.hydrateSavedBottles`
- Duplicate saves rejected client-side

### iOS service layer

```text
SeaMemories/Services/
├── AuthService.swift
├── BottleRepository.swift
├── SaveRepository.swift
└── BackendCoordinator.swift

SeaMemories/Components/
└── FirebaseFirestore.swift    (FirestoreManager)
```

### Implementation phases

| Phase | Deliverable | Status |
|-------|-------------|--------|
| 0 | Anonymous auth on launch | ✅ Scaffold |
| 1 | SwiftData tidepool persist (save/remove/relaunch) | ✅ Live |
| 1b | Firestore tidepool sync | 🔶 Scaffold |
| 2 | Cast sync on seal | 🔶 Partial (`FirestoreManager.newBottle`) |
| 3 | Fetch remote memories into sea | 🔶 Partial (`fetchBottlesIntoMemories`) |
| 4 | Offline cache + retry queue | ⬜ Planned |

---

## 13. Out of Scope (v4)

- Email/password or social login UI
- Moderation / reporting dashboard
- Push notifications
- Metal / RealityKit water
- Audio engine (system sounds only)
- Note-back sync to server
- Real-time live sea updates
- Firebase Storage (text-only bottles)
- In-sea wander toggle bar (wander change via ← wander or tidepool tabs only)

---

## 14. Success Criteria

### Client MVP ✅ (current build)

- [x] Onboarding (persisted) → wander (4 modes) → infinite sea loop
- [x] Long-press ritual, note reading with bottle header + place tag
- [x] Tidepool drag-shuffle paper stack with bottle/title/emotion cards
- [x] Add to / remove from tidepool with SwiftData persistence
- [x] Cast flow with animation and bottle-count feedback
- [x] Shared `AppTopBar` chrome across sea, note, tidepool, wander
- [x] Demoable without explanation

### Backend MVP (in progress)

- [x] Anonymous user scaffold on launch
- [x] Tidepool survives relaunch (SwiftData)
- [ ] Tidepool fully synced to Firestore
- [ ] Cast bottles reliably in Firestore for all users
- [ ] Remote bottle fetch fully drives sea content
- [x] Graceful degradation when Firestore unavailable (local procedural pool)

---

## 15. File Structure (app)

```text
SeaMemories/
├── SeaMemoriesApp.swift         (SwiftData modelContainer)
├── ContentView.swift            (Firebase + backend bootstrap)
├── AppState.swift
├── Design/
│   ├── DesignSystem.swift
│   ├── InkChip.swift
│   └── AppTextArea.swift
├── Models/
│   ├── Bottle.swift             (SwiftData @Model)
│   ├── BottleCatalog.swift
│   ├── BottleDocument.swift
│   ├── MemoryPool.swift
│   ├── SeaWorld.swift
│   ├── Wander.swift
│   └── NoteBack.swift
├── Services/
│   ├── AuthService.swift
│   ├── BottleRepository.swift
│   ├── SaveRepository.swift
│   └── BackendCoordinator.swift
├── Views/
│   ├── RootView.swift
│   ├── MainShellView.swift
│   ├── HomeSeaView.swift
│   ├── SeaCanvasView.swift
│   ├── BottleFocusView.swift
│   ├── NoteReadingView.swift
│   ├── ShoreView.swift          (TidepoolView + PaperNoteCard)
│   ├── WriteBottleView.swift
│   ├── DebugMenu.swift
│   ├── Wander/
│   │   ├── WanderChoiceView.swift
│   │   ├── TimeWanderView.swift
│   │   ├── PlaceWanderView.swift
│   │   ├── EmotionWanderView.swift
│   │   ├── WanderWheelPicker.swift
│   │   └── WanderFlowChrome.swift
│   └── Onboarding/
├── Components/
│   ├── AppTopBar.swift
│   ├── BottleAssetView.swift
│   ├── FloatingBottleView.swift
│   ├── OceanSwimMotion.swift
│   ├── InkButton.swift
│   ├── TypewriterText.swift
│   ├── WanderToggleCarousel.swift
│   ├── SeaAddBottleButton.swift
│   ├── SeaHelpSheet.swift
│   ├── WanderSeaToast.swift
│   ├── PageDots.swift           (onboarding only)
│   └── FirebaseFirestore.swift
├── Fonts/
└── Assets.xcassets/             (bottle_01…09, wander art, onboarding)
backend/
├── firestore.rules
└── README.md
```

---

## 16. Changelog (v3 → v4)

| Area | Change |
|------|--------|
| Wander | Added **Just Wander** (no filter); vertical carousel picker; help sheet |
| Home sea | Top bar ← wander / Tidepool →; bottle count line; chrome hides on pan (3 s) |
| Home sea | Removed in-sea wander toggle bar; wander change via back navigation |
| Sea bottles | Smaller frames (62×132); ±28° rotation; `isFlipped`; stronger drift |
| Note reading | `BottleAssetView` header; Publico title; remove-from-tidepool flow |
| Note reading | `placeTag` retained; capitalized emotion tag |
| Tidepool | Drag-to-shuffle stack (replaces swipe + page dots) |
| Tidepool | Cards show bottle + title + emotion (not body excerpt) |
| Persistence | SwiftData for saved bottles; `savedAt`; load on launch |
| Cast feedback | "+1 bottle joined the sea" transient message |
| Backend | `MemoryStore` + `FirestoreManager` fetch on launch; cast hook on seal |
