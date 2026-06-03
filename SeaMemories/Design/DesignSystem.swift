//
//  DesignSystem.swift
//  SeaMemories
//
//  Visual tokens for the prototype: colors, typography, motion, haptics.
//  Refined direction — small, delicate, editorial. No oversized type,
//  no heavy buttons, no shadows.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Colors

enum AppColors {
    /// Refined ink-blue used for the sea / focus / shore / write screens.
    static let seaBlue = Color(red: 0x15 / 255, green: 0x51 / 255, blue: 0xF2 / 255)

    /// Same hue used for ink marks on paper.
    static let inkBlue = Color(red: 0x15 / 255, green: 0x51 / 255, blue: 0xF2 / 255)

    /// Warm off-white paper — used as the note-reading background.
    static let paper = Color(red: 0xFA / 255, green: 0xF8 / 255, blue: 0xF0 / 255)

    /// Slightly deeper paper tone for cards and hairlines on the paper screen.
    static let paperSoft = Color(red: 0xF3 / 255, green: 0xEF / 255, blue: 0xE4 / 255)

    /// Dark ink for note body text (slightly softer than pure black).
    static let inkDark = Color(red: 0x2A / 255, green: 0x2A / 255, blue: 0x2A / 255)

    /// Muted grey for captions, secondary chrome, icon glyphs on paper.
    static let mutedGray = Color(red: 0x9B / 255, green: 0x9B / 255, blue: 0x9B / 255)

    /// Pure white — used as button fill on the sea.
    static let whiteInk = Color.white

    /// Cream tint applied to the hand-drawn bottle illustrations.
    /// Slightly warmer than pure white so the bottles read as ink-on-paper.
    static let bottleCream = Color(red: 0xFC / 255, green: 0xFB / 255, blue: 0xF6 / 255)
}

// MARK: - Typography

/// Token-based type scale. All sizes are intentionally small and editorial.
/// Use these directly — do not reach for arbitrary `Font.custom` calls.
enum AppFonts {
    /// Caveat SemiBold 26 — the only place Caveat is used. App logo / accent only.
    static let logo = Font.custom("Caveat-SemiBold", size: 26, relativeTo: .title)

    /// Geist Mono SemiBold 15 — note title / key labels.
    static let noteTitle = Font.custom("GeistMono-SemiBold", size: 15, relativeTo: .body)

    /// Geist Mono Regular 12 — most UI body text.
    static let body = Font.custom("GeistMono-Regular", size: 12, relativeTo: .body)

    /// Geist Mono Regular 12 — note body. Aliased separately for clarity at call sites.
    static let noteBody = Font.custom("GeistMono-Regular", size: 12, relativeTo: .body)

    /// Geist Mono Regular 12 — button labels.
    static let button = Font.custom("GeistMono-Regular", size: 12, relativeTo: .body)

    /// Geist Mono Medium 12 — emphasised UI body / selected chip / primary inline label.
    static let bodyEmphasis = Font.custom("GeistMono-Medium", size: 12, relativeTo: .body)

    /// Geist Mono Regular 10 — captions, micro labels, char counters.
    static let caption = Font.custom("GeistMono-Regular", size: 10, relativeTo: .caption)
}

// MARK: - Motion

enum AppMotion {
    /// Shared spring for screen and element transitions.
    static let standardSpring: Animation = .spring(response: 0.5, dampingFraction: 0.78)

    /// Slow, very subtle bobbing animation used by floating bottles.
    static func bob(duration: Double = 2.8) -> Animation {
        .easeInOut(duration: duration).repeatForever(autoreverses: true)
    }
}

// MARK: - Layout

enum AppLayout {
    static let screenHorizontalPadding: CGFloat = 24

    /// Sharp rectangular buttons — no rounding.
    static let buttonCornerRadius: CGFloat = 0
    static let buttonHorizontalPadding: CGFloat = 18
    static let buttonVerticalPadding: CGFloat = 10

    /// Width cap for note body so long lines don't sprawl edge to edge.
    static let noteBodyMaxWidth: CGFloat = 245

    /// Minimum tap target side for icon-only buttons.
    static let iconHitTarget: CGFloat = 32
}

// MARK: - Haptics

enum AppHaptics {
    static func light() {
        #if canImport(UIKit) && !os(visionOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    static func medium() {
        #if canImport(UIKit) && !os(visionOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
    }

    static func soft() {
        #if canImport(UIKit) && !os(visionOS)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }

    static func success() {
        #if canImport(UIKit) && !os(visionOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
}
