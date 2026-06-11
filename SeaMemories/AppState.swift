//
//  AppState.swift
//  SeaMemories
//
//  Single source of truth. Procedural bottles in the sea are computed on the
//  fly via `SeaWorld`; only user-cast and user-saved bottles are persisted in
//  this state. The home camera offset also lives here so the user keeps their
//  place when navigating away and back.
//

import CoreGraphics
import Foundation
import Observation
import SwiftData
import SwiftUI

enum AppScreen {
    case home
    case bottleFocus
    case noteReading
    case writeBottle
    case shore
}

@Observable
final class AppState {
    /// Where the user came from before entering the note reading screen.
    enum NoteOrigin: Equatable {
        case home
        case shore
        case collection(UUID)
    }
    
    /// Navigation stack for overlay screens inside the main shell.
    private(set) var screenStack: [AppScreen] = [.home]
    
    /// Which screen the app is currently showing.
    var currentScreen: AppScreen {
        screenStack.last ?? .home
    }
    
    /// The bottle the user has tapped on, used by focus + note screens.
    var selectedBottle: Bottle?
    
    /// Bottles the user has saved to their personal shore.
    var savedBottles: [Bottle] = []

    /// User-created tidepool collections.
    var tidepoolCollections: [TidepoolCollection] = []

    /// Collection drill-in from the tidepool collections row.
    var selectedCollection: TidepoolCollection?
    
    /// Bottles the user has written and cast in this session.
    var writtenBottles: [Bottle] = []
    
    /// Short replies left on someone else's bottle note.
    var notesBack: [NoteBack] = []
    
    /// Origin context for the current note reading session.
    private(set) var noteOrigin: NoteOrigin = .home

    var isNoteFromTidepool: Bool {
        switch noteOrigin {
        case .home:
            return false
        case .shore, .collection:
            return true
        }
    }

    var noteReadingCollectionID: UUID? {
        if case .collection(let id) = noteOrigin { return id }
        return nil
    }
    
    /// Persisted camera offset so panning survives navigation.
    var cameraOffset: CGSize = .zero
    
    // MARK: - Phase 2 entry
    
    var hasCompletedOnboarding: Bool = false
    var selectedWanderMode: WanderMode?
    var selectedWanderSelection: WanderSelection?
    var hasCompletedWanderChoice: Bool = false
    
    /// When leaving a note back, remember which bottle prompted the write flow.
    var noteBackParentBottleID: UUID?
    
    /// Placeholder for future location-based wandering.
    var locationPermissionGranted: Bool = false
    var hasAskedForLocation: Bool = false
    
    /// Drives the bottle-tilt opening ritual before the note appears.
    var isOpeningNote: Bool = false
    
    /// Backend sync — set by `ContentView` after launch.
    var backend: BackendCoordinator?

    /// Brief copy shown after casting a bottle; replaces the drifting count line.
    var bottleCountFeedback: String?

    private var bottleCountFeedbackTask: Task<Void, Never>?

    init() {}

    // MARK: - Sea bottle count

    var seaBottleCount: Int {
        MemoryStore.all.count + writtenBottles.count
    }

    var seaBottleCountLine: String {
        if let bottleCountFeedback {
            return bottleCountFeedback
        }
        let count = filteredMemories.count
        return count == 1 ? "1 bottle drifting" : "\(count) bottles drifting"
    }
    
    // MARK: - Wander
    
    var strictFilteredMemories: [Memory] {
        MemoryPool.memories(from: MemoryStore.all, for: selectedWanderSelection, allowFallback: false)
    }

    var filteredMemories: [Memory] {
        MemoryPool.memories(from: MemoryStore.all, for: selectedWanderSelection, allowFallback: true)
    }

    var hasFilteredSeaContent: Bool {
        !strictFilteredMemories.isEmpty || !MemoryStore.all.isEmpty
    }

    var wanderSeaSubtitle: String {
        selectedWanderSelection?.seaSubtitle ?? "open sea"
    }

    var wanderWriteContextLine: String? {
        switch selectedWanderSelection {
        case .place(let place) where !place.isOpenSea:
            return "Dropping near \(place.name)"
        case .emotion(let emotion):
            return "Carrying: \(emotion)"
        case .time(let year):
            return "Belongs to: \(year)"
        default:
            return nil
        }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
    }

    func revisitOnboarding() {
        hasCompletedOnboarding = false
        selectedWanderMode = nil
        selectedWanderSelection = nil
        hasCompletedWanderChoice = false
    }

    func completeWanderChoice(mode: WanderMode, selection: WanderSelection) {
        selectedWanderMode = mode
        selectedWanderSelection = selection
        hasCompletedWanderChoice = true
        cameraOffset = selection.defaultSeaCameraOffset
        resetToHome()
        
        switch selectedWanderMode
        {
        case .time:
            print("Selected: time")
        case .place:
            print("Selected: place")
        case .emotion:
            print("Selected: emotion")
        case .surprise:
            print("Selected: surprise")
        default:
            print("Selected: default")
        }
        print(selectedWanderSelection!.detailLabel)
    }

