# Sea of Bottle Notes — Product Requirements Document

**Version:** 3.0 Client MVP + Backend Phase  
**Platform:** iOS 17+, iPhone portrait  
**Build Tool:** Xcode + SwiftUI  
**Backend:** Firebase (Anonymous Auth + Firestore)  
**Visual Direction:** Hand-drawn blue ink on paper  
**Fonts:** Geist Mono (UI + notes), Publico Text Roman (display)  
**Assets:** `bottle_01`–`bottle_09`, `rolled_note`, onboarding + wander illustrations

---

## 1. Product Summary

**Sea of Bottle Notes** is a quiet, reflective exploration app where young adults discover anonymous memories inside hand-drawn bottles, save meaningful notes to a personal **tidepool**, and cast their own small moments into a shared sea.

The app is not a feed, journal, or social network. It is a small emotional place: a blue-ink paper sea where scattered bottles invite curiosity, tenderness, and playful discovery.

---

## 2. MVP Statement

An app that provides a playful way for young adults who want to explore without feeling overwhelmed — by discovering bottled memories and sharing little moments of their own.

---

## 3. Design Direction

- Deep electric blue background for sea screens (`#1551F2`)
- Warm off-white paper background for note-reading moments
- White/cream hand-drawn bottle illustrations on blue
- Blue ink text on paper; minimal UI chrome
- No tab bar, no system navigation bar, no profiles, no avatars
- Sharp rectangular paper-like buttons (`InkButton`)
- Motion is gentle, slow, and tactile

---

## 4. Core Experience Loop

```text
Open app
↓
Onboarding → choose how to wander (Time / Places / Emotion)
↓
Pan infinite sea → tap to select bottle → long-press to open
↓
Focus ritual → pull to open note
↓
Read anonymous memory (typewriter on first read)
↓
Add to tidepool | let it drift
↓
Cast your own bottle (+ button) or open tidepool from note/focus
↓
Return to sea
```

---

## 5. Screens (current build)

### 5.1 Onboarding

- Multi-step flow (`OnboardingFlowView`)
- Introduces the app tone before first sea visit
- Completing onboarding sets `hasCompletedOnboarding`

### 5.2 Wander Choice

- User picks **Time**, **Places**, or **Emotion** (`WanderChoiceView`)
- Drives procedural sea filtering via `MemoryPool.memories(for:)`
- Sets default camera offset per wander mode

### 5.3 Home / Sea

**Purpose:** Discover bottles through visual curiosity in an infinite pannable world.

**Layout:**
- Full-screen blue background
- Publico title: *sea of bottle notes*
- Wander toggle bar (top; hides while panning, reappears after ~3.5s)
- `SeaCanvasView`: infinite procedural sea
- Round glass **+** button (bottom) → write/cast flow

**Interactions:**
- Pan in all directions; camera offset persists in `AppState`
- Tap bottle → select (scale 1.08, halo, others dimmed)
- Long-press (~0.65s) → sea ritual → note reading
- Background tap → clear selection
- Wander toggle → filters sea content + toast (“wandering based on …”)

**Data:**
- Procedural bottles from `SeaWorld` + `MemoryPool` (15 curated Sydney memories)
- User-cast bottles from `AppState.writtenBottles` replace procedural bottles in occupied chunks
- **Backend (phase 3):** merge remote public bottles into viewport

### 5.4 Bottle Focus Screen

**Purpose:** Anticipation before reading; entry to tidepool and write flows.

**Layout:**
- Full-screen blue; enlarged bottle with bob + line-art halo pulse
- **← Back to sea** (left)
- **Tidepool →** (right)
- Pull down on bottle → open note (sea ritual path)

**Interactions:**
- Haptic feedback; respects Reduce Motion
- `BottleFocusPresentation.seaRitual` for overlay-from-sea path

### 5.5 Note Reading Screen

**Purpose:** Deliver the emotional memory moment.

