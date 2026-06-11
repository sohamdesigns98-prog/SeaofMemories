//
//  ShoreView.swift
//  SeaMemories
//
//  Tidepool — saved notes as a stacked pile of folded paper on the sea.
//

import AudioToolbox
import SwiftData
import SwiftUI

struct TidepoolView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @State private var cards: [Bottle] = []
    @State private var showNewCollectionSheet = false
    @State private var newCollectionName = ""
    @State private var dragOffset: CGSize = .zero
    @State private var dragRotation: Double = 0
    @State private var isDragging: Bool = false
    @State private var exitingCard: Bottle?
    @State private var exitOffset: CGSize = .zero
    @State private var exitRotation: Double = 0
    @State private var exitScale: CGFloat = 1
    @State private var exitYOffset: CGFloat = 0
    @State private var highlightedCollectionID: UUID?
    @State private var collectionFrames: [UUID: CGRect] = [:]
    @State private var assignmentInProgress = false
    @State private var collectionPendingDeletion: TidepoolCollection?

    private static let cardTransforms: [(rotation: Double, yOffset: CGFloat)] = [
        (-1.5, 0),
        (4, 1),
        (-7, 2),
        (10, 4),
        (-14, 6),
    ]

    private var backgroundIndices: [Int] {
        guard cards.count > 1 else { return [] }
        let topIndex = cards.count - 1
        let start = max(0, topIndex - 3)
        return Array(start ..< topIndex)
    }

    var body: some View {
        Group {
            if appState.selectedCollection != nil {
                CollectionDetailView()
            } else {
                tidepoolContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
        .sheet(isPresented: $showNewCollectionSheet) {
            newCollectionSheet
        }
        .overlay {
            if let collection = collectionPendingDeletion {
                deleteCollectionOverlay(for: collection)
            }
        }
        .animation(AppMotion.standardSpring, value: collectionPendingDeletion != nil)
    }

    private var tidepoolContent: some View {
        VStack(spacing: 0) {
            AppTopBar {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.whiteInk.opacity(0.75),
                    action: {
                        AppHaptics.light()
                        withAnimation(AppMotion.standardSpring) {
                            appState.goBack()
                        }
                    }
                )
            } trailing: {
                Color.clear
                    .frame(width: AppLayout.iconHitTarget, height: AppLayout.iconHitTarget)
                    .accessibilityHidden(true)
            }

            titleSection

            GeometryReader { proxy in
                ZStack {
                    paperStackArea
                        .position(
                            x: proxy.size.width / 2,
                            y: proxy.size.height * 0.45
                        )
                }
            }

            collectionsRow
                .padding(.top, 8)
                .padding(.bottom, 24)
        }
        .onAppear {
            appState.loadTidepoolCollections(modelContext: modelContext)
            refreshUnassignedCards()
        }
        .onChange(of: appState.savedBottles.count) { oldCount, newCount in
            syncCards(with: appState.unassignedSavedBottles(), oldCount: oldCount, newCount: newCount)
        }
        .onChange(of: appState.tidepoolCollections.count) { _, _ in
            refreshUnassignedCards()
        }
    }

    private var collectionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(appState.tidepoolCollections) { collection in
                    CollectionPileView(
                        collection: collection,
                        isHighlighted: highlightedCollectionID == collection.id,
                        suppressTap: isDragging || assignmentInProgress
                    ) {
                        AppHaptics.light()
                        withAnimation(AppMotion.standardSpring) {
                            appState.selectedCollection = collection
                        }
                    } onLongPress: {
                        AppHaptics.medium()
                        collectionPendingDeletion = collection
                    }
                }

                NewCollectionButton {
                    AppHaptics.light()
                    showNewCollectionSheet = true
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
        }
        .scrollClipDisabled()
        .onPreferenceChange(CollectionFramePreferenceKey.self) { collectionFrames = $0 }
    }

    private var newCollectionSheet: some View {
        VStack(spacing: 16) {
            Text("Name your collection")
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.inkBlue)

            TextField("e.g. summer, dreams...", text: $newCollectionName)
                .font(AppFonts.noteBody)
                .padding(12)
                .background(AppColors.paper)

            InkButton(title: "Create") {
                let trimmed = newCollectionName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { return }
                appState.createCollection(name: trimmed, modelContext: modelContext)
                newCollectionName = ""
                showNewCollectionSheet = false
            }
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationBackground(AppColors.paperSoft)
    }

    private func deleteCollectionOverlay(for collection: TidepoolCollection) -> some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(AppMotion.standardSpring) {
                        collectionPendingDeletion = nil
                    }
                }

            VStack(spacing: 16) {
                Text("Delete collection?")
                    .font(AppFonts.noteTitle)
                    .foregroundStyle(AppColors.inkBlue)
                    .multilineTextAlignment(.center)

                Text("\"\(collection.name)\" will be removed. Notes inside will return to your tidepool.")
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.mutedGray)
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    InkButton(title: "Cancel", variant: .outline, isFullWidth: true) {
                        withAnimation(AppMotion.standardSpring) {
                            collectionPendingDeletion = nil
                        }
                    }
                    InkButton(title: "Delete", variant: .outline, isFullWidth: true) {
                        withAnimation(AppMotion.standardSpring) {
                            appState.deleteCollection(collection, modelContext: modelContext)
                            collectionPendingDeletion = nil
                            refreshUnassignedCards()
                        }
                    }
                }
            }
            .padding(24)
            .background(AppColors.paperSoft)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.sheet, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.sheet, style: .continuous)
                    .stroke(AppColors.borderLight, lineWidth: 1)
            )
            .padding(.horizontal, 40)
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
        }
        .accessibilityAddTraits(.isModal)
    }

    private func refreshUnassignedCards() {
        let unassigned = appState.unassignedSavedBottles()
        let unassignedIDs = Set(unassigned.map(\.id))
        cards = cards.filter { unassignedIDs.contains($0.id) }
        let existingIDs = Set(cards.map(\.id))
        let newcomers = unassigned.filter { !existingIDs.contains($0.id) }
        cards.append(contentsOf: newcomers)
    }

    private func syncCards(with saved: [Bottle], oldCount: Int, newCount: Int) {
        if newCount > oldCount {
            let existingIDs = Set(cards.map(\.id))
            let newcomers = saved.filter { !existingIDs.contains($0.id) }
            cards.append(contentsOf: newcomers)
        } else if newCount < oldCount {
            let savedIDs = Set(saved.map(\.id))
            cards.removeAll { !savedIDs.contains($0.id) }
        }
    }

    private func collectionAt(point: CGPoint) -> TidepoolCollection? {
        guard let matchID = collectionFrames.first(where: { $0.value.contains(point) })?.key else {
            return nil
        }
        return appState.tidepoolCollections.first { $0.id == matchID }
    }

    // MARK: - Top section

    private var titleSection: some View {
        VStack(spacing: 6) {
            Text("Tidepool")
                .font(AppFonts.logo)
                .foregroundStyle(Color.white)

            Text("NOTES YOU KEPT")
                .font(AppFonts.caption)
                .tracking(2.5)
                .foregroundStyle(Color.white.opacity(0.55))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Paper stack

    private var paperStackArea: some View {
        paperStack
    }

    private var paperStack: some View {
        ZStack {
            if let exiting = exitingCard {
                PaperNoteCard(
                    bottle: exiting,
                    rotation: exitRotation,
                    yOffset: exitYOffset,
                    showsContent: false
                )
                .offset(exitOffset)
                .scaleEffect(exitScale)
                .zIndex(0)
            }

            ForEach(backgroundIndices, id: \.self) { index in
                if exitingCard?.id == cards[index].id {
                    EmptyView()
                } else {
                    let depth = cards.count - 1 - index
                    let t = Self.cardTransforms[min(depth, 4)]
                    let isNextCard = index == cards.count - 2
                    PaperNoteCard(
                        bottle: cards[index],
                        rotation: t.rotation,
                        yOffset: t.yOffset,
                        showsContent: isNextCard
                    )
                    .scaleEffect(1 - CGFloat(depth) * 0.03)
                    .zIndex(Double(index) + 1)
                }
            }

            if let top = cards.last {
                PaperNoteCard(
                    bottle: top,
                    rotation: dragRotation,
                    yOffset: 0,
                    showsContent: true
                )
                .offset(dragOffset)
                .scaleEffect(isDragging ? 1.03 : 1.0)
                .shadow(
                    color: Color.black.opacity(isDragging ? 0.18 : 0.10),
                    radius: isDragging ? 24 : 10,
                    x: 0, y: isDragging ? 14 : 6
                )
                .zIndex(Double(cards.count))
                .gesture(cardDragGesture)
                .onTapGesture {
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        appState.openNoteFromShore(top)
                    }
                }
                .accessibilityLabel("Saved note, drag to shuffle or assign to a collection")
                .accessibilityAddTraits(.isButton)
            } else {
                PaperNoteCard(
                    bottle: nil,
                    rotation: Self.cardTransforms[0].rotation,
                    yOffset: Self.cardTransforms[0].yOffset,
                    showsContent: true
                )
                .accessibilityLabel("No saved notes")
            }
        }
    }

    private var cardDragGesture: some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .global)
            .onChanged { value in
                isDragging = true
                dragOffset = value.translation
                let maxRotation: Double = 12
                dragRotation = Double(value.translation.width / 18)
                    .clamped(to: -maxRotation...maxRotation)
                highlightedCollectionID = collectionAt(point: value.location)?.id
            }
            .onEnded { value in
                if let collection = collectionAt(point: value.location) {
                    assignToCollection(collection, startOffset: value.translation)
                } else {
                    let threshold: CGFloat = 80
                    let vx = value.predictedEndTranslation.width
                    let vy = value.predictedEndTranslation.height
                    let distance = sqrt(vx * vx + vy * vy)

                    if distance > threshold {
                        isDragging = false
                        highlightedCollectionID = nil
                        sendToBack(startOffset: value.translation)
                    } else {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                            isDragging = false
                            highlightedCollectionID = nil
                            dragOffset = .zero
                            dragRotation = 0
                        }
                    }
                }
            }
    }

    private func sendToBack(startOffset: CGSize) {
        guard !cards.isEmpty else { return }
        AppHaptics.soft()
        AudioServicesPlaySystemSound(1104)

        let swiped = cards.removeLast()
        cards.insert(swiped, at: 0)

        let carriedOffset = dragOffset == .zero ? startOffset : dragOffset
        let startRotation = dragRotation
        let backTransform = Self.cardTransforms[min(cards.count - 1, 4)]
        let backScale = 1 - CGFloat(max(cards.count - 1, 1)) * 0.03

        exitingCard = swiped
        exitOffset = carriedOffset
        exitRotation = startRotation
        exitScale = 1.03
        exitYOffset = 0

        dragOffset = .zero
        dragRotation = 0

        withAnimation(.easeOut(duration: 0.38)) {
            exitOffset = CGSize(width: carriedOffset.width * 0.12, height: 56)
            exitRotation = backTransform.rotation
            exitYOffset = backTransform.yOffset
            exitScale = backScale
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 400_000_000)
            exitingCard = nil
            exitOffset = .zero
            exitRotation = 0
            exitScale = 1
            exitYOffset = 0
        }
    }

    private func assignToCollection(_ collection: TidepoolCollection, startOffset: CGSize) {
        guard let bottle = cards.last else { return }

        assignmentInProgress = true
        AppHaptics.success()
        AudioServicesPlaySystemSound(1104)
        appState.assignBottleToCollection(bottle, collection: collection, modelContext: modelContext)

        let carriedOffset = dragOffset == .zero ? startOffset : dragOffset
        let startRotation = dragRotation

        cards.removeLast()
        isDragging = false
        highlightedCollectionID = nil

        exitingCard = bottle
        exitOffset = carriedOffset
        exitRotation = startRotation
        exitScale = 1.03
        exitYOffset = 0

        dragOffset = .zero
        dragRotation = 0

        withAnimation(.easeOut(duration: 0.32)) {
            exitOffset = CGSize(width: carriedOffset.width * 0.15, height: 160)
            exitRotation = 0
            exitScale = 0.25
            exitYOffset = 0
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 320_000_000)
            exitingCard = nil
            exitOffset = .zero
            exitRotation = 0
            exitScale = 1
            exitYOffset = 0
            assignmentInProgress = false
        }
    }
}

