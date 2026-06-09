//
//  NoteReadingView.swift
//  SeaMemories
//
//  The reading moment: warm paper, rolled note, typewriter body, and
//  bottle-note actions — add to tidepool or let it drift.
//

import SwiftUI
import SwiftData


struct NoteReadingView: View {
    @Environment(AppState.self) private var appState
    @State private var savedFlash: Bool = false
    @Environment(\.modelContext) private var modelContext


    private let rolledNoteHeight: CGFloat = 58

    var body: some View {
        ZStack {
            AppColors.paper.ignoresSafeArea()

            if let bottle = appState.selectedBottle {
                content(for: bottle)
            } else {
                missingBottleFallback
            }
        }
    }

    // MARK: - Content

    private func content(for bottle: Bottle) -> some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    Image("rolled_note")
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(height: rolledNoteHeight)
                        .padding(.top, 4)
                        .accessibilityHidden(true)

                    Text(bottle.title)
                        .font(AppFonts.noteTitle)
                        .foregroundStyle(AppColors.inkBlue)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Text(bottle.tag)
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.mutedGray)
                        .tracking(0.4)

                    if !bottle.placeTag.isEmpty {
                        Text(bottle.placeTag)
                            .font(AppFonts.caption)
                            .foregroundStyle(AppColors.mutedGray.opacity(0.8))
                            .tracking(0.3)
                    }

                    Rectangle()
                        .fill(AppColors.inkBlue.opacity(0.18))
                        .frame(width: 28, height: 1)
                        .padding(.vertical, 6)

                    TypewriterText(
                        text: bottle.body,
                        font: AppFonts.noteBody,
                        color: AppColors.inkDark,
                        skipAnimation: appState.noteOrigin == .shore
                    )
                    .frame(maxWidth: AppLayout.noteBodyMaxWidth)
                    .padding(.bottom, 8)

                    if !appState.notesBack(for: bottle).isEmpty {
                        notesBackSection(for: bottle)
                    }
                }
                .padding(.top, 8)
                .frame(maxWidth: .infinity)
            }

            actionRow
        }
    }

    private func notesBackSection(for bottle: Bottle) -> some View {
        VStack(spacing: 6) {
            Text("notes left back")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.mutedGray)
                .tracking(0.4)
                .padding(.top, 8)

            ForEach(appState.notesBack(for: bottle)) { noteBack in
                Text(noteBack.body)
                    .font(AppFonts.noteBody)
                    .foregroundStyle(AppColors.inkDark.opacity(0.85))
                    .frame(maxWidth: AppLayout.noteBodyMaxWidth)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var topBar: some View {
        HStack {
            InkIconButton(
                systemName: "chevron.left",
                label: "Back",
                tint: AppColors.mutedGray,
                action: handleBack
            )
            Spacer()
            if savedFlash {
                Text("Added to tidepool.")
                    .font(AppFonts.caption)
                    .tracking(0.4)
                    .foregroundStyle(AppColors.inkBlue.opacity(0.65))
                    .transition(.opacity)
            }
            if appState.noteOrigin != .shore {
                Button(action: handleOpenTidepool) {
                    HStack(spacing: 4) {
                        Text("Tidepool")
                        Text("→")
                    }
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.inkBlue.opacity(0.85))
                    .padding(.vertical, 8)
                    .padding(.horizontal, 4)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open tidepool")
            }
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
        .padding(.top, 4)
    }

    private var actionRow: some View {
        VStack(spacing: 12) {
            InkButton(
                title: isSaved ? "Added to tidepool" : "Add to tidepool",
                variant: .outline,
                isEnabled: !isSaved,
                isFullWidth: true,
                action: handleSave
            )
            InkButton(
                title: "Let it drift",
                variant: .outline,
                isFullWidth: true,
                action: handleRelease
            )
        }
        .frame(width: Metrics.actionButtonWidth)
        .padding(.bottom, 24)
    }

    private enum Metrics {
        static let actionButtonWidth: CGFloat = 165
    }

    private var missingBottleFallback: some View {
        VStack(spacing: 12) {
            Text("no note here")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.inkBlue)
            InkButton(title: "Back to sea", variant: .outline) {
                appState.goHome()
            }
            .task
            {
                appState.goHome()
            }
        }
    }

    // MARK: - Derived

    private var isSaved: Bool {
        appState.isSelectedBottleSaved || savedFlash
    }

    // MARK: - Actions

    private func handleBack() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.goBack()
        }
    }

    private func handleOpenTidepool() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.openShore()
        }
    }

    private func handleSave() {
        var bottle: Bottle = appState.getCurrentBottle()
        //save bottle into memory
        modelContext.insert(bottle)
        try? modelContext.save()
        
        let didSave = appState.saveSelectedToShore(modelContext: modelContext)
        guard didSave else { return }
        AppHaptics.success()
        withAnimation(AppMotion.standardSpring) {
            savedFlash = true
        }
    }

    private func handleRelease() {
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.releaseNote()
        }
    }
}

#Preview {
    let state = AppState()
    state.selectedBottle = Bottle.previewSamples.first
    state.setScreenStackForTesting([.home, .bottleFocus, .noteReading])
    return NoteReadingView()
        .environment(state)
}
