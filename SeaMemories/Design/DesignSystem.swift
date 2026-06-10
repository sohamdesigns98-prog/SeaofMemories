//
//  DesignSystem.swift
//  SeaMemories
//
//  Single source of truth for visual tokens: colors, typography, motion,
//  haptics, layout, and spacing. All UI components reference these enums.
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

    /// Alias used by text-area surfaces — same warm paper family.
    static let linen = paper

    /// Dark ink for note body text (slightly softer than pure black).
    static let inkDark = Color(red: 0x2A / 255, green: 0x2A / 255, blue: 0x2A / 255)

    /// Muted grey for captions, secondary chrome, icon glyphs on paper.
    static let mutedGray = Color(red: 0x9B / 255, green: 0x9B / 255, blue: 0x9B / 255)

    /// Pure white — used as button fill on the sea.
    static let whiteInk = Color.white

    static let whiteInk60 = Color.white.opacity(0.6)
    static let whiteInk30 = Color.white.opacity(0.3)

    static let borderLight = Color.black.opacity(0.12)
    static let borderOnBlue = Color.white.opacity(0.25)

    /// Cream tint applied to the hand-drawn bottle illustrations.
    static let bottleCream = Color(red: 0xFC / 255, green: 0xFB / 255, blue: 0xF6 / 255)
}

// MARK: - Typography

enum AppFonts {
    static let publicoRoman = "PublicoText-Roman"
    static let geistRegular = "GeistMono-Regular"
    static let geistMedium = "GeistMono-Medium"
    static let geistSemiBold = "GeistMono-SemiBold"
    static let geistBold = "GeistMono-Bold"
    static let caveatSemiBold = "Caveat-SemiBold"

    /// Caveat SemiBold 12 — handwritten sea hints.
    static let handwritten = Font.custom(caveatSemiBold, size: 12, relativeTo: .caption)

    /// Publico Text Roman 26 — app logo / accent only.
    static let logo = Font.custom(publicoRoman, size: 26, relativeTo: .title)

    /// Publico Text Roman 32 — onboarding poster titles.
    static let onboardingTitle = Font.custom(publicoRoman, size: 32, relativeTo: .title)

    /// Geist Mono Regular 13 — onboarding body copy.
    static let onboardingBody = Font.custom(geistRegular, size: 13, relativeTo: .body)

    /// Geist Mono SemiBold 15 — note title / key labels.
    static let noteTitle = Font.custom(geistSemiBold, size: 15, relativeTo: .body)

    /// Geist Mono Regular 12 — most UI body text.
    static let body = Font.custom(geistRegular, size: 12, relativeTo: .body)

    /// Geist Mono Regular 12 — note body.
    static let noteBody = Font.custom(geistRegular, size: 12, relativeTo: .body)

    /// Geist Mono Regular 12 — button labels.
    static let button = Font.custom(geistRegular, size: 12, relativeTo: .body)

    /// Geist Mono Medium 12 — emphasised UI body / selected chip.
    static let bodyEmphasis = Font.custom(geistMedium, size: 12, relativeTo: .body)

    /// Geist Mono Regular 10 — captions, micro labels, char counters.
    static let caption = Font.custom(geistRegular, size: 10, relativeTo: .caption)

    static func regular(_ size: CGFloat) -> Font {
        .custom(geistRegular, size: size)
    }

    static func medium(_ size: CGFloat) -> Font {
        .custom(geistMedium, size: size)
    }

    static func semiBold(_ size: CGFloat) -> Font {
        .custom(geistSemiBold, size: size)
    }

    static func bold(_ size: CGFloat) -> Font {
        .custom(geistBold, size: size)
    }
}

/// Semantic type aliases for components that prefer role-based naming.
enum AppType {
    static var logo: Font { AppFonts.logo }
    static var noteTitle: Font { AppFonts.noteTitle }
    static var body: Font { AppFonts.body }
    static var noteBody: Font { AppFonts.noteBody }
    static var button: Font { AppFonts.button }
    static var chip: Font { AppFonts.bodyEmphasis }
    static var meta: Font { AppFonts.caption }
}

// MARK: - Motion

enum AppMotion {
    /// Shared spring for screen and element transitions.
    static let standardSpring: Animation = .spring(response: 0.5, dampingFraction: 0.78)

    static let softSpring = standardSpring

    static let slowSpring: Animation = .spring(response: 0.8, dampingFraction: 0.85)

    static let quickEase: Animation = .easeOut(duration: 0.18)

    static let bottleOpen: Animation = .spring(response: 0.55, dampingFraction: 0.72)

    static let castBottle: Animation = .easeInOut(duration: 1.1)

    static func bob(duration: Double = 2.8) -> Animation {
        .easeInOut(duration: duration).repeatForever(autoreverses: true)
    }
}

// MARK: - Layout

enum AppLayout {
    static let screenHorizontalPadding: CGFloat = 24

    /// Rounded rectangular buttons — 8pt corner radius.
    static let buttonCornerRadius: CGFloat = 8
    static let buttonHorizontalPadding: CGFloat = 24
    static let buttonVerticalPadding: CGFloat = 12

    /// Width cap for note body so long lines don't sprawl edge to edge.
    static let noteBodyMaxWidth: CGFloat = 245

    /// Minimum tap target side for icon-only buttons.
    static let iconHitTarget: CGFloat = 32

    /// Shared top navigation chrome — matches `NoteReadingView` placement.
    static let topBarHorizontalPadding = screenHorizontalPadding - 8
    static let topBarTopPadding: CGFloat = 4
    static let topBarContentHeight: CGFloat = iconHitTarget

    static func topBarEdgePadding(safeAreaTop: CGFloat) -> CGFloat {
        safeAreaTop + topBarTopPadding
    }

    static func topBarReservedHeight(safeAreaTop: CGFloat) -> CGFloat {
        topBarEdgePadding(safeAreaTop: safeAreaTop) + topBarContentHeight
    }
}

enum AppSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

enum AppRadius {
    static let button: CGFloat = 8
    static let card: CGFloat = 6
    static let sheet: CGFloat = 14
    static let chip: CGFloat = 8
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

    static func lightTap() { light() }

    static func bottleTap() {
        #if canImport(UIKit) && !os(visionOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.72)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) {
            UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.55)
        }
        #endif
    }

    static func corkPop() {
        #if canImport(UIKit) && !os(visionOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.8)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.45)
        }
        #endif
    }

    static func save() { success() }

    static func castBottle() {
        #if canImport(UIKit) && !os(visionOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.6)
        #endif
    }
}
