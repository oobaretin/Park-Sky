import Foundation

public struct WeekendWidgetSnapshot: Codable, Sendable, Equatable {
    public let updatedAt: Date
    public let weekendLabel: String
    public let isProUnlocked: Bool
    public let hasFavorites: Bool
    public let leaderParkName: String?
    public let leaderParkCode: String?
    public let saturdayScore: Double?
    public let sundayScore: Double?
    public let bestDayShortLabel: String?
    public let bestScore: Double?

    public init(
        updatedAt: Date = .now,
        weekendLabel: String,
        isProUnlocked: Bool,
        hasFavorites: Bool,
        leaderParkName: String? = nil,
        leaderParkCode: String? = nil,
        saturdayScore: Double? = nil,
        sundayScore: Double? = nil,
        bestDayShortLabel: String? = nil,
        bestScore: Double? = nil
    ) {
        self.updatedAt = updatedAt
        self.weekendLabel = weekendLabel
        self.isProUnlocked = isProUnlocked
        self.hasFavorites = hasFavorites
        self.leaderParkName = leaderParkName
        self.leaderParkCode = leaderParkCode
        self.saturdayScore = saturdayScore
        self.sundayScore = sundayScore
        self.bestDayShortLabel = bestDayShortLabel
        self.bestScore = bestScore
    }

    public static func locked(weekendLabel: String) -> WeekendWidgetSnapshot {
        WeekendWidgetSnapshot(
            weekendLabel: weekendLabel,
            isProUnlocked: false,
            hasFavorites: true
        )
    }

    public static func noFavorites(weekendLabel: String, isProUnlocked: Bool) -> WeekendWidgetSnapshot {
        WeekendWidgetSnapshot(
            weekendLabel: weekendLabel,
            isProUnlocked: isProUnlocked,
            hasFavorites: false
        )
    }
}

public enum WeekendWidgetSnapshotStore {
    public static func load() -> WeekendWidgetSnapshot? {
        guard let defaults = UserDefaults(suiteName: AppGroupConstants.suiteName),
              let data = defaults.data(forKey: AppGroupConstants.weekendSnapshotKey) else {
            return nil
        }
        return try? JSONDecoder().decode(WeekendWidgetSnapshot.self, from: data)
    }

    public static func save(_ snapshot: WeekendWidgetSnapshot) {
        guard let defaults = UserDefaults(suiteName: AppGroupConstants.suiteName),
              let data = try? JSONEncoder().encode(snapshot) else {
            return
        }
        defaults.set(data, forKey: AppGroupConstants.weekendSnapshotKey)
    }
}