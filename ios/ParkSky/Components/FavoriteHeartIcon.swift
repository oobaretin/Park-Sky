import SwiftUI

/// Heart affordance with crossfading SF Symbol — pair with `parkSkySuccessPulse` on toolbar buttons.
struct FavoriteHeartIcon: View {
    let isFavorite: Bool
    var size: Font = .subheadline
    var showWhenUnfavorited: Bool = true

    var body: some View {
        Group {
            if isFavorite || showWhenUnfavorited {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(size)
                    .foregroundStyle(isFavorite ? ParkSkyColors.accent : Color.secondary.opacity(0.55))
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.bounce, value: isFavorite)
            }
        }
        .accessibilityLabel(isFavorite ? "Favorite" : "Not a favorite")
    }
}