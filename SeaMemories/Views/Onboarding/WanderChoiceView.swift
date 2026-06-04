//
//  WanderChoiceView.swift
//  SeaMemories
//
//  How do you want to wander? Time, place, feeling, or surprise.
//

import SwiftUI

struct WanderChoiceView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        Group {
            if let mode = appState.selectedWanderMode, mode != .surprise {
                WanderOptionPickerView(
                    mode: mode,
                    options: options(for: mode),
                    onSelect: { appState.selectWander($0) }
                )
            } else {
                choiceGrid
            }
        }
        .animation(AppMotion.standardSpring, value: appState.selectedWanderMode)
    }

    // MARK: - Main grid

    private var choiceGrid: some View {
        VStack(spacing: 0) {
            choiceTopBar

            Text("How do you want to wander?")
                .font(AppFonts.logo)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .padding(.top, 16)
                .padding(.horizontal, 24)

            Spacer(minLength: 24)

            VStack(spacing: 10) {
                ForEach(WanderMode.allCases) { mode in
                    wanderCard(for: mode)
                }
            }
            .padding(.horizontal, AppLayout.screenHorizontalPadding)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    private func wanderCard(for mode: WanderMode) -> some View {
        Button {
            AppHaptics.light()
            if mode == .surprise {
                appState.selectWander(.surprise)
            } else {
                appState.selectedWanderMode = mode
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(mode.title)
                    .font(AppFonts.bodyEmphasis)
                    .foregroundStyle(AppColors.inkBlue)
                Text(mode.subtitle)
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.inkBlue.opacity(0.65))
                    .tracking(0.2)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(AppColors.whiteInk)
            .clipShape(RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(mode.title). \(mode.subtitle)")
    }

    private var choiceTopBar: some View {
        HStack {
            InkIconButton(
                systemName: "chevron.left",
                label: "Back",
                tint: AppColors.whiteInk.opacity(0.75),
                action: {
                    AppHaptics.light()
                    withAnimation(AppMotion.standardSpring) {
                        appState.revisitOnboarding()
                    }
                }
            )
            Spacer()
        }
        .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
        .padding(.top, 8)
    }

    private func options(for mode: WanderMode) -> [String] {
        switch mode {
        case .time:     return WanderOptions.time
        case .place:    return WanderOptions.place
        case .feeling:  return WanderOptions.feeling
        case .surprise: return []
        }
    }
}

#Preview {
    WanderChoiceView()
        .environment(AppState())
}
