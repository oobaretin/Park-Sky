import Foundation

public final class WeekendComparisonService: Sendable {
    private let weatherClient: OpenMeteoClient

    public init(weatherClient: OpenMeteoClient) {
        self.weatherClient = weatherClient
    }

    public func compareWeekend(
        parks: [Park],
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) async throws -> [ParkWeekendScores] {
        let (saturday, sunday) = WeekendDates.upcomingWeekend(from: referenceDate, calendar: calendar)
        var results: [ParkWeekendScores] = []

        for park in parks {
            let forecasts = try await weatherClient.forecast(for: park, days: 10)
            let satForecast = forecasts.first { WeekendDates.isSameDay($0.date, saturday, calendar: calendar) }
            let sunForecast = forecasts.first { WeekendDates.isSameDay($0.date, sunday, calendar: calendar) }

            let satScore = satForecast.map { DayScore(date: saturday, score: $0.score, forecast: $0) }
            let sunScore = sunForecast.map { DayScore(date: sunday, score: $0.score, forecast: $0) }

            results.append(ParkWeekendScores(park: park, saturday: satScore, sunday: sunScore))
        }

        return results.sorted { ($0.bestDay?.score ?? 0) > ($1.bestDay?.score ?? 0) }
    }

    public func compare(
        parks: [Park],
        dayA: Date,
        dayB: Date,
        calendar: Calendar = .current
    ) async throws -> [ParkWeekendScores] {
        var results: [ParkWeekendScores] = []
        for park in parks {
            let forecasts = try await weatherClient.forecast(for: park, days: 16)
            let aForecast = forecasts.first { WeekendDates.isSameDay($0.date, dayA, calendar: calendar) }
            let bForecast = forecasts.first { WeekendDates.isSameDay($0.date, dayB, calendar: calendar) }
            let aScore = aForecast.map { DayScore(date: dayA, score: $0.score, forecast: $0) }
            let bScore = bForecast.map { DayScore(date: dayB, score: $0.score, forecast: $0) }
            results.append(ParkWeekendScores(park: park, saturday: aScore, sunday: bScore))
        }
        return results.sorted { ($0.bestDay?.score ?? 0) > ($1.bestDay?.score ?? 0) }
    }
}