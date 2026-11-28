import SwiftUI
import ParkSkyCore

struct ParksView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var query = ""
    @State private var results: [Park] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var showPaywall = false
    @State private var showSettings = false
    @Namespace private var parkZoom

    var body: some View {
        NavigationStack {
            List {
                if let message = errorMessage {
                    Section {
                        VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                            Text(message)
                                .font(.subheadline)
                                .foregroundStyle(.red)
                            Button("Try again") {
                                errorMessage = nil
                                Task { await search() }
                            }
                            .buttonStyle(.bordered)
                            .tint(ParkSkyColors.accent)
                        }
                    }
                }

                if !appModel.favorites.parks.isEmpty {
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
                                    query = park.fullName
                                    results = [park]
                                    errorMessage = nil
                                }
                                .buttonStyle(.bordered)
                                .tint(ParkSkyColors.accent)
                                .controlSize(.small)
                            }
                        }
                        .padding(.vertical, ParkSkySpacing.xs)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 0))

                    if results.isEmpty && query.isEmpty {
                        Text("Search by name or tap a park code above.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    ForEach(results) { park in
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
                                Button("Save") { toggleFavorite(park) }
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
                if isSearching && results.isEmpty {
                    ProgressView("Searching…")
                        .padding()
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .navigationTitle("Parks")
            .searchable(text: $query, prompt: "Search national parks")
            .onSubmit(of: .search) { Task { await search() } }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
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
            .safeAreaInset(edge: .bottom) {
                if appModel.favorites.parks.isEmpty {
                    ParkSkyPrimaryBottomBar {
                        query = CuratedParks.starters.first?.fullName ?? "Yosemite"
                        Task { await search() }
                    } label: {
                        Label("Search popular parks", systemImage: "magnifyingglass")
                            .font(.headline)
                    }
                }
            }
        }
    }

    private func toggleFavorite(_ park: Park) {
        guard appModel.canAddFavorite() else {
            showPaywall = true
            return
        }
        appModel.favorites.add(park)
    }

    private func search() async {
        await search(term: query)
    }

    private func search(term: String) async {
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