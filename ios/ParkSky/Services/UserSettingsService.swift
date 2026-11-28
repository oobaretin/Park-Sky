import Foundation
import SwiftData

@MainActor
final class UserSettingsService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        ensureSettingsRow()
    }

    var hasCompletedOnboarding: Bool {
        get { load()?.hasCompletedOnboarding ?? false }
        set {
            guard let record = load() else { return }
            record.hasCompletedOnboarding = newValue
            try? context.save()
        }
    }

    private func load() -> UserSettingsRecord? {
        var descriptor = FetchDescriptor<UserSettingsRecord>(
            predicate: #Predicate { $0.settingsKey == "default" }
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private func ensureSettingsRow() {
        if load() != nil { return }
        context.insert(UserSettingsRecord())
        try? context.save()
    }
}