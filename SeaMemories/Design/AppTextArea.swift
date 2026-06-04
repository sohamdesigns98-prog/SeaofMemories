import SwiftUI

struct AppTextArea: View {
    @Binding var text: String
    let placeholder: String
    let maxCharacters: Int

    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: limitedText)
                .font(AppType.body)
                .foregroundStyle(AppColors.inkDark)
                .scrollContentBackground(.hidden)
                .padding(8)
                .background(AppColors.paper)
                .overlay(
                    Rectangle()
                        .stroke(AppColors.borderLight, lineWidth: 0.75)
                )

            if text.isEmpty {
                Text(placeholder)
                    .font(AppType.body)
                    .foregroundStyle(AppColors.mutedGray)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 16)
            }

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text("\(text.count) / \(maxCharacters)")
                        .font(AppType.meta)
                        .foregroundStyle(AppColors.mutedGray)
                        .padding(10)
                }
            }
        }
        .frame(minHeight: 120)
    }

    private var limitedText: Binding<String> {
        Binding(
            get: { text },
            set: { newValue in
                text = String(newValue.prefix(maxCharacters))
            }
        )
    }
}
