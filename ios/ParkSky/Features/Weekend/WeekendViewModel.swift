import Foundation
import Observation
import ParkSkyCore

@MainActor
@Observable
final class WeekendViewModel {
    private(set) var scores: [ParkWeekendScores] = []
    private(set) var lastUpdated: Date?
    private(set) var isLoading = false
    private(set) var stageToken = UUID()
    var errorMessage: String?

    var weekendLabel: String {
        let (sat, sun) = WeekendDates.upcomingWeekend()
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return "\(formatter.string(from: sat)) – \(formatter.string(from: sun))"
    }

    var isEmptyFavorites: Bool { appModel.favorites.parks.isEmpty }

    var showFullScreenLoader: Bool { isLoading && scores.isEmpty }

    private let appModel: AppModel

    init(appModel: AppModel) {
        self.appModel = appModel
    }

    func loadCachedThenRefresh() async {
        if let cache = WeekendScoresCache.load() {
            scores = cache.scores
            lastUpdated = cache.updatedAt
            stageToken = UUID()
        }
        await refresh()
    }

    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let fresh = try await appModel.weekendService.compareWeekend(
                parks: appModel.favorites.parks
            )
            scores = fresh
            lastUpdated = .now
            stageToken = UUID()
            WeekendScoresCache.save(scores: fresh)
            appModel.updateWidgetSnapshot(from: fresh)
            errorMessage = nil
        } catch {
            if scores.isEmpty {
                errorMessage = "Couldn't load forecasts. Pull to refresh or try again."
            }
        }
    }

    func compareCustom(dayA: Date, dayB: Date) async {
        isLoading = true
        defer { isLoading = false }
        do {
            scores = try await appModel.weekendService.compare(
                parks: appModel.favorites.parks,
                dayA: dayA,
                dayB: dayB
            )
            lastUpdated = .now
            stageToken = UUID()
            errorMessage = nil
        } catch {
            errorMessage = "Couldn't compare those dates."
        }
    }
}