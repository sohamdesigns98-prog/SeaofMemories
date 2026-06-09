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
    @State private var currentIndex: Int = 0

    private static let cardTransforms: [(rotation: Double, yOffset: CGFloat)] = [
        (-1.5, 0),
        (4, 1),
        (-7, 2),
        (10, 4),
        (-14, 6),
    ]

    private var stackCardCount: Int {
        if appState.savedBottles.isEmpty { return 1 }
        return min(appState.savedBottles.count, 5)
    }

    private var currentBottle: Bottle? {
        guard !appState.savedBottles.isEmpty,
              currentIndex >= 0,
              currentIndex < appState.savedBottles.count
        else { return nil }
        return appState.savedBottles[currentIndex]
    }

    var body: some View {
        ZStack {
            AppColors.seaBlue
                .ignoresSafeArea()

            GeometryReader { proxy in
                VStack(spacing: 0) {
                    topSection
                    Spacer(minLength: 0)
                    bottomTabBar
                        .padding(.bottom, 20)
                }

                paperStackArea
                    .position(
                        x: proxy.size.width / 2,
                        y: proxy.size.height * 0.45
                    )
            }
        }
        .onAppear {
            currentIndex = lastSavedIndex
        }
        .onChange(of: appState.savedBottles.count) { _, _ in
            currentIndex = lastSavedIndex
        }
    }

    private var lastSavedIndex: Int {
        guard !appState.savedBottles.isEmpty else { return 0 }
        return appState.savedBottles.count - 1
    }

    private func playPageSound() {
        AudioServicesPlaySystemSound(1104)
    }

    private func flipToIndex(_ newIndex: Int) {
        guard newIndex != currentIndex else { return }
        AppHaptics.light()
        playPageSound()
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
            currentIndex = newIndex
        }
    }

    private func handleSwipeEnd(translation: CGFloat) {
        guard !appState.savedBottles.isEmpty else { return }
        let lastIndex = appState.savedBottles.count - 1
        if translation < -40 {
            flipToIndex(min(currentIndex + 1, lastIndex))
        } else if translation > 40 {
            flipToIndex(max(currentIndex - 1, 0))
        }
    }

    // MARK: - Top section

    private var topSection: some View {
        ZStack(alignment: .top) {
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

            HStack(alignment: .center) {
                backButton
                Spacer(minLength: 0)
            }
            .padding(.horizontal, AppLayout.screenHorizontalPadding)
        }
        .padding(.top, 56)
    }

    private var backButton: some View {
        Button {
            AppHaptics.light()
            withAnimation(AppMotion.standardSpring) {
                appState.goBack()
            }
        } label: {
            Image(systemName: "arrow.left")
                .font(AppFonts.body)
                .foregroundStyle(Color.white.opacity(0.8))
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }

    // MARK: - Paper stack

    private var paperStackArea: some View {
        VStack(spacing: 20) {
            paperStack
            if appState.savedBottles.count > 1 {
                PageDots(
                    count: appState.savedBottles.count,
                    currentIndex: currentIndex,
                    style: .onSea
                )
            }
        }
    }

    private var paperStack: some View {
        ZStack {
            if stackCardCount > 1 {
                ForEach((1 ..< stackCardCount).reversed(), id: \.self) { index in
                    let transform = Self.cardTransforms[index]
                    PaperNoteCard(
                        rotation: transform.rotation,
                        yOffset: transform.yOffset,
                        isTopCard: false,
                        isEmpty: false,
                        noteBody: nil
                    )
                }
            }

            topPaperCard
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    handleSwipeEnd(translation: value.translation.width)
                }
        )
        .onTapGesture {
            guard let bottle = currentBottle else { return }
            AppHaptics.light()
            withAnimation(AppMotion.standardSpring) {
                appState.openNoteFromShore(bottle)
            }
        }
        .accessibilityLabel(
            appState.savedBottles.isEmpty
                ? "No saved notes"
                : "Saved note \(currentIndex + 1) of \(appState.savedBottles.count)"
        )
        .accessibilityAddTraits(appState.savedBottles.isEmpty ? [] : .isButton)
    }

    @ViewBuilder
    private var topPaperCard: some View {
        let transform = Self.cardTransforms[0]
        PaperNoteCard(
            rotation: transform.rotation,
            yOffset: transform.yOffset,
            isTopCard: true,
            isEmpty: appState.savedBottles.isEmpty,
            noteBody: currentBottle?.body
        )
        .id(currentIndex)
        .transition(
            .asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            )
        )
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
    let rotation: Double
    let yOffset: CGFloat
    let isTopCard: Bool
    let isEmpty: Bool
    let noteBody: String?

    private static let paperFill = Color(red: 0xF5 / 255, green: 0xF0 / 255, blue: 0xE2 / 255)
    private static let inkWarm = Color(red: 0x2A / 255, green: 0x22 / 255, blue: 0x14 / 255)

    var body: some View {
        cardFace
            .frame(width: 260, height: 240)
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

            if isTopCard {
                topCardContent
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }

    @ViewBuilder
    private var topCardContent: some View {
        if isEmpty {
            Text("nothing here yet")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.mutedGray)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        } else if let noteBody {
            Text(noteBody)
                .font(AppFonts.noteBody)
                .foregroundStyle(Self.inkWarm)
                .lineSpacing(6)
                .lineLimit(6)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(28)
        }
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
            isSaved: false,
            placeTag: ""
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
            isSaved: false,
            placeTag: ""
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
            isSaved: false,
            placeTag: ""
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
            isSaved: false,
            placeTag: ""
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
