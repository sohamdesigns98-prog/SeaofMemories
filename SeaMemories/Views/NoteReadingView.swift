//
//  NoteReadingView.swift
//  SeaMemories
//
//  The reading moment: warm paper, bottle, Publico title, and note actions.
//

import SwiftUI
import SwiftData


struct NoteReadingView: View {
    @Environment(AppState.self) private var appState
    @State private var savedFlash: Bool = false
    @Environment(\.modelContext) private var modelContext
    @State private var showRemoveConfirmation: Bool = false

    private let bottleHeight: CGFloat = 58

    var body: some View {
        ZStack {
            AppColors.paper.ignoresSafeArea()

            if let bottle = appState.selectedBottle {
                content(for: bottle)
            } else {
                missingBottleFallback
            }

            if showRemoveConfirmation {
                removeConfirmationOverlay
            }
        }
        .animation(AppMotion.standardSpring, value: showRemoveConfirmation)
    }

    private var removeConfirmationOverlay: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(AppMotion.standardSpring) {
                        showRemoveConfirmation = false
                    }
                }

            VStack(spacing: 16) {
                Text(removeConfirmationTitle)
                    .font(AppFonts.noteTitle)
                    .foregroundStyle(AppColors.inkBlue)
                    .multilineTextAlignment(.center)

                Text(removeConfirmationMessage)
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.mutedGray)
                    .multilineTextAlignment(.center)

                if appState.noteReadingCollectionID != nil {
                    VStack(spacing: 12) {
                        InkButton(
                            title: "Delete from tidepool",
                            variant: .outline,
                            isFullWidth: true
                        ) {
                            withAnimation(AppMotion.standardSpring) {
                                showRemoveConfirmation = false
                            }
                            handleRemoveFromTidepool()
                        }
                        InkButton(
                            title: "Remove from collection",
                            variant: .outline,
                            isFullWidth: true
                        ) {
                            withAnimation(AppMotion.standardSpring) {
                                showRemoveConfirmation = false
                            }
                            handleRemoveFromCollection()
                        }
                        InkButton(
                            title: "Cancel",
                            variant: .quiet,
                            isFullWidth: true
                        ) {
                            withAnimation(AppMotion.standardSpring) {
                                showRemoveConfirmation = false
                            }
                        }
                    }
                } else {
                    HStack(spacing: 12) {
                        InkButton(
                            title: "Cancel",
                            variant: .outline,
                            isFullWidth: true
                        ) {
                            withAnimation(AppMotion.standardSpring) {
                                showRemoveConfirmation = false
                            }
                        }
                        InkButton(
                            title: "Remove",
                            variant: .outline,
                            isFullWidth: true
                        ) {
                            withAnimation(AppMotion.standardSpring) {
                                showRemoveConfirmation = false
                            }
                            handleRemoveFromTidepool()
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

    private var removeConfirmationTitle: String {
        if appState.noteReadingCollectionID != nil {
            return "Remove this note?"
        }
        return "Remove from tidepool?"
    }

    private var removeConfirmationMessage: String {
        if appState.noteReadingCollectionID != nil {
            return "Delete it from your tidepool entirely, or just remove it from this collection."
        }
        return "Are you sure? This note will leave your tidepool."
    }

    // MARK: - Content

    private func content(for bottle: Bottle) -> some View {
        VStack(spacing: 0) {
            topBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    BottleAssetView(assetName: bottle.assetName, tint: AppColors.inkDark)
                        .frame(height: bottleHeight)
                        .padding(.top, 4)
                        .accessibilityHidden(true)

                    Text(bottle.title)
                        .font(AppFonts.logo)
                        .foregroundStyle(AppColors.inkBlue)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Text(displayEmotion(bottle.tag))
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
                        skipAnimation: appState.isNoteFromTidepool
                    )
                    .frame(maxWidth: AppLayout.noteBodyMaxWidth)
                    .padding(.bottom, 8)

                    if !appState.notesBack(for: bottle).isEmpty {
                        notesBackSection(for: bottle)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            actionRow
                .padding(.top, 12)
                .background(AppColors.paper)
                .zIndex(1)
        }
        .onChange(of: bottle.id) { _, _ in
            savedFlash = false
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
        AppTopBar {
            InkIconButton(
                systemName: "chevron.left",
                label: "Back",
                tint: AppColors.mutedGray,
                action: handleBack
            )
        } trailing: {
            HStack(spacing: 8) {
                if savedFlash {
                    Text("Added to tidepool.")
                        .font(AppFonts.caption)
                        .tracking(0.4)
                        .foregroundStyle(AppColors.inkBlue.opacity(0.65))
                        .transition(.opacity)
                }
                if !appState.isNoteFromTidepool {
                    InkTextNavLink(title: "Tidepool", action: handleOpenTidepool)
                        .accessibilityLabel("Open tidepool")
                }
            }
        }
    }

    @ViewBuilder
    private var actionRow: some View {
        VStack(spacing: 12) {
            if appState.isNoteFromTidepool {
                InkButton(
                    title: appState.noteReadingCollectionID != nil ? "Remove note" : "Remove from tidepool",
                    variant: .outline,
                    isFullWidth: true,
                    action: { showRemoveConfirmation = true }
                )
            } else {
                InkButton(
                    title: showsSavedLabel ? "Added to tidepool" : "Add to tidepool",
                    variant: .outline,
                    isEnabled: !appState.isSelectedBottleSaved,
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
        }
        .frame(width: appState.isNoteFromTidepool ? Metrics.shoreActionWidth : Metrics.actionButtonWidth)
        .padding(.bottom, 24)
    }

    private enum Metrics {
        static let actionButtonWidth: CGFloat = 165
        static let shoreActionWidth: CGFloat = 220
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

    private var showsSavedLabel: Bool {
        appState.isSelectedBottleSaved || savedFlash
    }

    private func displayEmotion(_ tag: String) -> String {
        tag.prefix(1).uppercased() + tag.dropFirst()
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
        guard let bottle = appState.selectedBottle else { return }
        guard !appState.isSelectedBottleSaved else { return }

        let didSave = appState.saveSelectedToShore(modelContext: modelContext)
        guard didSave else { return }

        modelContext.insert(bottle)
        try? modelContext.save()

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

    private func handleRemoveFromTidepool() {
        guard let bottle = appState.selectedBottle else { return }
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.removeFromTidepool(bottle, modelContext: modelContext)
        }
    }

    private func handleRemoveFromCollection() {
        guard let bottle = appState.selectedBottle,
              let collectionID = appState.noteReadingCollectionID
        else { return }
        AppHaptics.light()
        withAnimation(AppMotion.standardSpring) {
            appState.removeBottleFromCollection(
                bottle,
                collectionID: collectionID,
                modelContext: modelContext
            )
        }
    }
}

#Preview {
    NoteReadingView()
        .environment(NoteReadingView.previewState())
}

#Preview("From shore") {
    NoteReadingView()
        .environment(NoteReadingView.previewStateFromShore())
}

private extension NoteReadingView {
    static func previewState() -> AppState {
        let state = AppState()
        state.selectedBottle = Bottle.previewSamples.first
        state.setScreenStackForTesting([.home, .bottleFocus, .noteReading])
        return state
    }

    static func previewStateFromShore() -> AppState {
        let state = AppState()
        guard var bottle = Bottle.previewSamples.first else { return state }
        bottle.isSaved = true
        bottle.savedAt = Date()
        bottle.placeTag = "Kirribilli"
        state.savedBottles = [bottle]
        state.setScreenStackForTesting([.home, .bottleFocus, .shore])
        state.openNoteFromShore(bottle)
        return state
    }
}
