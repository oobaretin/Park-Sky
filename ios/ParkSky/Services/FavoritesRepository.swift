import Foundation
import SwiftData
import ParkSkyCore

@MainActor
final class FavoritesRepository: ObservableObject {
    @Published private(set) var parks: [Park] = []

    var onParksDidChange: (() -> Void)?

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        do {
            try LegacyFavoritesMigration.migrateIfNeeded(context: context)
            reload()
        } catch {
            parks = []
        }
    }

    func contains(_ park: Park) -> Bool {
        parks.contains { $0.parkCode == park.parkCode }
    }

    func add(_ park: Park) {
        guard !contains(park) else { return }
        let nextOrder = (try? maxSortOrder()).map { $0 + 1 } ?? parks.count
        context.insert(FavoriteParkRecord(park: park, sortOrder: nextOrder))
        persistAfterChange(haptic: true)
    }

    func remove(_ park: Park) {
        guard let record = fetchRecord(parkCode: park.parkCode) else { return }
        context.delete(record)
        persistAfterChange(haptic: false)
    }

    func remove(atOffsets offsets: IndexSet) {
        for index in offsets {
            guard parks.indices.contains(index) else { continue }
            let code = parks[index].parkCode
            if let record = fetchRecord(parkCode: code) {
                context.delete(record)
            }
        }
        persistAfterChange(haptic: false)
    }

    func reload() {
        do {
            let descriptor = FetchDescriptor<FavoriteParkRecord>(
                sortBy: [SortDescriptor(\.sortOrder)]
            )
            let records = try context.fetch(descriptor)
            parks = records.map { $0.toPark() }
        } catch {
            parks = []
        }
    }

    private func maxSortOrder() throws -> Int {
        var descriptor = FetchDescriptor<FavoriteParkRecord>(
            sortBy: [SortDescriptor(\.sortOrder, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first?.sortOrder ?? -1
    }

    private func fetchRecord(parkCode: String) -> FavoriteParkRecord? {
        var descriptor = FetchDescriptor<FavoriteParkRecord>(
            predicate: #Predicate { $0.parkCode == parkCode }
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private func persistAfterChange(haptic: Bool) {
        try? context.save()
        reload()
        if haptic {
            ParkSkyHaptics.success()
        } else {
            ParkSkyHaptics.lightTap()
        }
        onParksDidChange?()
    }
}