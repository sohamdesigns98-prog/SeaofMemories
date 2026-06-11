//
//  SeaCanvasView.swift
//  SeaMemories
//
//  Pannable infinite sea. Tap selects a bottle; long-press builds halo → focus → note.
//

import SwiftUI

struct SeaCanvasView: View {
    @Environment(AppState.self) private var appState
    @GestureState private var dragOffset: CGSize = .zero

    @State private var selectedBottleID: UUID?
    @State private var holdingBottleID: UUID?
    @State private var holdProgress: CGFloat = 0
    @State private var openedBottleID: UUID?

    private let viewportPadding: CGFloat = 240
    private let longPressOpenDuration: Double = 0.65
    private let selectionAutoResetDelay: Duration = .seconds(3)

    @State private var selectionResetTask: Task<Void, Never>?
    @State private var rippleEffects: [RippleEffect] = []
    @State private var openBottleTask: Task<Void, Never>?

    private let openRippleLeadDelay: Duration = .milliseconds(150)
    private let rippleRemovalDelay: Duration = .seconds(1)

    let seaSize: CGSize
    var onPanActivity: (() -> Void)? = nil
    var onPanEnded: (() -> Void)? = nil
    var onFocusPhaseChange: ((Bool) -> Void)? = nil

    private var isInFocusPhase: Bool {
        holdingBottleID != nil || openedBottleID != nil
    }

    var body: some View {
        ZStack {
            seaBackgroundTapLayer

            if appState.hasFilteredSeaContent {
                bottlesLayer
                    .id(appState.selectedWanderSelection)
            } else if openedBottleID == nil {
                emptyFilterState
            }

            ForEach(rippleEffects) { ripple in
                SpriteRippleView()
                    .position(ripple.position)
                    .allowsHitTesting(false)
            }

            if openedBottleID != nil {
                openedBottleOverlay
            }
        }
        .frame(width: seaSize.width, height: seaSize.height)
        .contentShape(Rectangle())
        .gesture(panGesture)
        .onChange(of: appState.currentScreen) { _, screen in
            switch screen {
            case .noteReading:
                clearSeaOverlayState()
            case .home:
                resetSeaSelectionState()
            default:
                break
            }
        }
        .onChange(of: appState.selectedWanderSelection) { _, _ in
            clearSeaOverlayState()
            selectedBottleID = nil
            if appState.currentScreen != .noteReading {
                appState.selectedBottle = nil
            }
        }
        .onChange(of: isInFocusPhase) { _, inFocus in
            onFocusPhaseChange?(inFocus)
        }
        .onChange(of: selectedBottleID) { _, newID in
            if newID != nil, holdingBottleID == nil, openedBottleID == nil {
                scheduleSelectionAutoReset()
            } else {
                cancelSelectionAutoReset()
            }
        }
        .onChange(of: holdingBottleID) { _, holding in
            if holding != nil {
                cancelSelectionAutoReset()
            } else if selectedBottleID != nil, openedBottleID == nil {
                scheduleSelectionAutoReset()
            }
        }
        .onChange(of: openedBottleID) { _, opened in
            if opened != nil {
                cancelSelectionAutoReset()
            }
        }
        .onDisappear {
            cancelSelectionAutoReset()
            openBottleTask?.cancel()
            openBottleTask = nil
        }
    }

    // MARK: - Background

