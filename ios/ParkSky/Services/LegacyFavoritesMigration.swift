import Foundation
import SwiftData
import ParkSkyCore

/// One-time import from UserDefaults `favoriteParks` / onboarding flag.
enum LegacyFavoritesMigration {
    private static let migratedKey = "parksky.swiftDataMigrated"
    private static let legacyFavoritesKey = "favoriteParks"
    private static let legacyOnboardingKey = "hasCompletedOnboarding"

    static func migrateIfNeeded(context: ModelContext) throws {
        guard !UserDefaults.standard.bool(forKey: migratedKey) else { return }

        let existing = try context.fetch(FetchDescriptor<FavoriteParkRecord>())
        if existing.isEmpty, let data = UserDefaults.standard.data(forKey: legacyFavoritesKey) {
            let parks = (try? JSONDecoder().decode([Park].self, from: data)) ?? []
            for (index, park) in parks.enumerated() {
                context.insert(FavoriteParkRecord(park: park, sortOrder: index))
            }
        }

        let settingsFetch = FetchDescriptor<UserSettingsRecord>()
        let settings = try context.fetch(settingsFetch)
        if settings.isEmpty {
            let onboarding = UserDefaults.standard.bool(forKey: legacyOnboardingKey)
            context.insert(UserSettingsRecord(hasCompletedOnboarding: onboarding))
        } else if UserDefaults.standard.bool(forKey: legacyOnboardingKey),
                  let record = settings.first {
            record.hasCompletedOnboarding = true
        }

        try context.save()
        UserDefaults.standard.set(true, forKey: migratedKey)
    }
}