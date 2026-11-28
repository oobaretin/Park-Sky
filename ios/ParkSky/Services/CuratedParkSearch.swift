import Foundation
import ParkSkyCore

enum CuratedParkSearch {
    static func match(query: String) -> [Park] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return [] }
        return CuratedParks.starters.filter { park in
            park.fullName.lowercased().contains(trimmed)
                || park.parkCode.lowercased().contains(trimmed)
                || park.states.lowercased().contains(trimmed)
        }
    }
}