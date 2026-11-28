import SwiftUI
import ParkSkyCore

struct ParkRowView: View {
    let park: Park
    let isFavorite: Bool

    var body: some View {
        HStack(alignment: .center, spacing: ParkSkySpacing.md) {
            ParkCodeBadge(code: park.parkCode)
            VStack(alignment: .leading, spacing: ParkSkySpacing.xs) {
                Text(park.fullName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                if !park.states.isEmpty {
                    Text(park.states)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            FavoriteHeartIcon(isFavorite: isFavorite)
        }
        .padding(.vertical, ParkSkySpacing.xs)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(park.fullName). \(isFavorite ? "Saved to favorites" : "Not saved"). \(park.states)")
        .accessibilityHint("Opens park details")
    }
}