**Layout:**
- Warm paper background
- `rolled_note` asset, title, tag, optional place tag
- Typewriter body on first read; instant when opened from tidepool
- **Tidepool →** in top bar (hidden when note opened from tidepool)

**Actions:**
- **Add to tidepool** — saves to personal collection (no duplicates)
- **Let it drift** — dismiss without saving

**Removed from earlier PRD:** Echo Back (note-back write flow exists separately via write flow)

### 5.6 Tidepool (saved notes)

**Purpose:** Personal collection of kept notes.

**Implementation:** `TidepoolView` in `ShoreView.swift` (navigation enum remains `.shore`).

**Layout:**
- Same blue sea background
- Title **Tidepool** / subtitle **NOTES YOU KEPT**
- Stacked paper cards (swipe to browse, page dots when >1)
- Wander tabs at bottom (PLACES / TIME / EMOTIONS) — mirrors home wander control

**Interactions:**
- Swipe left/right between saved notes (haptic + page sound)
- Tap top card → re-read note (skip typewriter)
- Back → previous screen on stack

**Backend:** `users/{uid}/saves/{bottleId}` in Firestore

### 5.7 Write Bottle Screen

**Purpose:** Compose and cast a memory into the sea.

**Flow:** compose → choose place → cast animation → success

**Rules:**
- Max **280 characters**
- Emotion tag chips + place picker
- Supports “leave a note back” when prompted from another bottle
- Cast places bottle in nearest free world chunk via `nextCastBottle()`

**Backend:** `POST` to `bottles/{id}` in Firestore on `commitCastBottle()`

---

## 6. Navigation Architecture

```text
RootView
├── OnboardingFlowView          (if !hasCompletedOnboarding)
├── WanderChoiceView            (if no wander selected)
└── MainShellView               (HomeSeaView always mounted)
    ├── .home                   → HomeSeaView (visible)
    ├── .bottleFocus            → BottleFocusView overlay
    ├── .noteReading            → NoteReadingView overlay
    ├── .writeBottle            → WriteBottleView overlay
    └── .shore                   → TidepoolView overlay
```

- Screen stack in `AppState.screenStack` (not `NavigationStack`)
- `noteOrigin` tracks whether note came from sea (`.home`) or tidepool (`.shore`)

---

## 7. Data Model

### Bottle

```swift
struct Bottle: Identifiable, Equatable {
    let id: UUID
    var assetName: String      // bottle_01 … bottle_09
    var title: String
    var body: String
    var tag: String            // emotion/write tag
    var placeTag: String
    var x, y: CGFloat          // world coordinates (points)
    var rotation: Double
    var scale: CGFloat
    var isSaved: Bool
}
```

### Memory (procedural pool)

```swift
struct Memory: Equatable {
    let title, body, tag: String
    let timeTags, placeTags, feelingTags: [String]
}
```

### NoteBack (local, not yet synced)

Short reply left on someone else's bottle — mocked in session state.

### AppState (key fields)

| Field | Purpose |
|-------|---------|
| `screenStack` | Overlay navigation |
| `selectedBottle` | Focus + note context |
| `savedBottles` | Tidepool (sync to Firestore) |
| `writtenBottles` | User casts this session (sync to Firestore) |
| `cameraOffset` | Pan position on home sea |
| `selectedWanderSelection` | Time / Places / Emotion filter |
| `noteOrigin` | First-read vs tidepool re-read behavior |

---

## 8. Procedural Sea (`SeaWorld`)

| Parameter | Value |
|-----------|-------|
| Chunk size | 150 × 220 pt |
| Row stagger | Half cell (brick pattern) |
| Max rotation | ±5° |
| Scale range | 0.90–1.05 |
| Empty chunk probability | 8% |

- At most one bottle per chunk; deterministic per chunk seed
- User-cast bottles exclude their chunk from procedural generation
- Wander mode changes layout seed and memory pool filter

---

## 9. Typography & Color

See `Design/DesignSystem.swift`:

