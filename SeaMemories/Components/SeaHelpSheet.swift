//
//  SeaHelpSheet.swift
//  SeaMemories
//
//  Short guide to using the sea — bottle-note language only.
//

import SwiftUI

struct SeaHelpSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let tips: [(String, String)] = [
        ("Pan the sea", "Drag in any direction to explore bottle notes scattered across the water."),
        ("Select a bottle", "Tap a bottle to bring it forward."),
        ("Open a note", "Press and hold a bottle until it opens, then read what someone left."),
        ("Cast a bottle", "Tap + at the bottom to write a small memory and let it drift."),
        ("Keep a note", "When reading, add a note to your tidepool if you want to keep it."),
        ("Wander again", "Use the back arrow to choose another way to wander the sea.")
    ]

    var body: some View {
        ZStack {
            AppColors.paper.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    InkIconButton(
                        systemName: "xmark",
                        label: "Close",
                        tint: AppColors.mutedGray,
                        action: { dismiss() }
                    )
                }
                .padding(.horizontal, AppLayout.screenHorizontalPadding - 8)
                .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("how to use the sea")
                            .font(AppFonts.noteTitle)
                            .foregroundStyle(AppColors.inkBlue)
                            .padding(.top, 4)

                        ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(tip.0)
                                    .font(AppFonts.bodyEmphasis)
                                    .foregroundStyle(AppColors.inkBlue)
                                Text(tip.1)
                                    .font(AppFonts.body)
                                    .foregroundStyle(AppColors.inkDark.opacity(0.85))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.horizontal, AppLayout.screenHorizontalPadding)
                    .padding(.bottom, 32)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    Text("Preview")
        .sheet(isPresented: .constant(true)) {
            SeaHelpSheet()
        }
}
