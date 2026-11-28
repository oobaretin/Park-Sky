import SwiftUI
import ParkSkyCore

struct WeekendHeroCard: View {
    let winner: ParkWeekendScores
    let runnerUp: ParkWeekendScores?

    private var bestDayName: String? {
        guard let best = winner.bestDay else { return nil }
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: best.date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ParkSkySpacing.md) {
            Label("Best bet this weekend", systemImage: "star.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ParkSkyColors.accent)

            Text(shortParkName(winner.park.fullName))
                .font(.title2.bold())
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.85)
                .lineLimit(3)

            if let best = winner.bestDay, let forecast = best.forecast {
                Text(VisitDaySummary.headline(score: best.score, weatherCode: forecast.weatherCode))
                    .font(.subheadline.weight(.medium))
                Text(VisitDaySummary.detail(forecast: forecast))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let dayName = bestDayName {
                    Text("Go \(dayName)")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, ParkSkySpacing.sm)
                        .padding(.vertical, ParkSkySpacing.xs)
                        .background(ParkSkyColors.accent.opacity(0.12), in: Capsule())
                        .foregroundStyle(ParkSkyColors.accent)
                }
            }

            HStack(spacing: ParkSkySpacing.md) {
                ScoreDayPill(title: "Saturday", day: winner.saturday)
                ScoreDayPill(title: "Sunday", day: winner.sunday)
            }

            if let runnerUp, let wBest = winner.bestDay?.score, let rBest = runnerUp.bestDay?.score {
                let delta = wBest - rBest
                if delta > 0 {
                    Text(String(format: "%.0f pts ahead of %@", delta, shortParkName(runnerUp.park.fullName)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(ParkSkySpacing.lg)
        .background(
            LinearGradient(
                colors: [ParkSkyColors.heroGradientTop, ParkSkyColors.heroGradientBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(ParkSkyColors.accent.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(ParkSkyAccessibility.weekendHeroSummary(winner))
        .accessibilityHint("Opens park forecast and seven day weather")
    }

    private func shortParkName(_ name: String) -> String {
        name.replacingOccurrences(of: " National Park & Preserve", with: "")
            .replacingOccurrences(of: " National Park", with: "")
            .replacingOccurrences(of: " National Preserve", with: "")
    }
}