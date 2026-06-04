//
//  WriteBottleView.swift
//  SeaMemories
//
//  Compose flow: write → choose feeling → choose place → seal → cast.
//  Supports leaving a note back on someone else's bottle.
//

import SwiftUI

private enum WriteStep {
    case compose
    case place
    case casting
    case success
}

struct WriteBottleView: View {
    @Environment(AppState.self) private var appState
    @FocusState private var isTextFieldFocused: Bool

    @State private var step: WriteStep = .compose
    @State private var text: String = ""
    @State private var selectedTag: String = "something small"
    @State private var selectedPlace: String = WanderOptions.writePlaces[0]

    @State private var castingBottle: Bottle?
    @State private var castOffset: CGFloat = 0
    @State private var castOpacity: Double = 1

    private let tags: [String] = [
        "a rainy day",
        "a goodbye",
        "something small",
        "I noticed this",
        "a first time",
        "I miss this"
    ]

    private let maxCharacters: Int = 280

    var body: some View {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()

            switch step {
            case .compose:
                composeScene
            case .place:
                placeScene
            case .casting:
                if let cast = castingBottle {
                    castingScene(for: cast)
                }
            case .success:
                successScene
            }
        }
        .animation(AppMotion.standardSpring, value: step)
    }

    // MARK: - Compose

    private var composeScene: some View {
        VStack(spacing: 14) {
            topBar(onBack: handleCancel)

            Text(appState.noteBackParentBottleID == nil ? "a small memory" : "leave a note back")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .padding(.top, 4)

            paperEditor
                .padding(.horizontal, AppLayout.screenHorizontalPadding)

            tagPicker

            Spacer(minLength: 0)

            InkButton(
                title: appState.noteBackParentBottleID == nil ? "Next" : "Seal bottle",
                isEnabled: hasMeaningfulText,
                action: {
                    if appState.noteBackParentBottleID != nil {
                        handleSeal()
                    } else {
                        step = .place
                    }
                }
            )
            .padding(.bottom, 32)
        }
        .transition(.opacity)
    }

    // MARK: - Place

    private var placeScene: some View {
        VStack(spacing: 14) {
            topBar(onBack: { step = .compose })

            Text("Choose a place for this bottle.")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 8)

            Text("Exact location is never shown.")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.whiteInk.opacity(0.55))
                .tracking(0.3)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 8) {
                    ForEach(WanderOptions.writePlaces, id: \.self) { place in
                        placeChip(for: place)
                    }
                }
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
                .padding(.top, 8)
            }

            Spacer(minLength: 0)

            InkButton(
                title: "Seal bottle",
                isEnabled: hasMeaningfulText,
                action: handleSeal
            )
            .padding(.bottom, 32)
        }
        .transition(.opacity)
    }

    private func placeChip(for place: String) -> some View {
        let isSelected = selectedPlace == place
        return Button {
            AppHaptics.soft()
            withAnimation(.easeOut(duration: 0.15)) {
                selectedPlace = place
            }
        } label: {
            HStack {
                Text(place)
                    .font(isSelected ? AppFonts.bodyEmphasis : AppFonts.body)
                    .foregroundStyle(isSelected ? AppColors.inkBlue : AppColors.whiteInk.opacity(0.85))
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? AppColors.whiteInk : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous)
                    .stroke(AppColors.whiteInk.opacity(isSelected ? 0 : 0.28), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Success

    private var successScene: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("Your bottle is drifting now.")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
            InkButton(title: "Back to sea") {
                AppHaptics.light()
                withAnimation(AppMotion.standardSpring) {
                    appState.goHome()
                }
            }
            Spacer()
        }
        .padding(.horizontal, 32)
        .transition(.opacity)
    }

    // MARK: - Shared chrome

    private func topBar(onBack: @escaping () -> Void) -> some View {
        HStack {
            InkIconButton(
                systemName: "chevron.left",
                label: "Back",
                tint: AppColors.whiteInk.opacity(0.75),
                action: onBack
            )
            Spacer()
            if step == .compose {
                Text("\(text.count)/\(maxCharacters)")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.whiteInk.opacity(0.55))
                    .monospacedDigit()
                    .padding(.trailing, 8)
            }
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
        .padding(.top, 8)
    }

    private var paperEditor: some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(AppColors.paper)

            TextEditor(text: $text)
                .focused($isTextFieldFocused)
                .scrollContentBackground(.hidden)
                .font(AppFonts.noteBody)
                .foregroundStyle(AppColors.inkDark)
                .padding(10)
                .onChange(of: text) { _, newValue in
                    if newValue.count > maxCharacters {
                        text = String(newValue.prefix(maxCharacters))
                    }
                }

            if text.isEmpty {
                Text("a moment, a feeling, something small you noticed…")
                    .font(AppFonts.noteBody)
                    .foregroundStyle(AppColors.mutedGray)
                    .padding(18)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: 160)
    }

    private var tagPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(tags, id: \.self) { tag in
                    tagChip(for: tag)
                }
            }
            .padding(.horizontal, AppLayout.screenHorizontalPadding)
        }
    }

    private func tagChip(for tag: String) -> some View {
        let isSelected = selectedTag == tag
        return Button {
            AppHaptics.soft()
            withAnimation(.easeOut(duration: 0.15)) {
                selectedTag = tag
            }
        } label: {
            Text(tag)
                .font(isSelected ? AppFonts.bodyEmphasis : AppFonts.body)
                .foregroundStyle(isSelected ? AppColors.inkBlue : AppColors.whiteInk.opacity(0.85))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? AppColors.whiteInk : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous)
                        .stroke(AppColors.whiteInk.opacity(isSelected ? 0 : 0.28), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Casting

    private func castingScene(for bottle: Bottle) -> some View {
        VStack {
            Spacer()
            BottleAssetView(assetName: bottle.assetName)
                .frame(width: 78, height: 165)
                .rotationEffect(.degrees(bottle.rotation))
                .offset(y: castOffset)
                .opacity(castOpacity)
            Spacer()
        }
        .transition(.opacity)
        .accessibilityHidden(true)
    }

    // MARK: - Derived

    private var hasMeaningfulText: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var derivedTitle: String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let firstChunk = trimmed.split(whereSeparator: { ".!?\n".contains($0) })
            .first
            .map(String.init) ?? trimmed
        let cleaned = firstChunk.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.count > 32 {
            return String(cleaned.prefix(32)).trimmingCharacters(in: .whitespaces) + "…"
        }
        return cleaned.isEmpty ? "untitled memory" : cleaned
    }

    // MARK: - Actions

    private func handleCancel() {
        AppHaptics.light()
        isTextFieldFocused = false
        withAnimation(AppMotion.standardSpring) {
            appState.goBack()
        }
    }

    private func handleSeal() {
        guard hasMeaningfulText else { return }
        isTextFieldFocused = false

        let bodyText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        if let parentID = appState.noteBackParentBottleID {
            appState.addNoteBack(body: bodyText, tag: selectedTag, parentBottleID: parentID)
            appState.noteBackParentBottleID = nil
            AppHaptics.success()
            withAnimation(AppMotion.standardSpring) {
                appState.goBack()
            }
            return
        }

        let bottle = appState.nextCastBottle(
            title: derivedTitle,
            body: bodyText,
            tag: selectedTag,
            placeTag: selectedPlace
        )

        castingBottle = bottle
        castOffset = 0
        castOpacity = 1
        step = .casting

        AppHaptics.success()
        withAnimation(.easeIn(duration: 1.0).delay(0.05)) {
            castOffset = -1200
            castOpacity = 0
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_100_000_000)
            appState.commitCastBottle(bottle)
            withAnimation(AppMotion.standardSpring) {
                step = .success
            }
        }
    }
}

#Preview {
    WriteBottleView()
        .environment(AppState())
}
