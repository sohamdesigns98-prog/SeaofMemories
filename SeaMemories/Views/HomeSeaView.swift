//
//  HomeSeaView.swift
//  SeaMemories
//
//  An infinite, pannable sea of bottles filtered by wander choice.
//  Handwritten title, wander subtitle, and bottles to drift through.
//

import SwiftUI

struct HomeSeaView: View {
    @Environment(AppState.self) private var appState
    @GestureState private var dragOffset: CGSize = .zero

    private let viewportPadding: CGFloat = 240

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AppColors.seaBlue
                    .ignoresSafeArea()

                if appState.hasFilteredSeaContent {
                    bottlesLayer(in: proxy.size)
                } else {
                    emptyFilterState
                }

                titleHeader
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(Rectangle())
            .gesture(panGesture)
        }
    }

    // MARK: - Title

    private var titleHeader: some View {
        VStack(spacing: 6) {
            Text("sea of bottle notes")
                .font(AppFonts.logo)
                .foregroundStyle(.white.opacity(0.92))
                .multilineTextAlignment(.center)

            Text(appState.wanderSeaSubtitle)
                .font(AppFonts.caption)
                .foregroundStyle(.white.opacity(0.55))
                .tracking(0.4)

            Spacer()
        }
        .padding(.top, 12)
        .allowsHitTesting(false)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Empty filter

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
            InkButton(title: "Wander again") {
                AppHaptics.light()
                withAnimation(AppMotion.standardSpring) {
                    appState.resetWanderChoice()
                }
            }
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
            memoryPool: memoryPool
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
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.selectBottleFromSea(bottle)
        }
    }
}

#Preview {
    let state = AppState()
    state.selectedWanderSelection = .feeling("calm")
    return HomeSeaView()
        .environment(state)
}
