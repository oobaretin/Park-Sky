import SwiftData
import SwiftUI

@main
struct ParkSkyApp: App {
    @StateObject private var appModel = AppModel(container: AppContainer.shared)

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appModel)
                .task {
                    await appModel.subscriptionService.refreshEntitlements()
                    await appModel.syncWidgetSnapshot()
                }
        }
        .modelContainer(AppContainer.shared)
    }
}