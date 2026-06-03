//
//  InkButton.swift
//  SeaMemories
//
//  Small, editorial button. Sharp corners, hugs its label, Geist Mono 12.
//  Three variants:
//   - .filled  — white fill, ink text. Primary action. Works on sea & paper.
//   - .outline — clear fill, thin ink stroke + ink text. Secondary on paper.
//   - .quiet   — text only, no chrome. Subtle inline action on paper.
//
//  No shadows. Padding is fixed to the design tokens so every button on every
//  screen reads at the same weight.
//

import SwiftUI

enum InkButtonVariant {
    case filled
    case outline
    case quiet
}

struct InkButton: View {
    let title: String
    var variant: InkButtonVariant = .filled
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.button)
                .tracking(0.2)
                .foregroundStyle(textColor)
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical, AppLayout.buttonVerticalPadding)
                .background(fillColor)
                .overlay(strokeOverlay)
        }
        .buttonStyle(InkButtonPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.45)
        .accessibilityLabel(title)
    }

    private var horizontalPadding: CGFloat {
        switch variant {
        case .filled, .outline: return AppLayout.buttonHorizontalPadding
        case .quiet:            return 6 // tighter inline padding so it reads as a label
        }
    }

    private var textColor: Color {
        AppColors.inkBlue
    }

    private var fillColor: Color {
        variant == .filled ? AppColors.whiteInk : Color.clear
    }

    @ViewBuilder
    private var strokeOverlay: some View {
        if variant == .outline {
            Rectangle().stroke(AppColors.inkBlue.opacity(0.3), lineWidth: 1)
        }
    }
}

private struct InkButtonPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Icon button

/// Minimal icon-only button for nav actions like back / close.
/// Lives in this file because it shares the same press-style + tokens.
struct InkIconButton: View {
    let systemName: String
    var label: String
    var tint: Color = AppColors.mutedGray
    var size: CGFloat = 13
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .regular))
                .foregroundStyle(tint)
                .frame(width: AppLayout.iconHitTarget, height: AppLayout.iconHitTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(InkButtonPressStyle())
        .accessibilityLabel(label)
    }
}

#Preview {
    VStack(spacing: 20) {
        ZStack {
            AppColors.seaBlue
            VStack(spacing: 10) {
                InkButton(title: "Add bottle") {}
                InkButton(title: "Open Note") {}
            }
        }
        .frame(height: 180)

        ZStack {
            AppColors.paper
            VStack(spacing: 10) {
                InkButton(title: "Keep this note") {}
                InkButton(title: "Leave a note back", variant: .outline) {}
                InkButton(title: "Let it drift", variant: .quiet) {}
                HStack {
                    InkIconButton(systemName: "xmark", label: "Close") {}
                    InkIconButton(systemName: "chevron.left", label: "Back") {}
                }
            }
        }
        .frame(height: 240)
    }
}
