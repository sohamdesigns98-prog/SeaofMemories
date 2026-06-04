//
//  InkButton.swift
//  SeaMemories
//
//  Minimal editorial button. White fill, ink-blue text, Geist Mono 12,
//  8pt corner radius. Three variants for sea and paper contexts.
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
    /// When true, the button expands to the width offered by its container.
    var isFullWidth: Bool = false
    let action: () -> Void

    private var cornerRadius: CGFloat { AppLayout.buttonCornerRadius }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.button)
                .tracking(0.2)
                .foregroundStyle(textColor)
                .frame(maxWidth: isFullWidth ? .infinity : nil)
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical, AppLayout.buttonVerticalPadding)
                .background(fillColor)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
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
        case .quiet:            return 10
        }
    }

    private var textColor: Color {
        switch variant {
        case .filled, .outline: return AppColors.inkBlue
        case .quiet:            return AppColors.inkBlue
        }
    }

    private var fillColor: Color {
        switch variant {
        case .filled:  return AppColors.whiteInk
        case .outline: return Color.clear
        case .quiet:   return Color.clear
        }
    }

    @ViewBuilder
    private var strokeOverlay: some View {
        if variant == .outline {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(AppColors.inkBlue.opacity(0.3), lineWidth: 1)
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
                InkButton(title: "Enter the sea", isFullWidth: true) {}
                    .frame(maxWidth: 260)
                InkButton(title: "Open Note") {}
            }
            .padding(.horizontal, 32)
        }
        .frame(height: 180)

        ZStack {
            AppColors.paper
            VStack(spacing: 10) {
                InkButton(title: "Keep this note") {}
                InkButton(title: "Leave a note back", variant: .outline) {}
                InkButton(title: "Let it drift", variant: .quiet) {}
            }
        }
        .frame(height: 240)
    }
}