    func wanderAgain() {
        hasCompletedWanderChoice = false
        selectedWanderMode = nil
        selectedWanderSelection = nil
        cameraOffset = .zero
        resetToHome()
    }

    func switchWanderOnSea(_ toggle: WanderToggle) {
        let selection = toggle.defaultSelection
        guard selectedWanderMode != selection.mode else { return }
        selectedWanderMode = selection.mode
        selectedWanderSelection = selection
        cameraOffset = selection.defaultSeaCameraOffset
    }

    func resetWanderChoice() {
        wanderAgain()
    }
    
    // MARK: - Navigation
    
    /// Prepares note reading for a bottle opened from the sea canvas overlay.
    func prepareSeaBottleSession(_ bottle: Bottle) {
        selectedBottle = bottle
        noteOrigin = .home
    }
    
    /// Legacy path — pushes bottle focus onto the navigation stack (e.g. shore).
    func selectBottleFromSea(_ bottle: Bottle) {
        selectedBottle = bottle
        noteOrigin = .home
        screenStack = [.home, .bottleFocus]
    }
    
    func openNoteFromFocus() {
        isOpeningNote = false
        if screenStack.last == .home {
            screenStack = [.home, .noteReading]
        } else {
            screenStack.append(.noteReading)
        }
    }
    
    func beginOpeningNote() {
        isOpeningNote = true
    }
    
    func openNoteFromShore(_ bottle: Bottle) {
        selectedBottle = bottle
        noteOrigin = .shore
        if screenStack.last == .shore {
            pushScreen(.noteReading)
        } else {
            screenStack = [.home, .bottleFocus, .shore, .noteReading]
        }
    }

    func openNoteFromCollection(_ bottle: Bottle, collection: TidepoolCollection) {
        selectedBottle = bottle
        noteOrigin = .collection(collection.id)
        if screenStack.last == .shore {
            pushScreen(.noteReading)
        } else {
            screenStack = [.home, .bottleFocus, .shore, .noteReading]
        }
    }
    
    func releaseNote() {
        goBack()
    }
    
    func leaveNoteBack() {
        noteBackParentBottleID = selectedBottle?.id
        pushScreen(.writeBottle)
    }
    
    func openShore() {
        switch screenStack.last {
        case .shore?:
            return
        case .bottleFocus?, .noteReading?:
            pushScreen(.shore)
        case .home?:
            pushScreen(.shore)
        default:
            screenStack = [.home, .shore]
        }
    }
    
    func openWriteBottle() {
        noteBackParentBottleID = nil
        if screenStack.last == .bottleFocus {
            pushScreen(.writeBottle)
        } else {
            screenStack = [.home, .writeBottle]
        }
    }
    
    func goBack() {
        guard screenStack.count > 1 else { return }
        screenStack.removeLast()
        isOpeningNote = false
        if currentScreen == .home {
            selectedBottle = nil
        }
    }
    
    func goHome() {
        resetToHome()
    }
    
    /// Used by previews and tests to seed navigation state.
    func setScreenStackForTesting(_ stack: [AppScreen]) {
        screenStack = stack.isEmpty ? [.home] : stack
    }
    
    private func resetToHome() {
        screenStack = [.home]
        isOpeningNote = false
        selectedBottle = nil
    }
    
    private func pushScreen(_ screen: AppScreen) {
        guard screenStack.last != screen else { return }
        screenStack.append(screen)
    }
    
    // MARK: - Note back
    
    func notesBack(for bottle: Bottle) -> [NoteBack] {
        notesBack.filter { $0.parentBottleID == bottle.id }
    }
    
    func addNoteBack(body: String, tag: String, parentBottleID: UUID) {
        notesBack.append(
            NoteBack(parentBottleID: parentBottleID, body: body, tag: tag)
        )
    }
    
    // MARK: - Save / cast
    
    func loadSavedBottlesForTidepool(
        modelContext: ModelContext
    )
    {
        let descriptor = FetchDescriptor<Bottle>(
            sortBy: [SortDescriptor(\.savedAt, order: .forward)]
        )
        savedBottles = (try? modelContext.fetch(descriptor)) ?? []
    }

    func loadTidepoolCollections(modelContext: ModelContext) {
        let descriptor = FetchDescriptor<TidepoolCollection>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        tidepoolCollections = (try? modelContext.fetch(descriptor)) ?? []
    }

    var assignedBottleIDs: Set<UUID> {
        Set(tidepoolCollections.flatMap(\.bottleIDs))
    }

    func unassignedSavedBottles() -> [Bottle] {
        let assigned = assignedBottleIDs
        return savedBottles.filter { !assigned.contains($0.id) }
    }
    
    
    @discardableResult
    func saveSelectedToShore(modelContext: ModelContext) -> Bool {
        guard var bottle = selectedBottle else { return false }
        guard !savedBottles.contains(where: { $0.id == bottle.id }) else { return false }
        bottle.isSaved = true
        bottle.savedAt = Date()
        selectedBottle = bottle
        savedBottles.append(bottle)
        if let backend {
            Task {
                await backend.persistSave(bottle, wanderSelection: selectedWanderSelection)
            }
        }
        return true
    }
    
