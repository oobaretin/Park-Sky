import SwiftUI

/// Skeleton UI for Doherty threshold — shown while the first fetch runs.
struct WeekendLoadingPlaceholder: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ParkSkySpacing.xl) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(.quaternary)
                    .frame(width: 160, height: 14)
                    .padding(.horizontal, ParkSkySpacing.lg)

                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.quaternary)
                    .frame(height: 220)
                    .padding(.horizontal, ParkSkySpacing.lg)

                ForEach(0..<3, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.quaternary)
                        .frame(height: 96)
                        .padding(.horizontal, ParkSkySpacing.lg)
                        .opacity(reduceMotion ? 1 : 1 - Double(index) * 0.08)
                }
            }
            .padding(.top, ParkSkySpacing.sm)
        }
        .redacted(reason: .placeholder)
        .accessibilityLabel("Loading weekend scores")
    }
}