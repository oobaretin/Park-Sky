import Foundation
import SwiftData

@Model
final class UserSettingsRecord {
    @Attribute(.unique) var settingsKey: String
    var hasCompletedOnboarding: Bool

    init(settingsKey: String = "default", hasCompletedOnboarding: Bool = false) {
        self.settingsKey = settingsKey
        self.hasCompletedOnboarding = hasCompletedOnboarding
    }
}