    func getCurrentBottle() -> Bottle
    {
        return selectedBottle!
    }
    
    /// Merges remote tidepool entries without duplicating local saves.
    func mergeSavedBottles(from remote: [Bottle]) {
        for bottle in remote {
            guard !savedBottles.contains(where: { $0.id == bottle.id }) else { continue }
            savedBottles.append(bottle)
        }
    }
    
    var isSelectedBottleSaved: Bool {
        guard let id = selectedBottle?.id else { return false }
        return savedBottles.contains(where: { $0.id == id })
    }

    func removeFromTidepool(_ bottle: Bottle, modelContext: ModelContext) {
        savedBottles.removeAll { $0.id == bottle.id }
        for collection in tidepoolCollections {
            collection.bottleIDs.removeAll { $0 == bottle.id }
        }
        bottle.isSaved = false
        bottle.savedAt = nil
        modelContext.delete(bottle)
        try? modelContext.save()
        goBack()
    }

    func createCollection(name: String, modelContext: ModelContext) {
        let collection = TidepoolCollection(name: name)
        modelContext.insert(collection)
        try? modelContext.save()
        tidepoolCollections.append(collection)
    }

    func deleteCollection(_ collection: TidepoolCollection, modelContext: ModelContext) {
        if selectedCollection?.id == collection.id {
            selectedCollection = nil
        }
        tidepoolCollections.removeAll { $0.id == collection.id }
        modelContext.delete(collection)
        try? modelContext.save()
    }

    func removeBottleFromCollection(
        _ bottle: Bottle,
        collectionID: UUID,
        modelContext: ModelContext
    ) {
        guard let collection = tidepoolCollections.first(where: { $0.id == collectionID }) else {
            return
        }
        collection.bottleIDs.removeAll { $0 == bottle.id }
        try? modelContext.save()
        goBack()
    }

    func assignBottleToCollection(
        _ bottle: Bottle,
        collection: TidepoolCollection,
        modelContext: ModelContext
    ) {
        guard !collection.bottleIDs.contains(bottle.id) else { return }
        collection.bottleIDs.append(bottle.id)
        try? modelContext.save()
    }
    
    func nextCastBottle(
        title: String,
        body: String,
        tag: String,
        placeTag: String = ""
    ) -> Bottle {
        let camera = cameraWorldCenter
        let cameraChunk = SeaWorld.chunkContaining(camera)
        
        let occupied: Set<ChunkID> = Set(writtenBottles.map {
            SeaWorld.chunkContaining(CGPoint(x: $0.x, y: $0.y))
        })
        
        var candidates: [(chunk: ChunkID, distance: CGFloat)] = []
        candidates.reserveCapacity(24)
        for dx in -2...2 {
            for dy in -2...2 {
                if dx == 0 && dy == 0 { continue }
                let chunk = ChunkID(cx: cameraChunk.cx + dx, cy: cameraChunk.cy + dy)
                if occupied.contains(chunk) { continue }
                let center = SeaWorld.chunkCenter(cx: chunk.cx, cy: chunk.cy)
                let distance = hypot(center.x - camera.x, center.y - camera.y)
                candidates.append((chunk, distance))
            }
        }
        candidates.sort(by: { $0.distance < $1.distance })
        
        let targetChunk = candidates.first?.chunk
        ?? ChunkID(cx: cameraChunk.cx + 1, cy: cameraChunk.cy)
        
        let center = SeaWorld.chunkCenter(cx: targetChunk.cx, cy: targetChunk.cy)
        let jx = CGFloat.random(in: -SeaWorld.jitterX...SeaWorld.jitterX)
        let jy = CGFloat.random(in: -SeaWorld.jitterY...SeaWorld.jitterY)
        
        return Bottle(
            assetName: BottleCatalog.randomAsset(),
            title: title,
            body: body,
            tag: tag,
            x: center.x + jx,
            y: center.y + jy,
            rotation: Double.random(in: -SeaWorld.maxRotation...SeaWorld.maxRotation),
            isFlipped: Bool.random(),
            scale: CGFloat.random(in: SeaWorld.scaleRange),
            placeTag: placeTag
        )
    }


    @discardableResult
    func commitCastBottle(_ bottle: Bottle) -> Bool {
        guard !writtenBottles.contains(where: { $0.id == bottle.id }) else { return false }
        writtenBottles.append(bottle)
        showBottleJoinedFeedback()
        if let backend {
            Task {
                await backend.persistCast(bottle, wanderSelection: selectedWanderSelection)
            }
        }
        Task {
            await FirestoreManager.newBottle(inputBottle: bottle)
        }
        return true
    }

    private func showBottleJoinedFeedback() {
        bottleCountFeedbackTask?.cancel()
        bottleCountFeedback = "+1 bottle joined the sea"
        bottleCountFeedbackTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            bottleCountFeedback = nil
        }
    }

    var cameraWorldCenter: CGPoint {
        CGPoint(x: -cameraOffset.width, y: -cameraOffset.height)
    }
}
