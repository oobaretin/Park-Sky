import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appModel: AppModel

    var body: some View {
        Group {
            if appModel.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .tint(ParkSkyColors.accent)
        .onChange(of: appModel.subscriptionService.isPro) { _, _ in
            Task { await appModel.syncWidgetSnapshot() }
        }
    }
}