// MARK: - Collection detail

private struct CollectionDetailView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @State private var cards: [Bottle] = []
    @State private var dragOffset: CGSize = .zero
    @State private var dragRotation: Double = 0
    @State private var isDragging = false
    @State private var exitingCard: Bottle?
    @State private var exitOffset: CGSize = .zero
    @State private var exitRotation: Double = 0
    @State private var exitScale: CGFloat = 1
    @State private var exitYOffset: CGFloat = 0

    private static let cardTransforms: [(rotation: Double, yOffset: CGFloat)] = [
        (-1.5, 0),
        (4, 1),
        (-7, 2),
        (10, 4),
        (-14, 6),
    ]

    private var collection: TidepoolCollection? {
        appState.selectedCollection
    }

    private var backgroundIndices: [Int] {
        guard cards.count > 1 else { return [] }
        let topIndex = cards.count - 1
        let start = max(0, topIndex - 3)
        return Array(start ..< topIndex)
    }

    var body: some View {
        VStack(spacing: 0) {
            AppTopBar {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.whiteInk.opacity(0.75),
                    action: {
                        AppHaptics.light()
                        withAnimation(AppMotion.standardSpring) {
                            appState.selectedCollection = nil
                        }
                    }
                )
            } trailing: {
                Color.clear
                    .frame(width: AppLayout.iconHitTarget, height: AppLayout.iconHitTarget)
                    .accessibilityHidden(true)
            }

            if let collection {
                Text(collection.name)
                    .font(AppFonts.logo)
                    .foregroundStyle(AppColors.paper)
                    .padding(.top, 4)
            }

            if cards.isEmpty {
                Spacer()
                Text("nothing here yet")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.paper.opacity(0.6))
                Spacer()
            } else {
                GeometryReader { proxy in
                    collectionCardStack
                        .position(
                            x: proxy.size.width / 2,
                            y: proxy.size.height * 0.45
                        )
                }
            }
        }
        .onAppear { reloadCards() }
        .onChange(of: appState.selectedCollection?.id) { _, _ in reloadCards() }
        .onChange(of: appState.selectedCollection?.bottleIDs.count) { _, _ in reloadCards() }
        .onChange(of: appState.savedBottles.count) { _, _ in reloadCards() }
        .onChange(of: appState.currentScreen) { _, _ in
            if appState.currentScreen == .shore, appState.selectedCollection != nil {
                reloadCards()
            }
        }
    }

    private func reloadCards() {
        guard let collection else {
            cards = []
            return
        }
        let savedByID = Dictionary(uniqueKeysWithValues: appState.savedBottles.map { ($0.id, $0) })
        cards = collection.bottleIDs.compactMap { savedByID[$0] }
    }

    private var collectionCardStack: some View {
        ZStack {
            if let exiting = exitingCard {
                PaperNoteCard(
                    bottle: exiting,
                    rotation: exitRotation,
                    yOffset: exitYOffset,
                    showsContent: false
                )
                .offset(exitOffset)
                .scaleEffect(exitScale)
                .zIndex(0)
            }

            ForEach(backgroundIndices, id: \.self) { index in
                if exitingCard?.id == cards[index].id {
                    EmptyView()
                } else {
                    let depth = cards.count - 1 - index
                    let t = Self.cardTransforms[min(depth, 4)]
                    let isNextCard = index == cards.count - 2
                    PaperNoteCard(
                        bottle: cards[index],
                        rotation: t.rotation,
                        yOffset: t.yOffset,
                        showsContent: isNextCard
                    )
                    .scaleEffect(1 - CGFloat(depth) * 0.03)
                    .zIndex(Double(index) + 1)
                }
            }

            if let top = cards.last {
                PaperNoteCard(
                    bottle: top,
                    rotation: dragRotation,
                    yOffset: 0,
                    showsContent: true
                )
                .offset(dragOffset)
                .scaleEffect(isDragging ? 1.03 : 1.0)
                .shadow(
                    color: Color.black.opacity(isDragging ? 0.18 : 0.10),
                    radius: isDragging ? 24 : 10,
                    x: 0, y: isDragging ? 14 : 6
                )
                .zIndex(Double(cards.count))
                .gesture(collectionDragGesture)
                .onTapGesture {
                    guard let collection else { return }
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        appState.openNoteFromCollection(top, collection: collection)
                    }
                }
                .accessibilityLabel("Saved note in \(collection?.name ?? "collection"), drag to shuffle")
                .accessibilityAddTraits(.isButton)
            }
        }
    }

    private var collectionDragGesture: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                isDragging = true
                dragOffset = value.translation
                let maxRotation: Double = 12
                dragRotation = Double(value.translation.width / 18)
                    .clamped(to: -maxRotation...maxRotation)
            }
            .onEnded { value in
                let threshold: CGFloat = 80
                let vx = value.predictedEndTranslation.width
                let vy = value.predictedEndTranslation.height
                let distance = sqrt(vx * vx + vy * vy)

                if distance > threshold {
                    isDragging = false
                    sendToBack(startOffset: value.translation)
                } else {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                        isDragging = false
                        dragOffset = .zero
                        dragRotation = 0
                    }
                }
            }
    }

    private func sendToBack(startOffset: CGSize) {
        guard !cards.isEmpty, let collection else { return }
        AppHaptics.soft()
        AudioServicesPlaySystemSound(1104)

        let swiped = cards.removeLast()
        cards.insert(swiped, at: 0)
        collection.bottleIDs = cards.map(\.id)
        try? modelContext.save()

        let carriedOffset = dragOffset == .zero ? startOffset : dragOffset
        let startRotation = dragRotation
        let backTransform = Self.cardTransforms[min(cards.count - 1, 4)]
        let backScale = 1 - CGFloat(max(cards.count - 1, 1)) * 0.03

        exitingCard = swiped
        exitOffset = carriedOffset
        exitRotation = startRotation
        exitScale = 1.03
        exitYOffset = 0

        dragOffset = .zero
        dragRotation = 0

        withAnimation(.easeOut(duration: 0.38)) {
            exitOffset = CGSize(width: carriedOffset.width * 0.12, height: 56)
            exitRotation = backTransform.rotation
            exitYOffset = backTransform.yOffset
            exitScale = backScale
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 400_000_000)
            exitingCard = nil
            exitOffset = .zero
            exitRotation = 0
            exitScale = 1
            exitYOffset = 0
        }
    }
}

