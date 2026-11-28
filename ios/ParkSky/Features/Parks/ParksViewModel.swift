import Foundation
import Observation
import ParkSkyCore

@MainActor
@Observable
final class ParksViewModel {
    var query = ""
    private(set) var results: [Park] = []
    private(set) var isSearching = false
    var errorMessage: String?

    var showSearchProgress: Bool { isSearching && results.isEmpty && !query.isEmpty }
    var hasFavorites: Bool { !appModel.favorites.parks.isEmpty }

    private let appModel: AppModel

    init(appModel: AppModel) {
        self.appModel = appModel
    }

    func applyStarter(_ park: Park) {
        query = park.fullName
        results = [park]
        errorMessage = nil
    }

    func searchPopularStarter() async {
        let name = CuratedParks.starters.first?.fullName ?? "Yosemite"
        query = name
        await search(term: name)
    }

    @discardableResult
    func toggleFavorite(_ park: Park) -> Bool {
        guard appModel.canAddFavorite() else { return false }
        appModel.favorites.add(park)
        return true
    }

    func searchFromSubmit() async {
        await search(term: query)
    }

    func retrySearch() async {
        errorMessage = nil
        await search(term: query)
    }

    func search(term: String) async {
        let trimmed = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if Secrets.npsAPIKey.isEmpty {
            results = CuratedParkSearch.match(query: trimmed)
            if results.isEmpty {
                errorMessage = """
                Full park search needs an NPS API key. Copy Secrets.plist.example to Secrets.plist, add your key, and add the file to the ParkSky target.
                """
            } else {
                errorMessage = nil
            }
            return
        }

        isSearching = true
        errorMessage = nil
        defer { isSearching = false }
        do {
            results = try await appModel.npsClient.searchParks(query: trimmed)
            if results.isEmpty {
                let local = CuratedParkSearch.match(query: trimmed)
                if !local.isEmpty {
                    results = local
                } else {
                    errorMessage = "No parks matched \"\(trimmed)\". Try Yosemite or Zion."
                }
            }
        } catch {
            let local = CuratedParkSearch.match(query: trimmed)
            if !local.isEmpty {
                results = local
            } else {
                errorMessage = "Couldn't load parks. Check your connection and try again."
            }
        }
    }
}