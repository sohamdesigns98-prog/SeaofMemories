# Sea of Bottle Notes — Current Build

**Last updated:** June 3, 2026  
**Platform:** iOS 17+, iPhone portrait  
**Stack:** SwiftUI only · local state · no backend  
**Repo:** `https://github.com/sohamdesigns98-prog/SeaMemories.git`  
**Bundle ID:** `app.SeaMemories`

---

## 1. Build status

| Area | Status |
|------|--------|
| Compiles locally | ✅ Debug build succeeds (iOS Simulator) |
| Core loop (tap → focus → read → save/echo/release) | ✅ Implemented |
| Infinite pannable sea | ✅ Implemented |
| Write & cast bottle | ✅ Implemented |
| Shore (saved bottles) | ✅ Implemented |
| Backend / persistence across launches | ❌ Not started |
| Git: full app committed | ⚠️ Partial — only asset commit on `main` |

### Git snapshot

| Commit | Contents |
|--------|----------|
| `2aa127a` | Initial Commit (Xcode scaffold) |
| `a08daf1` | Bottle + rolled note PDF assets (20 files) |

**Uncommitted local work:** all Swift source, fonts, design system, procedural sea, asset renames (`rolled_note`, `bottle_04`), and `project.pbxproj` updates.

---

## 2. Product goal (MVP)

A quiet, reflective iOS app where users explore anonymous memories in hand-drawn bottles, save meaningful ones to a personal shore, and cast their own small moments into the sea.

**Core loop**

```text
Open app → pan infinite sea → tap bottle → focus → open note → read
  → save to shore | echo back (write) | release
  → cast new bottle → return to sea
```

---

## 3. What's built (by plan phase)

### Phase 1 — Foundation ✅ (extended)

| File | Role |
|------|------|
| `SeaMemoriesApp.swift` | App entry; CoreText font registration at launch |
| `AppState.swift` | `@Observable` state, enum navigation, camera offset, save/cast |
| `Bottle.swift` | Core model; world coordinates (`x`, `y` in points) |
| `ContentView.swift` | Screen router (no `NavigationStack`) |

**Deviations from original plan**

- No static `all bottles in the sea` array — sea is procedural via `SeaWorld`
- `cameraOffset` persists pan position across navigation
- `writtenBottles` + `savedBottles` stored in memory only (session scope)

### Phase 2 — Design system ✅

| File | Role |
|------|------|
| `Design/DesignSystem.swift` | Colors, typography tokens, motion, layout, haptics |

**Colors**

- `seaBlue` / `inkBlue` — `#1551F2`
- `paper` — warm off-white note background
- `bottleCream` — `#FCFBF6` for bottle tint
- `inkDark`, `mutedGray`, `whiteInk`

**Typography**

- **Publico Text Roman** — display titles / logo (`AppFonts.logo`, `AppFonts.onboardingTitle`)
- **Geist Mono** — all UI, notes, buttons (Regular / Medium / SemiBold)

**Fonts bundled**

- `Fonts/publico-text-roman.otf`
- `Fonts/GeistMono-Regular.ttf`, `-Medium.ttf`, `-SemiBold.ttf`, `-Bold.ttf`
- Registered via `INFOPLIST_KEY_UIAppFonts` + runtime `FontLoader`

**UI conventions**

- Sharp rectangular buttons (`buttonCornerRadius: 0`)
- Minimal, content-hugging buttons
- Shared spring: `response: 0.5, dampingFraction: 0.78`

### Phase 3 — Bottle model ✅ (extended)

- Properties match plan: `id`, `assetName`, `title`, `body`, `tag`, `x`, `y`, `rotation`, `scale`, `isSaved`
- `x`/`y` are **world coordinates**, not normalized screen positions
- Sample data replaced by `SeaWorld` + `MemoryPool`
- `Bottle.previewSamples` for SwiftUI previews

### Phase 4 — Home sea ✅ (redesigned)

| File | Role |
|------|------|
| `Views/HomeSeaView.swift` | Infinite pannable canvas |
| `Components/BottleAssetView.swift` | Template-rendered cream bottles |
| `Components/FloatingBottleView.swift` | Bobbing bottle + tap (76×162 base) |
| `Components/InkButton.swift` | Minimal Geist Mono buttons |

**Home screen today**

- Full-screen electric blue background
- Publico title: *"sea of bottle notes"*
- **No home buttons** (per latest direction)
- Drag to pan in all directions (`DragGesture`, `minimumDistance: 6`)
- Viewport culling — only visible chunks rendered
- Tap bottle → haptic → `BottleFocusView`

**Not as originally specced**

- Not a fixed scatter of 9 bottles
- No "Add bottle" on home (moved to focus screen)

### Phase 5 — Bottle focus ✅

| File | `Views/BottleFocusView.swift` |

- Enlarged selected bottle with idle bob
- Actions: **Open Note**, **Add your own**
- Links: **← back to sea**, **shore →**
- Respects Reduce Motion

### Phase 6 — Note reading ✅

| File | Role |
|------|------|
| `Views/NoteReadingView.swift` | Paper screen + actions |
| `Components/TypewriterText.swift` | Character reveal; tap to skip |

- Warm paper background
- `rolled_note` asset at top
- Title (Geist Mono SemiBold), tag, divider, body
- Typewriter on first read; **instant on re-read from shore**
- Actions: **Save to Shore**, **Echo Back**, **Release**
- Duplicate save prevention via `AppState.saveSelectedToShore()`

### Phase 7 — Shore ✅

| File | `Views/ShoreView.swift` |

- Saved bottles in soft scatter layout
- Empty state when none saved
- Tap saved bottle → `NoteReadingView` (skip typewriter)
- **back to sea** button

