import SwiftUI

struct InkChip: View {
    let title: String
    let isSelected: Bool
    let onBlue: Bool
    let action: () -> Void

    var body: some View {
        Button {
            AppHaptics.light()
            action()
        } label: {
            Text(title)
                .font(AppType.chip)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(background)
                .foregroundStyle(foreground)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.chip, style: .continuous)
                        .stroke(border, lineWidth: 0.75)
                )
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.chip, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        if isSelected {
            return onBlue ? AppColors.whiteInk : AppColors.inkBlue
        }
        return .clear
    }

    private var foreground: Color {
        if isSelected {
            return onBlue ? AppColors.inkBlue : AppColors.whiteInk
        }
        return onBlue ? AppColors.whiteInk60 : AppColors.inkDark.opacity(0.65)
    }

    private var border: Color {
        isSelected ? .clear : (onBlue ? AppColors.borderOnBlue : AppColors.borderLight)
    }
}
