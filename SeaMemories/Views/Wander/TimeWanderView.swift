//
//  TimeWanderView.swift
//  SeaMemories
//
//  Choose a year to drift through before entering the sea.
//

import SwiftUI

struct TimeWanderView: View {
    @Environment(AppState.self) private var appState
    let onBack: () -> Void

    @State private var selectedIndex: Int = WanderCatalog.years.firstIndex(of: WanderCatalog.defaultYear) ?? 5

    private var selectedYear: String {
        WanderCatalog.years[selectedIndex]
    }

    var body: some View {
        VStack(spacing: 0) {
            wanderTopBar(onBack: onBack)

            Text("Choose a year to drift through")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 20)

            WanderWheelPicker(items: WanderCatalog.years, selectedIndex: $selectedIndex)
                .padding(.horizontal, 24)
                .padding(.top, 28)

            Text(WanderCatalog.timeMicrocopy(for: selectedYear))
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.whiteInk.opacity(0.55))
                .tracking(0.3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .padding(.top, 20)
                .animation(AppMotion.quickEase, value: selectedYear)

            Spacer(minLength: 0)

            InkButton(title: "Enter \(selectedYear)") {
                AppHaptics.light()
                withAnimation(AppMotion.standardSpring) {
                    appState.completeWanderChoice(
                        mode: .time,
                        selection: .time(selectedYear)
                    )
                }
            }
            .padding(.bottom, 36)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }
}

#Preview {
    TimeWanderView(onBack: {})
        .environment(AppState())
}
