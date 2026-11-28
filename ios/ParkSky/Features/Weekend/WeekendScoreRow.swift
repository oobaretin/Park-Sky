import SwiftUI
import ParkSkyCore

struct WeekendScoreRow: View {
    let item: ParkWeekendScores
    var rank: Int = 0

    var body: some View {
        HStack(alignment: .top, spacing: ParkSkySpacing.md) {
            if rank > 0 {
                Text("\(rank)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 22, height: 22)
                    .background(.quaternary, in: Circle())
            }
            VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                Text(item.park.fullName)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                HStack(spacing: ParkSkySpacing.lg) {
                    miniScore("Sat", item.saturday)
                    miniScore("Sun", item.sunday)
                }
                if let best = item.bestDay, let forecast = best.forecast {
                    Text(VisitDaySummary.detail(forecast: forecast))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .parkSkyCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(ParkSkyAccessibility.weekendRowSummary(item, rank: rank))
        .accessibilityHint("Opens park forecast")
        .parkSkyScoreLayoutDynamicType()
    }

    private func miniScore(_ title: String, _ day: DayScore?) -> some View {
        HStack(spacing: ParkSkySpacing.xs) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            if let day {
                Text(ParkSkyScoreStyle.displayScore(day))
                    .font(.subheadline.monospacedDigit().bold())
                    .foregroundStyle(ParkSkyScoreStyle.color(for: day.score))
            } else {
                Text("—")
                    .foregroundStyle(.tertiary)
            }
        }
    }
}