### Phase 8 — Write bottle ✅

| File | `Views/WriteBottleView.swift` |

- Max **280 characters**
- 6 tag chips (rectangular, Geist Mono)
- **Seal Bottle** → upward cast animation (~1.1s)
- New bottle placed in nearest free world chunk via `AppState.nextCastBottle()`
- Committed with `commitCastBottle()` after animation

### Phase 9 — Micro-interactions ✅ (partial)

| Feature | Status |
|---------|--------|
| Bottle bobbing | ✅ |
| Tap / open / save / seal haptics | ✅ |
| Typewriter reveal | ✅ |
| Cast animation | ✅ |
| Reduce Motion (bobbing, typewriter) | ✅ |
| Button press animation | ✅ (`InkButtonPressStyle`) |

---

## 4. Procedural sea architecture

### `MemoryPool.swift`

- **15 Sydney bottle notes** with title, full story, write tag, and wander metadata (time / place / feeling)
- Tags align with write flow: *a rainy day*, *a goodbye*, *something small*, etc.

### `SeaWorld.swift`

Infinite world generation:

| Parameter | Value | Purpose |
|-----------|-------|---------|
| `chunkSizeX` | 150pt | Cell width |
| `chunkSizeY` | 220pt | Cell height (tall bottles) |
| `rowStaggerX` | 75pt | Odd rows offset — breaks grid columns |
| `jitterX` / `jitterY` | ±22 / ±18 | Per-bottle randomness within cell |
| `maxRotation` | ±5° | Hand-thrown feel |
| `scaleRange` | 0.90–1.05 | Size variation |
| `emptyChunkProbability` | 8% | Natural open-water gaps |

**Layout guarantees**

- At most **one bottle per chunk**
- No overlap between neighbours (including staggered diagonals)
- Deterministic per chunk (stable IDs via `SeededGenerator` + `deterministicUUID`)
- User-cast bottles **replace** procedural bottles in their chunk

**Density**

- ~10 bottles visible on a typical iPhone viewport
- Balanced: not cluttered, not empty

### Camera & viewport (`HomeSeaView`)

- `appState.cameraOffset` + live drag offset
- Viewport expanded by 240pt padding for smooth edge appearance
- Procedural + user bottles merged; user-occupied chunks excluded from procedural pass

---

## 5. Navigation map

```text
ContentView (AppState.currentScreen)
├── .home              → HomeSeaView
├── .bottleFocus       → BottleFocusView
├── .noteReading       → NoteReadingView
├── .writeBottle       → WriteBottleView
└── .shore             → ShoreView
```

No tab bar, no navigation bar, no system sheets for main flows.

---

## 6. Assets

**In use (working tree)**

| Asset | Purpose |
|-------|---------|
| `bottle_01` … `bottle_09` | Bottle illustrations (PDF, template tint) |
| `rolled_note` | Note reading header |

**Cleanup in progress**

- Duplicate sets: `Rolled note.imageset` vs `rolled_note.imageset`
- Duplicate jar: `bottle_04 1.imageset` vs `bottle_04.imageset`
- Bottle `Contents.json` updated for template rendering + vector preservation

**Bottle rendering**

- Template mode → tinted `AppColors.bottleCream` (`#FCFBF6`)

---

## 7. Explicitly out of scope

Per PRD and plan — **not implemented**:

- Supabase / backend
- User accounts / auth
- Metal / RealityKit
- Audio (`AVAudioEngine`)
- Push notifications
- CoreMotion
- Persistence across app relaunch
- Network features

---

## 8. Known gaps & follow-ups

1. **Git** — App code not committed; remote may need manual `git push -u origin main` with GitHub auth.
2. **Asset dedup** — Resolve duplicate image sets before next commit.
3. **Persistence** — `savedBottles`, `writtenBottles`, and `cameraOffset` reset on relaunch.
4. **Xcode project** — New Swift files/folders may need to be added to target if not already in `project.pbxproj` (verify Copy Bundle Resources for fonts).
5. **PRD drift** — Home no longer has bottom "Add bottle"; shore entry is via focus screen link.

---

## 9. How to run

```bash
cd /Users/sohammundhe/Desktop/SeaMemories
open SeaMemories.xcodeproj
# Select iPhone simulator → Run (⌘R)
```

Or:

```bash
xcodebuild -project SeaMemories.xcodeproj \
  -scheme SeaMemories \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build
```

---

## 10. File tree (app source)

```text
SeaMemories/
├── SeaMemoriesApp.swift
├── ContentView.swift
├── AppState.swift
├── Design/
│   └── DesignSystem.swift
├── Models/
│   ├── Bottle.swift
│   ├── MemoryPool.swift
│   └── SeaWorld.swift
├── Components/
│   ├── BottleAssetView.swift
│   ├── FloatingBottleView.swift
│   ├── InkButton.swift
│   └── TypewriterText.swift
├── Views/
│   ├── HomeSeaView.swift
│   ├── BottleFocusView.swift
│   ├── NoteReadingView.swift
│   ├── ShoreView.swift
│   └── WriteBottleView.swift
├── Fonts/
│   └── (Caveat + Geist Mono .ttf)
└── Assets.xcassets/
    └── bottle_01…09, rolled_note, AppIcon
```

---

## 11. Suggested next build steps

1. Commit remaining app source + asset cleanup as one or more logical commits
2. Add local persistence (`UserDefaults` or SwiftData) for shore + written bottles
3. Remove duplicate asset catalogs
4. Optional: subtle fade-in at viewport edges, haptic on pan settle
5. Optional: onboarding empty state for first launch
