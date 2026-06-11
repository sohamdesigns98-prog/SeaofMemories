//
//  WriteBottleView.swift
//  SeaMemories
//
//  Compose flow: compose → place → bottle → preview → cast.
//  Supports leaving a note back on someone else's bottle.
//

import MapKit
import SwiftUI

private enum WriteStep {
    case compose
    case place
    case bottle
    case preview
    case casting
    case success
}

struct WriteBottleView: View {
    @Environment(AppState.self) private var appState
    @FocusState private var isTextFieldFocused: Bool
    @FocusState private var isTitleFocused: Bool
    @FocusState private var isPlaceFocused: Bool

    @State private var step: WriteStep = .compose
    @State private var text: String = ""
    @State private var titleText: String = ""
    @State private var selectedEmotion: WriteEmotion?
    @State private var selectedPlace: String = ""
    @State private var selectedBottleAsset: String = BottleCatalog.defaultAssetName
    @State private var scrollBottleId: String? = BottleCatalog.defaultAssetName
    @State private var placeQuery: String = ""
    @State private var placeResults: [(name: String, subtitle: String)] = []
    @State private var placeSearchTask: Task<Void, Never>?

    @State private var castingBottle: Bottle?
    @State private var showCastNote: Bool = true
    @State private var noteCardOpacity: Double = 1
    @State private var bottleY: CGFloat = 0
    @State private var bottleOpacity: Double = 0
    @State private var bottleRotation: Double = 0

    private let maxCharacters: Int = 280
    private let fieldCornerRadius: CGFloat = 12

    private var isNoteBack: Bool {
        appState.noteBackParentBottleID != nil
    }

    private enum WriteEmotion: String, CaseIterable {
        case fear, nostalgia, joy, sadness, love

        var tag: String {
            switch self {
            case .fear:      return "a rainy day"
            case .nostalgia: return "I miss this"
            case .joy:       return "a first time"
            case .sadness:   return "a goodbye"
            case .love:      return "something small"
            }
        }
    }

    var body: some View {
        ZStack {
            AppColors.seaBlue.ignoresSafeArea()

            switch step {
            case .compose:
                composeScene
            case .place:
                placeScene
            case .bottle:
                bottleScene
            case .preview:
                previewScene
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

    // MARK: - Page 1: Compose

    private var composeScene: some View {
        GeometryReader { geo in
            let reservedChrome: CGFloat = 300
            let bodyHeight = max(
                120,
                min(geo.size.height * 0.5, geo.size.height - reservedChrome)
            )

            VStack(spacing: 0) {
                topBar(
                    onBack: handleCancel,
                    dotIndex: 0,
                    showCharCount: true
                )
                .padding(.bottom, 8)

                Text("What's your story?")
                    .font(AppFonts.logo)
                    .foregroundStyle(AppColors.whiteInk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppLayout.screenHorizontalPadding)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                titleInput
                    .padding(.bottom, 12)

                bodyInput(height: bodyHeight)
                    .padding(.bottom, 12)

                emotionPills
                    .padding(.bottom, 32)

                Spacer(minLength: 0)

                composeBottomButtons
            }
        }
        .transition(.opacity)
    }

    // MARK: - Page 2: Place

    private var placeScene: some View {
        VStack(spacing: 0) {
            topBar(
                onBack: {
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        step = .compose
                    }
                },
                dotIndex: 1
            )

            Text("where does it live")
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.whiteInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 4)

            Text("exact location is never stored")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.whiteInk.opacity(0.4))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
                .padding(.bottom, 20)

            placeSearchField

            if !placeResults.isEmpty {
                placeResultsList
            }

            Spacer(minLength: 0)

            primaryBottomButton(title: "Next", isEnabled: true) {
                isPlaceFocused = false
                withAnimation(AppMotion.standardSpring) {
                    step = .bottle
                }
            }
        }
        .transition(.opacity)
    }

    // MARK: - Page 3: Bottle

    private var bottleScene: some View {
        VStack(spacing: 0) {
            topBar(
                onBack: {
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        step = .place
                    }
                },
                dotIndex: 2
            )

            Text("your bottle")
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.whiteInk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 20)

            bottleCarousel

            Spacer(minLength: 0)

