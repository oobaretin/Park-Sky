import Foundation
import SwiftData
import ParkSkyCore

@MainActor
final class AppModel: ObservableObject {
    @Published var favorites: FavoritesRepository
    @Published var subscriptionService: SubscriptionService
    @Published var hasCompletedOnboarding: Bool

    let npsClient: NPSClient
    let weatherClient: OpenMeteoClient
    let weekendService: WeekendComparisonService

    private let settings: UserSettingsService

    init(container: ModelContainer = AppContainer.shared) {
        let context = ModelContext(container)
        let apiKey = Secrets.npsAPIKey
        npsClient = NPSClient(apiKey: apiKey)
        weatherClient = OpenMeteoClient()
        weekendService = WeekendComparisonService(weatherClient: weatherClient)
        settings = UserSettingsService(context: context)
        favorites = FavoritesRepository(context: context)
        subscriptionService = SubscriptionService()
        hasCompletedOnboarding = settings.hasCompletedOnboarding
        favorites.onParksDidChange = { [weak self] in
            guard let self else { return }
            Task { await self.syncWidgetSnapshot() }
        }
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        settings.hasCompletedOnboarding = true
        Task { await syncWidgetSnapshot() }
    }

    var freeFavoriteLimit: Int { 3 }

    func canAddFavorite() -> Bool {
        subscriptionService.isPro || favorites.parks.count < freeFavoriteLimit
    }

    func syncWidgetSnapshot() async {
        await WidgetRefreshCoordinator.sync(
            weekendService: weekendService,
            parks: favorites.parks,
            isPro: subscriptionService.isPro
        )
    }

    func updateWidgetSnapshot(from scores: [ParkWeekendScores]) {
        WidgetRefreshCoordinator.update(
            from: scores,
            isPro: subscriptionService.isPro,
            parksEmpty: favorites.parks.isEmpty
        )
    }
}