- **Publico Text Roman** — logo, onboarding titles
- **Geist Mono** — all UI, note body, buttons
- `seaBlue` / `inkBlue` `#1551F2`, `paper`, `bottleCream`, `inkDark`, `mutedGray`

---

## 10. Interaction Requirements

| Interaction | Requirement |
|-------------|-------------|
| Bottle bobbing | Per-bottle phase offset via `OceanSwimMotion` |
| Select bottle | Light haptic; 1.08 scale; halo on selected |
| Long-press open | 0.65s hold progress halo → focus ritual → note |
| Typewriter | Skipped on tidepool re-read; respects Reduce Motion |
| Add to tidepool | No duplicates; subtle confirmation flash |
| Cast bottle | Upward animation; commits to sea + backend |
| Tidepool swipe | Page flip with haptic + system sound |

---

## 11. Accessibility

- Minimum 44×44 pt tap targets
- Bottle accessibility labels include note title
- Reduce Motion disables bobbing and typewriter
- Dynamic Type supported where practical

---

## 12. Backend Requirements (v3 — in scope)

**Stack:** Firebase Anonymous Auth + Firestore (project: `seamemoriesa`)

### 12.1 Create anonymous users

- On first launch, `Auth.auth().signInAnonymously()`
- `uid` is the stable identity for saves and casts
- No sign-up UI; optional Apple ID linking later

### 12.2 Fetch public bottles

- Collection: `bottles/{bottleId}`
- Public read where `isPublic == true`
- Query by wander metadata + recency or viewport bounds
- Client merges with procedural `MemoryPool` / `SeaWorld` (hybrid sea)
- Offline fallback: local memory pool only

### 12.3 Cast bottles

- Authenticated create only (`authorId == uid`)
- Client supplies bottle UUID as document ID (idempotent retries)
- Fields: title, body, tag, placeTag, assetName, worldX/Y, rotation, scale, wander tags, createdAt
- Max 280 characters enforced in security rules

### 12.4 Save bottles (tidepool)

- Subcollection: `users/{uid}/saves/{bottleId}`
- Denormalized bottle snapshot for offline tidepool read
- Duplicate saves rejected client-side + rules
- Hydrate `savedBottles` on launch

### Firestore security rules (reference)

See `backend/firestore.rules` in repo.

### iOS service layer

```text
SeaMemories/Services/
├── AuthService.swift
├── BottleRepository.swift
├── SaveRepository.swift
└── BackendCoordinator.swift
```

### Implementation phases

| Phase | Deliverable |
|-------|-------------|
| 0 | Anonymous auth on launch ✅ scaffold |
| 1 | Tidepool save sync (load + persist) ✅ scaffold |
| 2 | Cast sync on seal |
| 3 | Fetch public bottles into sea viewport |
| 4 | Offline cache + retry queue |

---

## 13. Out of Scope (v3)

- Email/password or social login UI
- Moderation / reporting dashboard
- Push notifications
- Metal / RealityKit water
- Audio engine
- Note-back sync to server
- Real-time live sea updates (polling/refetch sufficient)
- Firebase Storage (text-only bottles)

---

## 14. Success Criteria

### Client MVP ✅

- Onboarding → wander → infinite sea loop works
- Long-press ritual, note reading, tidepool paper stack
- Cast flow with animation
- Demoable without explanation

### Backend MVP (next)

- Anonymous user created on launch
- Tidepool survives app relaunch
- Cast bottles appear in Firestore
- Other users' casts fetchable into sea (phase 3)
- Graceful offline degradation to local memory pool

---

## 15. File Structure (app)

```text
SeaMemories/
├── SeaMemoriesApp.swift
├── ContentView.swift
├── AppState.swift
├── Design/
├── Models/
│   ├── Bottle.swift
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
│   ├── ShoreView.swift          (TidepoolView)
│   ├── WriteBottleView.swift
│   └── Onboarding/
├── Components/
└── Assets.xcassets/
backend/
└── firestore.rules
```
