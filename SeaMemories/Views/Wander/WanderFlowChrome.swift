//
//  WanderFlowChrome.swift
//  SeaMemories
//
//  Shared top bar for wander entry screens.
//

import SwiftUI

func wanderTopBar(onBack: @escaping () -> Void) -> some View {
    AppTopBar {
        InkIconButton(
            systemName: "chevron.left",
            label: "Back",
            tint: AppColors.whiteInk.opacity(0.75),
            action: {
                AppHaptics.light()
                onBack()
            }
        )
    } trailing: {
        EmptyView()
    }
}
