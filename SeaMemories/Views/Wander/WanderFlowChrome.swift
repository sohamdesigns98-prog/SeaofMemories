//
//  WanderFlowChrome.swift
//  SeaMemories
//
//  Shared top bar for wander entry screens.
//

import SwiftUI

func wanderTopBar(onBack: @escaping () -> Void) -> some View {
    HStack {
        InkIconButton(
            systemName: "chevron.left",
            label: "Back",
            tint: AppColors.whiteInk.opacity(0.75),
            action: {
                AppHaptics.light()
                onBack()
            }
        )
        Spacer()
    }
    .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
    .padding(.top, 8)
}
