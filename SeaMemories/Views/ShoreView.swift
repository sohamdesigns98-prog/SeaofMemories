//
//  ShoreView.swift
//  SeaMemories
//
//  Tidepool — saved notes as a stacked pile of folded paper on the sea.
//

import AudioToolbox
import SwiftUI

struct TidepoolView: View {
    @Environment(AppState.self) private var appState
    @State private var cards: [Bottle] = []
    @State private var dragOffset: CGSize = .zero
    @State private var dragRotation: Double = 0
    @State private var isDragging: Bool = false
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

            bottomTabBar
                .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
        .onAppear { cards = appState.savedBottles.reversed() }
        .onChange(of: appState.savedBottles.count) { oldCount, newCount in
            syncCards(with: appState.savedBottles, oldCount: oldCount, newCount: newCount)
        }
    }

    private func syncCards(with saved: [Bottle], oldCount: Int, newCount: Int) {
        if newCount > oldCount {
            let existingIDs = Set(cards.map(\.id))
            let newcomers = saved.filter { !existingIDs.contains($0.id) }
            cards.insert(contentsOf: newcomers.reversed(), at: 0)
        } else if newCount < oldCount {
            let savedIDs = Set(saved.map(\.id))
            cards.removeAll { !savedIDs.contains($0.id) }
        }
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
                .accessibilityLabel("Saved note, drag to shuffle")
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

    // MARK: - Bottom tab bar

    private static let tidepoolTabLabels = ["PLACES", "TIME", "EMOTIONS"]

    private var bottomTabBar: some View {
        let toggles = WanderToggle.allCases
        return HStack {
            wanderTab(label: Self.tidepoolTabLabels[0], toggle: toggles[0])
            Spacer()
            wanderTab(label: Self.tidepoolTabLabels[1], toggle: toggles[1])
            Spacer()
            wanderTab(label: Self.tidepoolTabLabels[2], toggle: toggles[2])
        }
        .padding(.horizontal, 40)
    }

    private func wanderTab(label: String, toggle: WanderToggle) -> some View {
        let isActive = appState.selectedWanderMode == toggle.mode

        return Button {
            AppHaptics.light()
            withAnimation(AppMotion.standardSpring) {
                appState.switchWanderOnSea(toggle)
            }
        } label: {
            Text(label)
                .font(isActive ? AppFonts.bodyEmphasis : AppFonts.caption)
                .tracking(1.8)
                .foregroundStyle(isActive ? Color.white : Color.white.opacity(0.4))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? .isSelected : [])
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
