import SwiftData

enum AppContainer {
    static let schema = Schema([
        FavoriteParkRecord.self,
        UserSettingsRecord.self,
    ])

    static let shared: ModelContainer = {
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("SwiftData container failed: \(error)")
        }
    }()
}