// MARK: - Collection frame tracking

private struct CollectionFramePreferenceKey: PreferenceKey {
    static var defaultValue: [UUID: CGRect] = [:]

    static func reduce(value: inout [UUID: CGRect], nextValue: () -> [UUID: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}

// MARK: - Collection pile

private struct CollectionPileView: View {
    let collection: TidepoolCollection
    let isHighlighted: Bool
    let suppressTap: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void

    private static let pileSize = CGSize(width: 80, height: 100)
    private static let maxVisibleSheets = 7
    private static let pileTransforms: [(rotation: Double, x: CGFloat, y: CGFloat)] = [
        (-12, -4, 5),
        (8, 3, 3),
        (-7, -2, 2),
        (5, 2, 1),
        (-4, -1, 0),
        (3, 1, -1),
        (-2, 0, -2),
    ]

    private var noteCount: Int { collection.bottleIDs.count }

    private var visibleSheetCount: Int {
        if noteCount == 0 { return 1 }
        return min(noteCount, Self.maxVisibleSheets)
    }

    private var overflowCount: Int {
        max(0, noteCount - Self.maxVisibleSheets)
    }

    private func pileTransform(for index: Int) -> (rotation: Double, x: CGFloat, y: CGFloat) {
        let presetIndex = min(index, Self.pileTransforms.count - 1)
        let base = Self.pileTransforms[presetIndex]
        let tighten = min(1.0, 3.0 / CGFloat(max(visibleSheetCount, 1)))
        let depthBoost = CGFloat(max(visibleSheetCount - 1 - index, 0)) * 0.3 * tighten
        return (
            base.rotation * tighten,
            base.x * tighten,
            base.y * tighten + depthBoost
        )
    }

    var body: some View {
        ZStack {
            ForEach(0 ..< visibleSheetCount, id: \.self) { index in
                let t = pileTransform(for: index)
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(AppColors.paper)
                    .frame(width: Self.pileSize.width, height: Self.pileSize.height)
                    .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    .rotationEffect(.degrees(t.rotation))
                    .offset(x: t.x, y: t.y)
                    .zIndex(Double(index))
            }

            Text(collection.name)
                .font(Font.custom(AppFonts.caveatSemiBold, size: 13))
                .foregroundStyle(AppColors.inkBlue)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 8)
                .frame(width: Self.pileSize.width - 8)
                .zIndex(Double(visibleSheetCount + 1))

            if overflowCount > 0 {
                Text("+\(overflowCount)")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.inkBlue)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(AppColors.paper.opacity(0.92))
                    .clipShape(Capsule())
                    .offset(x: Self.pileSize.width * 0.22, y: -Self.pileSize.height * 0.32)
                    .zIndex(Double(visibleSheetCount + 2))
            }
        }
        .padding(12)
        .fixedSize()
        .animation(AppMotion.standardSpring, value: visibleSheetCount)
        .overlay {
            if isHighlighted {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(AppColors.whiteInk.opacity(0.85), lineWidth: 2)
                    .padding(4)
            }
        }
        .scaleEffect(isHighlighted ? 1.06 : 1.0)
        .animation(AppMotion.standardSpring, value: isHighlighted)
        .background {
            GeometryReader { geo in
                Color.clear.preference(
                    key: CollectionFramePreferenceKey.self,
                    value: [collection.id: geo.frame(in: .global).insetBy(dx: -16, dy: -16)]
                )
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard !suppressTap else { return }
            onTap()
        }
        .onLongPressGesture(minimumDuration: 0.45) {
            guard !suppressTap else { return }
            onLongPress()
        }
        .accessibilityLabel("Collection, \(collection.name), \(noteCount) notes")
        .accessibilityHint("Long press to delete collection")
        .accessibilityAddTraits(.isButton)
    }
}

private struct NewCollectionButton: View {
    let onTap: () -> Void

