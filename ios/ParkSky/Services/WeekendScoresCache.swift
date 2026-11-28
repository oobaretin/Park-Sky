import Foundation
import ParkSkyCore

struct WeekendCompareCache: Codable {
    let updatedAt: Date
    let scores: [ParkWeekendScores]
}

enum WeekendScoresCache {
    private static let key = "weekendCompareCache"

    static func load() -> WeekendCompareCache? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WeekendCompareCache.self, from: data)
    }

    static func save(scores: [ParkWeekendScores]) {
        let cache = WeekendCompareCache(updatedAt: .now, scores: scores)
        guard let data = try? JSONEncoder().encode(cache) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}