import SwiftUI
import ParkSkyCore

struct ForecastDayCard: View {
    let day: DailyForecast

    private var isToday: Bool {
        Calendar.current.isDateInToday(day.date)
    }

    var body: some View {
        HStack(alignment: .center, spacing: ParkSkySpacing.md) {
            VStack(alignment: .leading, spacing: ParkSkySpacing.xs) {
                HStack(spacing: ParkSkySpacing.sm) {
                    Text(day.date, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                        .font(.subheadline.weight(.semibold))
                    if isToday {
                        Text("Today")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(ParkSkyColors.accent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(ParkSkyColors.accent.opacity(0.12), in: Capsule())
                    }
                }
                Text(VisitDaySummary.headline(score: day.score, weatherCode: day.weatherCode))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(VisitDaySummary.detail(forecast: day))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(2)
            }
            Spacer(minLength: ParkSkySpacing.sm)
            VStack(alignment: .trailing, spacing: ParkSkySpacing.xs) {
                Text(ParkSkyTemperature.rangeF(maxC: day.temperatureMaxC, minC: day.temperatureMinC))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                Text(String(format: "%.0f", day.score))
                    .font(.title2.monospacedDigit().bold())
                    .foregroundStyle(ParkSkyScoreStyle.color(for: day.score))
                Text(ParkSkyScoreStyle.label(for: day.score))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .parkSkyCard(padding: ParkSkySpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(forecastAccessibilityLabel)
        .parkSkyScoreLayoutDynamicType()
    }

    private var forecastAccessibilityLabel: String {
        let date = day.date.formatted(date: .abbreviated, time: .omitted)
        let score = Int(day.score.rounded())
        let quality = ParkSkyScoreStyle.label(for: day.score)
        return "\(date). \(VisitDaySummary.headline(score: day.score, weatherCode: day.weatherCode)). Score \(score), \(quality). \(VisitDaySummary.detail(forecast: day))"
    }
}