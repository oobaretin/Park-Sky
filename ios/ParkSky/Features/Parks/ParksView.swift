import SwiftUI
import ParkSkyCore

struct ParksView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var viewModel: ParksViewModel?
    @State private var showPaywall = false
    @State private var showSettings = false
    @Namespace private var parkZoom

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    parksList(viewModel)
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Parks")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .navigationDestination(for: Park.self) { park in
                ParkDetailView(park: park)
                    .parkZoomDestination(parkCode: park.parkCode, namespace: parkZoom)
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
            .sheet(isPresented: $showSettings) {
                NavigationStack { SettingsView() }
            }
            .task {
                if viewModel == nil {
                    viewModel = ParksViewModel(appModel: appModel)
                }
            }
        }
    }

    @ViewBuilder
    private func parksList(_ viewModel: ParksViewModel) -> some View {
        List {
            if let message = viewModel.errorMessage {
                Section {
                    VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(.red)
                        Button("Try again") {
                            Task { await viewModel.retrySearch() }
                        }
                        .buttonStyle(.bordered)
                        .tint(ParkSkyColors.accent)
                    }
                }
            }

            if viewModel.hasFavorites {
                Section {
                    if !appModel.subscriptionService.isPro {
                        HStack(spacing: ParkSkySpacing.md) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Free plan")
                                    .font(.caption.weight(.semibold))
                                Text("\(appModel.favorites.parks.count) of \(appModel.freeFavoriteLimit) parks saved")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Upgrade") { showPaywall = true }
                                .buttonStyle(.borderedProminent)
                                .tint(ParkSkyColors.accent)
                                .controlSize(.small)
                        }
                    }
                    ForEach(appModel.favorites.parks) { park in
                        NavigationLink(value: park) {
                            ParkRowView(park: park, isFavorite: true)
                                .parkZoomSource(parkCode: park.parkCode, namespace: parkZoom)
                        }
                    }
                    .onDelete { appModel.favorites.remove(atOffsets: $0) }
                } header: {
                    Text("Your parks")
                }
            } else {
                Section {
                    ContentUnavailableView {
                        Label("No saved parks", systemImage: "leaf")
                    } description: {
                        Text("Search below or tap a quick pick to add your first park.")
                    }
                    .listRowBackground(Color.clear)
                }
            }

            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: ParkSkySpacing.sm) {
                        ForEach(CuratedParks.starters) { park in
                            Button(park.parkCode.uppercased()) {
                                viewModel.applyStarter(park)
                            }
                            .buttonStyle(.bordered)
                            .tint(ParkSkyColors.accent)
                            .controlSize(.small)
                            .parkSkyMinTouchTarget()
                        }
                    }
                    .padding(.vertical, ParkSkySpacing.xs)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 0))

                if viewModel.results.isEmpty && viewModel.query.isEmpty {
                    Text("Search by name or tap a park code above.")
                        .font(.footnote)
                        .foregroundStyle(ParkSkyColors.secondaryText)
                }

                ForEach(viewModel.results) { park in
                    NavigationLink(value: park) {
                        ParkRowView(park: park, isFavorite: appModel.favorites.contains(park))
                            .parkZoomSource(parkCode: park.parkCode, namespace: parkZoom)
                    }
                    .swipeActions(edge: .trailing) {
                        if appModel.favorites.contains(park) {
                            Button("Remove", role: .destructive) {
                                appModel.favorites.remove(park)
                            }
                        } else {
                            Button("Save") {
                                if !viewModel.toggleFavorite(park) {
                                    showPaywall = true
                                }
                            }
                            .tint(ParkSkyColors.accent)
                        }
                    }
                }
            } header: {
                Text("Search")
            }
        }
        .listStyle(.insetGrouped)
        .overlay {
            if viewModel.showSearchProgress {
                ProgressView("Searching…")
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityLabel("Searching parks")
            }
        }
        .searchable(text: Bindable(viewModel).query, prompt: "Search national parks")
        .onSubmit(of: .search) { Task { await viewModel.searchFromSubmit() } }
        .safeAreaInset(edge: .bottom) {
            if !viewModel.hasFavorites {
                ParkSkyPrimaryBottomBar {
                    Task { await viewModel.searchPopularStarter() }
                } label: {
                    Label("Search popular parks", systemImage: "magnifyingglass")
                        .font(.headline)
                }
            }
        }
    }
}