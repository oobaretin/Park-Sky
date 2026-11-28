import SwiftUI
import ParkSkyCore

struct ScoreDayPill: View {
    let title: String
    let day: DayScore?
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: ParkSkySpacing.xs) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            if let day {
                Text(ParkSkyScoreStyle.displayScore(day))
                    .font(compact ? .title3.monospacedDigit().bold() : .title.monospacedDigit().bold())
                    .foregroundStyle(ParkSkyScoreStyle.color(for: day.score))
                Text(ParkSkyScoreStyle.label(for: day.score))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                Text("—")
                    .font(compact ? .title3 : .title)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(ParkSkySpacing.md)
        .background(scoreTint.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ParkSkyAccessibility.dayScoreLabel(dayName: title, day: day))
        .parkSkyScoreLayoutDynamicType()
    }

    private var scoreTint: Color {
        guard let day else { return Color.primary.opacity(0.15) }
        return ParkSkyScoreStyle.color(for: day.score)
    }
}