//
//  PlaceWanderView.swift
//  SeaMemories
//
//  Choose where the sea should open — emotional Sydney shores.
//

import SwiftUI

struct PlaceWanderView: View {
    @Environment(AppState.self) private var appState
    let onBack: () -> Void

    @State private var selectedPlace: PlaceOption = WanderCatalog.defaultPlace

    var body: some View {
        VStack(spacing: 0) {
            wanderTopBar(onBack: onBack)

            Text("Where should the sea open?")
                .font(AppFonts.noteTitle)
                .foregroundStyle(AppColors.whiteInk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.top, 20)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    placeSection(
                        title: "Popular shores",
                        places: WanderCatalog.popularShores
                    )
                    placeSection(
                        title: "Everyday shores",
                        places: WanderCatalog.everydayShores
                    )
                }
                .padding(.horizontal, AppLayout.screenHorizontalPadding)
                .padding(.top, 24)
                .padding(.bottom, 16)
            }

            InkButton(title: "Open \(selectedPlace.name)") {
                AppHaptics.light()
                withAnimation(AppMotion.standardSpring) {
                    appState.completeWanderChoice(
                        mode: .place,
                        selection: .place(selectedPlace)
                    )
                }
            }
            .padding(.bottom, 36)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.seaBlue.ignoresSafeArea())
    }

    private func placeSection(title: String, places: [PlaceOption]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(AppFonts.caption)
                .tracking(2.2)
                .foregroundStyle(AppColors.whiteInk.opacity(0.45))
                .padding(.leading, 4)

            ForEach(places) { place in
                placeCard(for: place)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func placeCard(for place: PlaceOption) -> some View {
        let isSelected = selectedPlace.id == place.id

        return Button {
            AppHaptics.soft()
            withAnimation(AppMotion.standardSpring) {
                selectedPlace = place
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(place.name)
                        .font(isSelected ? AppFonts.bodyEmphasis : AppFonts.body)
                        .foregroundStyle(isSelected ? AppColors.inkBlue : AppColors.whiteInk.opacity(0.9))

                    Text("\(place.bottleCount) bottles")
                        .font(AppFonts.caption)
                        .foregroundStyle(isSelected ? AppColors.inkBlue.opacity(0.75) : AppColors.whiteInk.opacity(0.5))

                    Text(place.moodSummary)
                        .font(AppFonts.caption)
                        .foregroundStyle(isSelected ? AppColors.inkBlue.opacity(0.65) : AppColors.whiteInk.opacity(0.42))
                        .tracking(0.2)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(isSelected ? AppColors.whiteInk : AppColors.whiteInk.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppLayout.buttonCornerRadius, style: .continuous)
                    .stroke(AppColors.whiteInk.opacity(isSelected ? 0 : 0.18), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    PlaceWanderView(onBack: {})
        .environment(AppState())
}
