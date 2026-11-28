import Foundation
import SwiftUI
import ParkSkyCore

/// VoiceOver copy and shared accessibility strings.
enum ParkSkyAccessibility {
    static func dayScoreLabel(dayName: String, day: DayScore?) -> String {
        guard let day else { return "\(dayName), no score" }
        let score = Int(day.score.rounded())
        let quality = ParkSkyScoreStyle.label(for: day.score)
        return "\(dayName), score \(score), \(quality)"
    }

    static func weekendHeroSummary(_ item: ParkWeekendScores) -> String {
        var parts = ["Best bet this weekend, \(item.park.fullName)."]
        if let sat = item.saturday {
            parts.append(dayScoreLabel(dayName: "Saturday", day: sat))
        }
        if let sun = item.sunday {
            parts.append(dayScoreLabel(dayName: "Sunday", day: sun))
        }
        if let best = item.bestDay, let forecast = best.forecast {
            parts.append(VisitDaySummary.headline(score: best.score, weatherCode: forecast.weatherCode))
        }
        return parts.joined(separator: " ")
    }

    static func weekendRowSummary(_ item: ParkWeekendScores, rank: Int) -> String {
        "Rank \(rank), \(item.park.fullName). \(dayScoreLabel(dayName: "Saturday", day: item.saturday)). \(dayScoreLabel(dayName: "Sunday", day: item.sunday))"
    }
}

extension View {
    /// Keeps dense score layouts readable up through extra-large Dynamic Type.
    func parkSkyScoreLayoutDynamicType() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}