    private static let size = CGSize(width: 80, height: 100)

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(AppColors.paper.opacity(0.5))
                    .frame(width: Self.size.width, height: Self.size.height)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(
                                AppColors.inkBlue.opacity(0.4),
                                style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                            )
                    )

                Text("+")
                    .font(AppFonts.regular(24))
                    .foregroundStyle(AppColors.inkBlue)
            }
            .padding(12)
        }
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityLabel("Create new collection")
    }
}

// MARK: - Paper card

private struct PaperNoteCard: View {
    let bottle: Bottle?
    let rotation: Double
    let yOffset: CGFloat
    let showsContent: Bool

    private static let cardWidth: CGFloat = 260
    private static let cardHeight: CGFloat = 280
    private static let paperFill = AppColors.paper

    var body: some View {
        cardFace
            .frame(width: Self.cardWidth, height: Self.cardHeight)
            .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)
            .shadow(color: Color.black.opacity(0.14), radius: 10, x: 0, y: 6)
            .shadow(color: Color.black.opacity(0.07), radius: 20, x: 0, y: 12)
            .rotationEffect(.degrees(rotation))
            .offset(y: yOffset)
    }

    private var cardFace: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Self.paperFill)

            Rectangle()
                .fill(Color.white.opacity(0.04))
                .blendMode(.overlay)

            Rectangle()
                .fill(Color.black.opacity(0.06))
                .frame(height: 0.5)
                .padding(.horizontal, 16)

            if showsContent {
                cardContent
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }

    @ViewBuilder
    private var cardContent: some View {
        if let bottle {
            VStack(spacing: 0) {
                BottleAssetView(assetName: bottle.assetName, tint: AppColors.inkDark)
                    .frame(height: 52)
                    .padding(.top, 20)

                Spacer(minLength: 8)

                Text(bottle.title)
                    .font(AppFonts.logo)
                    .foregroundStyle(AppColors.inkBlue)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 16)

                Text(Self.displayEmotion(bottle.tag))
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.mutedGray)
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 20)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            Text("nothing here yet")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.mutedGray)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    private static func displayEmotion(_ tag: String) -> String {
        tag.prefix(1).uppercased() + tag.dropFirst()
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

#Preview("With saved bottles") {
    let state = AppState()
    state.savedBottles = [
        Bottle(
            assetName: "bottle_05",
            title: "A Rainy Tuesday",
            body: "Nothing happened. I made tea. It rained for six hours and I watched it from the couch and felt okay about everything.",
            tag: "I noticed this",
            x: 0,
            y: 0,
            rotation: 0,
            scale: 0,
            isSaved: true,
            placeTag: "Home",
            savedAt: Date().addingTimeInterval(-259_200)
        ),
        Bottle(
            assetName: "bottle_07",
            title: "Almost Goodbye",
            body: "We stood at the gate for longer than we needed to. Neither of us said the thing we were actually thinking.",
            tag: "a goodbye",
            x: 0,
            y: 0,
            rotation: 0,
            scale: 0,
            isSaved: true,
            placeTag: "Airport",
            savedAt: Date().addingTimeInterval(-172_800)
        ),
        Bottle(
            assetName: "bottle_01",
            title: "Garlic Bread",
            body: "It was the best garlic bread I have ever had and no one believed me when I said that. I still think about it.",
            tag: "something small",
            x: 0,
            y: 0,
            rotation: 0,
            scale: 0,
            isSaved: true,
            placeTag: "Surry Hills",
            savedAt: Date().addingTimeInterval(-86400)
        ),
        Bottle(
            assetName: "bottle_03",
            title: "The Bar in Newtown",
            body: "We sat by the window and watched it rain on King Street. You laughed at something I said and I forgot the rest of the night, but not that.",
            tag: "a rainy day",
            x: 0,
            y: 0,
            rotation: 0,
            scale: 0,
            isSaved: true,
            placeTag: "Newtown",
            savedAt: Date()
        ),
    ]
    state.selectedWanderMode = .place
    state.selectedWanderSelection = .place(WanderCatalog.mockPlaces[0])
    state.hasCompletedWanderChoice = true
    state.setScreenStackForTesting([.home, .bottleFocus, .shore])
    return TidepoolView()
        .environment(state)
}

#Preview("Empty tidepool") {
    let state = AppState()
    state.selectedWanderMode = .time
    state.selectedWanderSelection = .time("2024")
    state.hasCompletedWanderChoice = true
    state.setScreenStackForTesting([.home, .bottleFocus, .shore])
    return TidepoolView()
        .environment(state)
}