            primaryBottomButton(title: "Next", isEnabled: true) {
                withAnimation(AppMotion.standardSpring) {
                    step = .preview
                }
            }
        }
        .onAppear {
            scrollBottleId = selectedBottleAsset
        }
        .transition(.opacity)
    }

    // MARK: - Page 4: Preview

    private var previewScene: some View {
        VStack(spacing: 0) {
            HStack {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.whiteInk.opacity(0.75),
                    action: {
                        AppHaptics.light()
                        withAnimation(AppMotion.standardSpring) {
                            step = .bottle
                        }
                    }
                )
                Spacer()
            }
            .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
            .padding(.top, 8)

            Spacer(minLength: 0)

            previewNoteCard(maxHeight: 440)
                .padding(.horizontal, 28)

            Spacer(minLength: 0)

            InkButton(title: "Send into the sea", action: handleSeal)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
                .padding(.bottom, 75)
        }
        .transition(.opacity)
    }

    // MARK: - Success

    private var successScene: some View {
        VStack(spacing: 16) {
            Spacer()
            Text("Your bottle is drifting now amongst \(MemoryStore.getCount()) other bottles.")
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

    private func topBar(
        onBack: @escaping () -> Void,
        dotIndex: Int?,
        showCharCount: Bool = false
    ) -> some View {
        ZStack {
            HStack {
                InkIconButton(
                    systemName: "chevron.left",
                    label: "Back",
                    tint: AppColors.whiteInk.opacity(0.75),
                    action: onBack
                )
                Spacer()
                if showCharCount {
                    Text("\(text.count)/\(maxCharacters)")
                        .font(AppFonts.caption)
                        .foregroundStyle(AppColors.whiteInk.opacity(0.45))
                        .monospacedDigit()
                        .padding(.trailing, 8)
                }
            }
            if let dotIndex {
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(
                                i == dotIndex
                                    ? AppColors.whiteInk
                                    : AppColors.whiteInk.opacity(0.25)
                            )
                            .frame(width: 5, height: 5)
                    }
                }
            }
        }
    }

    private var titleInput: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous)
                .fill(AppColors.paper)
                .frame(height: 48)

            if titleText.isEmpty {
                Text(derivedTitle)
                    .font(AppFonts.noteBody)
                    .foregroundStyle(AppColors.mutedGray)
                    .padding(.horizontal, 16)
                    .allowsHitTesting(false)
            }

            TextField("", text: $titleText)
                .focused($isTitleFocused)
                .font(AppFonts.noteBody)
                .foregroundStyle(AppColors.inkDark)
                .padding(.horizontal, 16)
                .onChange(of: titleText) { _, v in
                    if v.count > 32 {
                        titleText = String(v.prefix(32))
                    }
                }
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
    }

    private func bodyInput(height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous)
                .fill(AppColors.paper)

            TextEditor(text: $text)
                .focused($isTextFieldFocused)
                .scrollContentBackground(.hidden)
                .font(AppFonts.noteBody)
                .foregroundStyle(AppColors.inkDark)
                .padding(12)
                .onChange(of: text) { _, v in
                    if v.count > maxCharacters {
                        text = String(v.prefix(maxCharacters))
                    }
                }

            if text.isEmpty {
                Text("a moment, a feeling, something small you noticed…")
                    .font(AppFonts.noteBody)
                    .foregroundStyle(AppColors.mutedGray)
                    .padding(20)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: height)
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
    }

    private var emotionPills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(WriteEmotion.allCases, id: \.self) { emotion in
                    let isSelected = selectedEmotion == emotion
                    Button {
                        AppHaptics.soft()
                        withAnimation(.easeOut(duration: 0.15)) {
                            selectedEmotion = emotion
                        }
                    } label: {
                        Text(emotion.rawValue)
                            .font(isSelected ? AppFonts.bodyEmphasis : AppFonts.body)
                            .foregroundStyle(
                                isSelected
                                    ? AppColors.inkBlue
                                    : AppColors.whiteInk.opacity(0.85)
                            )
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(isSelected ? AppColors.whiteInk : Color.clear)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(
                                        isSelected
                                            ? AppColors.inkBlue
                                            : AppColors.whiteInk.opacity(0.55),
                                        lineWidth: isSelected ? 1.5 : 1.25
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppLayout.screenHorizontalPadding)
        }
    }

    private var placeSearchField: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous)
                .fill(AppColors.paper)
                .frame(height: 48)

            HStack {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13))
                    .foregroundStyle(AppColors.mutedGray)
                    .padding(.leading, 14)

                if placeQuery.isEmpty {
                    Text("suburb, street, or landmark")
                        .font(AppFonts.noteBody)
                        .foregroundStyle(AppColors.mutedGray)
                        .allowsHitTesting(false)
                }

                Spacer()
            }

            TextField("", text: $placeQuery)
                .focused($isPlaceFocused)
                .font(AppFonts.noteBody)
                .foregroundStyle(AppColors.inkDark)
                .padding(.leading, 36)
                .padding(.trailing, 14)
                .onChange(of: placeQuery) { _, query in
                    placeSearchTask?.cancel()
                    guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
                        placeResults = []
                        return
                    }
                    placeSearchTask = Task {
                        try? await Task.sleep(nanoseconds: 400_000_000)
                        guard !Task.isCancelled else { return }
                        let request = MKLocalSearch.Request()
                        request.naturalLanguageQuery = query
                        request.region = MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: -33.87, longitude: 151.21),
                            span: MKCoordinateSpan(latitudeDelta: 0.8, longitudeDelta: 0.8)
                        )
                        let search = MKLocalSearch(request: request)
                        let response = try? await search.start()
                        await MainActor.run {
                            placeResults = (response?.mapItems ?? [])
                                .prefix(5)
                                .compactMap { item -> (name: String, subtitle: String)? in
                                    guard let name = item.name, !name.isEmpty else { return nil }
                                    let suburb = item.placemark.locality ?? ""
                                    let area = item.placemark.administrativeArea ?? ""
                                    let subtitle = [suburb, area]
                                        .filter { !$0.isEmpty }
                                        .joined(separator: ", ")
                                    return (name: name, subtitle: subtitle)
                                }
                        }
                    }
                }
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
    }

    private var placeResultsList: some View {
        VStack(spacing: 0) {
            ForEach(Array(placeResults.enumerated()), id: \.offset) { index, result in
                let isSelected = selectedPlace == result.name
                Button {
                    AppHaptics.soft()
                    isPlaceFocused = false
                    withAnimation(.easeOut(duration: 0.15)) {
                        selectedPlace = result.name
                        placeQuery = result.name
                        placeResults = []
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "mappin")
                            .font(.system(size: 12))
                            .foregroundStyle(
                                isSelected ? AppColors.inkBlue : AppColors.mutedGray
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(result.name)
                                .font(isSelected ? AppFonts.bodyEmphasis : AppFonts.body)
                                .foregroundStyle(
                                    isSelected ? AppColors.inkBlue : AppColors.inkDark
                                )
                            if !result.subtitle.isEmpty {
                                Text(result.subtitle)
                                    .font(AppFonts.caption)
                                    .foregroundStyle(AppColors.mutedGray)
                            }
                        }

                        Spacer()

                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(AppColors.inkBlue)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(isSelected ? AppColors.inkBlue.opacity(0.07) : Color.clear)
                }
                .buttonStyle(.plain)

                if index < placeResults.count - 1 {
                    Rectangle()
                        .fill(AppColors.inkDark.opacity(0.08))
                        .frame(height: 0.5)
                        .padding(.leading, 44)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous)
                .fill(AppColors.paper)
        )
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
        .padding(.top, 6)
    }

    private var bottleCarousel: some View {
        let assets = BottleCatalog.assetNames

        return ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 32) {
                ForEach(assets, id: \.self) { asset in
                    bottleRow(for: asset)
                        .id(asset)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $scrollBottleId, anchor: .center)
        .onChange(of: scrollBottleId) { _, newId in
            guard let newId, newId != selectedBottleAsset else { return }
            withAnimation(AppMotion.standardSpring) {
                selectedBottleAsset = newId
            }
            AppHaptics.soft()
        }
        .frame(maxHeight: .infinity)
    }

    private func bottleRow(for asset: String) -> some View {
        let isSelected = selectedBottleAsset == asset

        return BottleAssetView(assetName: asset)
            .frame(width: 66, height: 140)
            .scaleEffect(isSelected ? 1.15 : 0.78)
            .opacity(isSelected ? 1.0 : 0.35)
            .shadow(
                color: isSelected ? AppColors.whiteInk.opacity(0.65) : .clear,
                radius: isSelected ? 24 : 0
            )
            .shadow(
                color: isSelected ? AppColors.whiteInk.opacity(0.3) : .clear,
                radius: isSelected ? 48 : 0
            )
            .animation(AppMotion.standardSpring, value: selectedBottleAsset)
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .scrollTransition { content, phase in
                content
                    .scaleEffect(phase.isIdentity ? 1.15 : 0.72)
                    .opacity(phase.isIdentity ? 1.0 : 0.2)
            }
    }

    // MARK: - Bottom buttons

    private var composeBottomButtons: some View {
        InkButton(
            title: isNoteBack ? "Seal bottle" : "Next",
            isEnabled: isNoteBack
                ? hasMeaningfulText
                : hasMeaningfulText && selectedEmotion != nil,
            action: composePrimaryAction
        )
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppLayout.screenHorizontalPadding)
        .padding(.bottom, 75)
    }

    private func composePrimaryAction() {
        if isNoteBack {
            handleSeal()
        } else {
            handleComposeNext()
        }
    }

    private func primaryBottomButton(
        title: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 10) {
            InkButton(title: title, isEnabled: isEnabled, action: action)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
        }
        .padding(.bottom, 75)
    }

    // MARK: - Preview note card

    private var previewMetaRow: some View {
        HStack(spacing: 6) {
            if let emotion = selectedEmotion {
                Text(emotion.rawValue)
                    .tracking(0.4)
            }
            if !selectedPlace.isEmpty {
                Text("·")
                    .foregroundStyle(AppColors.inkBlue.opacity(0.35))
                Text(selectedPlace)
                    .tracking(0.3)
            }
        }
        .font(AppFonts.caption)
        .foregroundStyle(AppColors.inkBlue.opacity(0.65))
        .frame(maxWidth: .infinity)
    }

    private var previewNoteContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(committedTitle)
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.inkBlue)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            previewMetaRow

            Text(formattedDate)
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.inkBlue.opacity(0.55))
                .tracking(0.3)
                .frame(maxWidth: .infinity)

            Text(text.trimmingCharacters(in: .whitespacesAndNewlines))
                .font(AppFonts.noteBody)
                .foregroundStyle(AppColors.inkBlue)
                .lineSpacing(6)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func previewNoteCard(maxHeight: CGFloat) -> some View {
        ScrollView(showsIndicators: false) {
            previewNoteContent
                .padding(24)
        }
        .frame(maxHeight: maxHeight)
        .background(AppColors.whiteInk)
        .clipShape(RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous))
    }

    private func sealedBottleView(assetName: String, showRolledNote: Bool) -> some View {
        ZStack {
            BottleAssetView(assetName: assetName, tint: AppColors.whiteInk)
                .frame(width: 72, height: 154)
                .shadow(color: AppColors.whiteInk.opacity(0.55), radius: 24)
                .shadow(color: AppColors.whiteInk.opacity(0.25), radius: 48)

            if showRolledNote {
                Image("rolled_note")
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 40)
                    .offset(y: -8)
                    .accessibilityHidden(true)
                    .transition(.opacity.combined(with: .scale(scale: 0.85)))
            }
        }
    }

    // MARK: - Casting

    private func castingScene(for bottle: Bottle) -> some View {
        ZStack {
            if showCastNote {
                previewNoteCard(maxHeight: 440)
                    .padding(.horizontal, 28)
                    .opacity(noteCardOpacity)
            }

            sealedBottleView(assetName: bottle.assetName, showRolledNote: false)
                .opacity(bottleOpacity)
                .offset(y: bottleY)
                .rotationEffect(.degrees(bottleRotation))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .transition(.opacity)
        .accessibilityHidden(true)
    }

    private func resetCastAnimation() {
        showCastNote = true
        noteCardOpacity = 1
        bottleY = 0
        bottleOpacity = 0
        bottleRotation = 0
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

    private var committedTitle: String {
        let t = titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? derivedTitle : t
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "d MMMM yyyy"
        return f.string(from: Date())
    }

    // MARK: - Actions

    private func handleCancel() {
        AppHaptics.light()
        isTextFieldFocused = false
        isTitleFocused = false
        withAnimation(AppMotion.standardSpring) {
            appState.goBack()
        }
    }

    private func handleComposeNext() {
        isTextFieldFocused = false
        isTitleFocused = false
        withAnimation(AppMotion.standardSpring) {
            step = .place
        }
    }

    private func handleSeal() {
        guard hasMeaningfulText else { return }
        isTextFieldFocused = false
        isTitleFocused = false
        isPlaceFocused = false

        let bodyText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let tag = selectedEmotion?.tag ?? "something small"

        if let parentID = appState.noteBackParentBottleID {
            appState.addNoteBack(body: bodyText, tag: tag, parentBottleID: parentID)
            appState.noteBackParentBottleID = nil
            AppHaptics.success()
            withAnimation(AppMotion.standardSpring) {
                appState.goBack()
            }
            return
        }

        var bottle = appState.nextCastBottle(
            title: committedTitle,
            body: bodyText,
            tag: tag,
            placeTag: selectedPlace
        )
        bottle.assetName = selectedBottleAsset

        castingBottle = bottle
        resetCastAnimation()
        step = .casting

        AppHaptics.castBottle()

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 900_000_000)

            withAnimation(.easeOut(duration: 0.35)) {
                noteCardOpacity = 0
                showCastNote = false
                bottleOpacity = 1
            }

            try? await Task.sleep(nanoseconds: 400_000_000)

            withAnimation(.easeIn(duration: 1.1)) {
                bottleY = -1200
                bottleRotation = bottle.rotation
                bottleOpacity = 0
            }

            try? await Task.sleep(nanoseconds: 1_150_000_000)
            appState.commitCastBottle(bottle)
            withAnimation(AppMotion.standardSpring) {
                step = .success
            }
        }
    }
}

private struct WriteBottlePreviewContainer: View {
    private let state: AppState = {
        let state = AppState()
        state.selectedWanderSelection = .emotion("nostalgia")
        return state
    }()

    var body: some View {
        WriteBottleView()
            .environment(state)
    }
}

#Preview {
    WriteBottlePreviewContainer()
}
