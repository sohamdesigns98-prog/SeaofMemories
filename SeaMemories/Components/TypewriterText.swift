//
//  TypewriterText.swift
//  SeaMemories
//
//  Reveals a string one character at a time. Honors Reduce Motion (instant
//  reveal) and supports tap-to-skip so re-readers aren't forced to wait.
//

import SwiftUI

struct TypewriterText: View {
    let text: String
    var charactersPerSecond: Double = 38
    var font: Font = AppFonts.noteBody
    var color: Color = AppColors.inkDark
    /// When true, the full text is shown immediately (used for re-reads).
    var skipAnimation: Bool = false
    var lineSpacing: CGFloat = 5
    var alignment: TextAlignment = .leading

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealCount: Int = 0

    var body: some View {
        Text(prefix)
            .font(font)
            .foregroundStyle(color)
            .lineSpacing(lineSpacing)
            .multilineTextAlignment(alignment)
            .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .center)
            .contentShape(Rectangle())
            .onTapGesture {
                guard revealCount < text.count else { return }
                revealCount = text.count
                AppHaptics.soft()
            }
            .task(id: text) {
                if reduceMotion || skipAnimation {
                    revealCount = text.count
                    return
                }
                revealCount = 0
                let perCharNanos = UInt64(1_000_000_000 / max(charactersPerSecond, 1))
                for i in 1...text.count {
                    if revealCount >= text.count { return }
                    revealCount = i
                    try? await Task.sleep(nanoseconds: perCharNanos)
                    if Task.isCancelled { return }
                }
            }
    }

    private var prefix: String {
        guard revealCount < text.count else { return text }
        return String(text.prefix(revealCount))
    }
}

#Preview {
    ZStack {
        AppColors.paper.ignoresSafeArea()
        TypewriterText(text: "We sat by the window and watched it rain on King Street. You laughed at something I said and I forgot the rest of the night, but not that.")
            .frame(maxWidth: AppLayout.noteBodyMaxWidth)
    }
}
