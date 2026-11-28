import SwiftUI

enum MainTab: Hashable {
    case weekend
    case parks
}

struct MainTabView: View {
    @State private var selectedTab: MainTab = .weekend

    var body: some View {
        TabView(selection: $selectedTab) {
            WeekendCompareView(selectedTab: $selectedTab)
                .tabItem { Label("Weekend", systemImage: "sun.max.fill") }
                .tag(MainTab.weekend)
            ParksView()
                .tabItem { Label("Parks", systemImage: "leaf.fill") }
                .tag(MainTab.parks)
        }
        .tint(ParkSkyColors.accent)
    }
}