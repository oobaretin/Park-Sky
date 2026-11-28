import Foundation

public struct DayScore: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let date: Date
    public let score: Double
    public let forecast: DailyForecast?

    public init(date: Date, score: Double, forecast: DailyForecast?) {
        self.id = ISO8601DateFormatter().string(from: date)
        self.date = date
        self.score = score
        self.forecast = forecast
    }
}

public struct ParkWeekendScores: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let park: Park
    public let saturday: DayScore?
    public let sunday: DayScore?
    public let bestDay: DayScore?

    public init(park: Park, saturday: DayScore?, sunday: DayScore?) {
        self.id = park.parkCode
        self.park = park
        self.saturday = saturday
        self.sunday = sunday
        let candidates = [saturday, sunday].compactMap { $0 }
        self.bestDay = candidates.max(by: { $0.score < $1.score })
    }
}