    private var seaBackgroundTapLayer: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture {
                guard openedBottleID == nil, holdingBottleID == nil else { return }
                clearBottleSelection()
            }
    }

    private var emptyFilterState: some View {
        VStack(spacing: 14) {
            Spacer()
            Text("Nothing has surfaced here yet.")
                .font(AppFonts.bodyEmphasis)
                .foregroundStyle(.white.opacity(0.85))
            Text("Try another way to wander.")
                .font(AppFonts.caption)
                .foregroundStyle(.white.opacity(0.55))
                .tracking(0.3)
            InkButton(title: "Wander again", variant: .outline) {
                AppHaptics.light()
                withAnimation(AppMotion.standardSpring) {
                    appState.wanderAgain()
                }
            }
            .padding(.top, 4)
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    // MARK: - Bottles

    @ViewBuilder
    private var bottlesLayer: some View {
        let allBottles = visibleBottles()
        ZStack {
            ForEach(allBottles, id: \.id) { bottle in
                let isSelected = bottle.id == selectedBottleID
                let isHolding = bottle.id == holdingBottleID
                let isOpened = bottle.id == openedBottleID
                let hasSelection = selectedBottleID != nil
                let inFocus = openedBottleID != nil

                if !isOpened {
                    FloatingBottleView(
                        bottle: bottle,
                        position: screenPosition(for: bottle),
                        phase: phase(for: bottle),
                        isSelected: isSelected,
                        isHolding: isHolding,
                        holdGlowIntensity: holdGlowIntensity(for: bottle),
                        onSelect: { selectBottle(bottle) },
                        onHoldBegan: { beginHold(bottle) },
                        onHoldProgress: { progress in
                            updateHoldProgress(progress, for: bottle)
                        },
                        onHoldEnded: { endHold() },
                        onOpen: { scheduleOpenBottle(bottle) },
                        longPressDuration: longPressOpenDuration
                    )
                    .scaleEffect(scale(for: bottle, isSelected: isSelected, isHolding: isHolding))
                    .animation(AppMotion.standardSpring, value: isSelected)
                    .animation(AppMotion.standardSpring, value: isHolding)
                    .animation(.easeOut(duration: 0.2), value: holdProgress)
                    .opacity(opacity(for: bottle, hasSelection: hasSelection, inFocus: inFocus))
                    .animation(AppMotion.quickEase, value: selectedBottleID)
                    .animation(AppMotion.quickEase, value: openedBottleID)
                    .zIndex(isHolding || isSelected ? 2 : 1)
                }
            }
        }
    }

    private func holdGlowIntensity(for bottle: Bottle) -> CGFloat {
        guard bottle.id == holdingBottleID, openedBottleID == nil else { return 0 }
        return 0.18 + holdProgress * 0.92
    }

    private func scale(for bottle: Bottle, isSelected: Bool, isHolding: Bool) -> CGFloat {
        if bottle.id == holdingBottleID {
            return FloatingBottleMetrics.selectedScale
                + holdProgress * (FloatingBottleMetrics.focusGrowScale - FloatingBottleMetrics.selectedScale)
        }
        if isSelected {
            return FloatingBottleMetrics.selectedScale
        }
        return 1
    }

    private func opacity(for bottle: Bottle, hasSelection: Bool, inFocus: Bool) -> CGFloat {
        if inFocus { return 0 }
        if let holdingID = holdingBottleID, bottle.id != holdingID {
            return max(0.12, 0.45 - holdProgress * 0.33)
        }
        if hasSelection, bottle.id != selectedBottleID {
            return 0.45
        }
        return 1
    }

    @ViewBuilder
    private var openedBottleOverlay: some View {
        BottleFocusView(
            presentation: .seaRitual,
            onDismiss: dismissOpenedBottle
        )
        .transition(.opacity)
    }

    // MARK: - Bottle lookup

    private func visibleBottles() -> [Bottle] {
        let viewport = currentViewport()
        let memoryPool = appState.filteredMemories

        let userOccupiedChunks: Set<ChunkID> = Set(appState.writtenBottles.map {
            SeaWorld.chunkContaining(CGPoint(x: $0.x, y: $0.y))
        })

        let proceduralBottles = SeaWorld.bottles(
            in: viewport,
            excluding: userOccupiedChunks,
            memoryPool: memoryPool,
            wanderSelection: appState.selectedWanderSelection
        )
        let userBottles = appState.writtenBottles.filter { bottle in
            viewport.contains(CGPoint(x: bottle.x, y: bottle.y))
        }
        return proceduralBottles + userBottles
    }

    private func bottle(withID id: UUID) -> Bottle? {
        visibleBottles().first { $0.id == id }
    }

    // MARK: - Camera math

    private var totalOffset: CGSize {
        CGSize(
            width: appState.cameraOffset.width + dragOffset.width,
            height: appState.cameraOffset.height + dragOffset.height
        )
    }

    private func currentViewport() -> CGRect {
        let cameraWorldX = -totalOffset.width
        let cameraWorldY = -totalOffset.height
        return CGRect(
            x: cameraWorldX - seaSize.width / 2 - viewportPadding,
            y: cameraWorldY - seaSize.height / 2 - viewportPadding,
            width: seaSize.width + viewportPadding * 2,
            height: seaSize.height + viewportPadding * 2
        )
    }

    private func screenPosition(for bottle: Bottle) -> CGPoint {
        CGPoint(
            x: seaSize.width / 2 + totalOffset.width + bottle.x,
            y: seaSize.height / 2 + totalOffset.height + bottle.y
        )
    }

    /// Ripple anchors at the bottom of the bottle silhouette.
    private func ripplePosition(for bottle: Bottle) -> CGPoint {
        let center = screenPosition(for: bottle)
        let selectionScale = bottleVisualScale(for: bottle)
        let frameHeight = FloatingBottleMetrics.baseHeight * bottle.scale * selectionScale
        return CGPoint(x: center.x, y: center.y + frameHeight / 2)
    }

    private func bottleVisualScale(for bottle: Bottle) -> CGFloat {
        if bottle.id == holdingBottleID {
            return FloatingBottleMetrics.selectedScale
                + holdProgress * (FloatingBottleMetrics.focusGrowScale - FloatingBottleMetrics.selectedScale)
        }
        if bottle.id == selectedBottleID {
            return FloatingBottleMetrics.selectedScale
        }
        return 1
    }

    private func phase(for bottle: Bottle) -> Double {
        Double(bottle.id.uuid.0) / 255.0
    }

    // MARK: - Gesture

    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { _ in
                guard openedBottleID == nil, holdingBottleID == nil else { return }
                clearBottleSelection()
                onPanActivity?()
            }
            .updating($dragOffset) { value, state, _ in
                guard openedBottleID == nil, holdingBottleID == nil else { return }
                state = value.translation
            }
            .onEnded { value in
                guard openedBottleID == nil, holdingBottleID == nil else { return }
                appState.cameraOffset.width += value.translation.width
                appState.cameraOffset.height += value.translation.height
                onPanEnded?()
            }
    }

    // MARK: - Actions

    private func selectBottle(_ bottle: Bottle) {
        guard selectedBottleID != bottle.id else { return }
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            selectedBottleID = bottle.id
        }
        addRipple(at: ripplePosition(for: bottle))
    }

    private func addRipple(at position: CGPoint) {
        let effect = RippleEffect(position: position)
        rippleEffects.append(effect)
        Task { @MainActor in
            try? await Task.sleep(for: rippleRemovalDelay)
            rippleEffects.removeAll { $0.id == effect.id }
        }
    }

    private func scheduleOpenBottle(_ bottle: Bottle) {
        openBottleTask?.cancel()
        addRipple(at: ripplePosition(for: bottle))
        openBottleTask = Task { @MainActor in
            try? await Task.sleep(for: openRippleLeadDelay)
            guard !Task.isCancelled else { return }
            openBottle(bottle)
            openBottleTask = nil
        }
    }

    private func beginHold(_ bottle: Bottle) {
        withAnimation(.easeOut(duration: 0.15)) {
            holdingBottleID = bottle.id
            selectedBottleID = bottle.id
            holdProgress = 0
        }
    }

    private func updateHoldProgress(_ progress: CGFloat, for bottle: Bottle) {
        guard holdingBottleID == bottle.id else { return }
        holdProgress = progress
    }

    private func endHold() {
        withAnimation(AppMotion.standardSpring) {
            holdingBottleID = nil
            holdProgress = 0
        }
    }

    private func openBottle(_ bottle: Bottle) {
        AppHaptics.medium()
        withAnimation(AppMotion.standardSpring) {
            holdingBottleID = nil
            holdProgress = 1
            selectedBottleID = bottle.id
            openedBottleID = bottle.id
            appState.prepareSeaBottleSession(bottle)
        }
    }

    private func dismissOpenedBottle() {
        withAnimation(AppMotion.standardSpring) {
            clearSeaOverlayState()
            clearBottleSelection()
            appState.selectedBottle = nil
        }
    }

    private func scheduleSelectionAutoReset() {
        cancelSelectionAutoReset()
        selectionResetTask = Task { @MainActor in
            try? await Task.sleep(for: selectionAutoResetDelay)
            guard !Task.isCancelled else { return }
            clearBottleSelectionIfIdle()
        }
    }

    private func cancelSelectionAutoReset() {
        selectionResetTask?.cancel()
        selectionResetTask = nil
    }

    private func clearBottleSelectionIfIdle() {
        guard openedBottleID == nil, holdingBottleID == nil else { return }
        clearBottleSelection()
    }

    private func clearBottleSelection() {
        cancelSelectionAutoReset()
        guard selectedBottleID != nil else { return }
        withAnimation(AppMotion.standardSpring) {
            selectedBottleID = nil
        }
    }

    /// Clears sea canvas overlay state only — keeps `selectedBottle` for note reading.
    private func clearSeaOverlayState() {
        openedBottleID = nil
        holdingBottleID = nil
        holdProgress = 0
        appState.isOpeningNote = false
    }

    private func resetSeaSelectionState() {
        withAnimation(AppMotion.standardSpring) {
            clearBottleSelection()
            clearSeaOverlayState()
        }
    }
}

#Preview {
    let state = AppState()
    state.completeWanderChoice(mode: .emotion, selection: .emotion("nostalgia"))
    return SeaCanvasView(seaSize: CGSize(width: 390, height: 700))
        .background(AppColors.seaBlue)
        .environment(state)
}
