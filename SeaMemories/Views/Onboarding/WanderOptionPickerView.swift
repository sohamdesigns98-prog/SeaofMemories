//
//  WanderOptionPickerView.swift
//  SeaMemories
//
//  Sub-picker for time, place, or feeling wander modes.
//

import SwiftUI

struct WanderOptionPickerView: View {
    @Environment(AppState.self) private var appState

    let mode: WanderMode
    let options: [String]
    let onSelect: (WanderSelection) -> Void

    var body: some View {
        VStack(spacing: 0) {
            topBar

            Text(pickerQuestion)
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 24)
                .padding(.bottom, 20)

            if mode == .place {
                Text("Exact location is never shown.")
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.whiteInk.opacity(0.55))
                    .tracking(0.3)
                    .padding(.bottom, 16)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 8) {
                    ForEach(options, id: \.self) { option in
                        optionRow(option)
                    }
                }
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    private var pickerQuestion: String {
        switch mode {
        case .time:    return "What kind of moment?"
        case .place:   return "Choose a place for this wander."
        case .feeling: return "What are you in the mood for?"
        case .surprise: return ""
        }
    }

    private var topBar: some View {
        HStack {
            InkIconButton(
                systemName: "chevron.left",
                label: "Back",
                tint: AppColors.whiteInk.opacity(0.75),
                action: { appState.selectedWanderMode = nil }
            )
            Spacer()
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
        .padding(.top, 8)
    }

    private func optionRow(_ option: String) -> some View {
        Button {
            AppHaptics.light()
            let selection: WanderSelection = switch mode {
            case .time:    .time(option)
            case .place:   .place(option)
            case .feeling: .feeling(option)
            case .surprise: .surprise
            }
            onSelect(selection)
        } label: {
            HStack {
                Text(option)
                    .font(AppFonts.bodyEmphasis)
                    .foregroundStyle(AppColors.inkBlue)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppColors.whiteInk)
            .clipShape(RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option)
    }
}

#Preview {
    WanderOptionPickerView(
        mode: .feeling,
        options: WanderOptions.feeling,
        onSelect: { _ in }
    )
    .environment(AppState())
}
