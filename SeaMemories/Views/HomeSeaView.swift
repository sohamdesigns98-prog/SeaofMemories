//
//  HomeSeaView.swift
//  SeaMemories
//
//  Infinite pannable sea of bottles filtered by the bottom wander toggles.
//

import SwiftUI

struct HomeSeaView: View {
    @Environment(AppState.self) private var appState
    @GestureState private var dragOffset: CGSize = .zero

    private let viewportPadding: CGFloat = 240
    private let toggleBarSpacing: CGFloat = 10

    var body: some View {
        GeometryReader { proxy in
            let safeBottom = proxy.safeAreaInsets.bottom
            let bottomInset = max(safeBottom, 8) + toggleBarSpacing
            let seaHeight = proxy.size.height
                - SeaWanderToggleBar.trackHeight
                - bottomInset
            let seaSize = CGSize(width: proxy.size.width, height: max(seaHeight, 0))

            VStack(spacing: toggleBarSpacing) {
                seaContent(in: seaSize)
                    .frame(width: seaSize.width, height: seaSize.height)
                    .contentShape(Rectangle())
                    .gesture(panGesture)

                SeaWanderToggleBar(
                    selection: appState.selectedWanderSelection,
                    onSelect: { toggle in
                        withAnimation(AppMotion.standardSpring) {
                            appState.switchWanderOnSea(toggle.selection)
                        }
                    }
                )
                .frame(maxWidth: .infinity)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .background(AppColors.seaBlue.ignoresSafeArea())
            .padding(.bottom, bottomInset - toggleBarSpacing)
        }
    }

    @ViewBuilder
    private func seaContent(in size: CGSize) -> some View {
        if appState.hasFilteredSeaContent {
            bottlesLayer(in: size)
                .id(appState.selectedWanderSelection)
        } else {
            emptyFilterState
        }
    }

    // MARK: - Empty filter

    private var emptyFilterState: some View {
        VStack(spacing: 14) {
            Spacer()
            Text("Nothing has surfaced here yet.")
                .font(AppFonts.bodyEmphasis)
                .foregroundStyle(.white.opacity(0.85))
            Text("Try another toggle below.")
                .font(AppFonts.caption)
                .foregroundStyle(.white.opacity(0.55))
                .tracking(0.3)
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    // MARK: - Bottles

    private func bottlesLayer(in size: CGSize) -> some View {
        let viewport = currentViewport(in: size)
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
        let allBottles = proceduralBottles + userBottles

        return ZStack {
            ForEach(allBottles, id: \.id) { bottle in
                FloatingBottleView(
                    bottle: bottle,
                    position: screenPosition(for: bottle, in: size),
                    phase: phase(for: bottle),
                    onTap: { handleTap(on: bottle) }
                )
            }
        }
    }

    // MARK: - Camera math

    private var totalOffset: CGSize {
        CGSize(
            width: appState.cameraOffset.width + dragOffset.width,
            height: appState.cameraOffset.height + dragOffset.height
        )
    }

    private func currentViewport(in size: CGSize) -> CGRect {
        let cameraWorldX = -totalOffset.width
        let cameraWorldY = -totalOffset.height
        return CGRect(
            x: cameraWorldX - size.width / 2 - viewportPadding,
            y: cameraWorldY - size.height / 2 - viewportPadding,
            width: size.width + viewportPadding * 2,
            height: size.height + viewportPadding * 2
        )
    }

    private func screenPosition(for bottle: Bottle, in size: CGSize) -> CGPoint {
        CGPoint(
            x: size.width / 2 + totalOffset.width + bottle.x,
            y: size.height / 2 + totalOffset.height + bottle.y
        )
    }

    private func phase(for bottle: Bottle) -> Double {
        Double(bottle.id.uuid.0) / 255.0
    }

    // MARK: - Gesture

    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 6)
            .updating($dragOffset) { value, state, _ in
                state = value.translation
            }
            .onEnded { value in
                appState.cameraOffset.width += value.translation.width
                appState.cameraOffset.height += value.translation.height
            }
    }

    // MARK: - Actions

    private func handleTap(on bottle: Bottle) {
        withAnimation(AppMotion.standardSpring) {
            appState.selectBottleFromSea(bottle)
        }
    }
}

#Preview {
    let state = AppState()
    state.selectedWanderSelection = .emotion
    return HomeSeaView()
        .environment(state)
}
