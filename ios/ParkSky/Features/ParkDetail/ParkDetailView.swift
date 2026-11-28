import SwiftUI
import ParkSkyCore

struct ParkDetailView: View {
    @EnvironmentObject private var appModel: AppModel
    let park: Park

    @State private var forecast: [DailyForecast] = []
    @State private var alerts: [NPSAlert] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showPaywall = false
    @State private var aboutExpanded = false
    @State private var favoritePulse = false

    private var isFavorite: Bool { appModel.favorites.contains(park) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ParkSkySpacing.lg) {
                headerCard

                if let errorMessage {
                    VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(.red)
                        Button("Retry") { Task { await load() } }
                            .buttonStyle(.bordered)
                            .tint(ParkSkyColors.accent)
                    }
                    .parkSkyCard()
                }

                VStack(alignment: .leading, spacing: ParkSkySpacing.md) {
                    Text("7-day forecast")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)

                    if forecast.isEmpty && isLoading {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(.quaternary)
                                .frame(height: 88)
                                .redacted(reason: .placeholder)
                        }
                    } else {
                        ForEach(forecast) { day in
                            ForecastDayCard(day: day)
                        }
                    }
                }

                if !alerts.isEmpty {
                    VStack(alignment: .leading, spacing: ParkSkySpacing.md) {
                        Text("Park alerts")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .textCase(.uppercase)

                        ForEach(alerts) { alert in
                            VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                                Label(alert.title, systemImage: "exclamationmark.triangle.fill")
                                    .font(.headline)
                                    .foregroundStyle(ParkSkyColors.warning)
                                Text(alert.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .parkSkyCard()
                        }
                    }
                }

                VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                    DisclosureGroup("About this park", isExpanded: $aboutExpanded) {
                        Text(park.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, ParkSkySpacing.sm)
                        if let urlString = park.url, let url = URL(string: urlString) {
                            Link("View on NPS.gov", destination: url)
                                .font(.subheadline.weight(.medium))
                                .padding(.top, ParkSkySpacing.xs)
                        }
                    }
                    .parkSkyCard()
                }

                ScoreLegendView()
                    .parkSkyCard(padding: ParkSkySpacing.md)
            }
            .padding(ParkSkySpacing.lg)
            .padding(.bottom, ParkSkySpacing.xxl)
        }
        .parkSkyScreenBackground()
        .navigationTitle(park.fullName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    toggleFavorite()
                } label: {
                    FavoriteHeartIcon(isFavorite: isFavorite, size: .body)
                }
                .parkSkyMinTouchTarget()
                .contentShape(Rectangle())
                .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
                .accessibilityHint(isFavorite ? "Removes this park from your list" : "Saves this park for weekend compare")
                .parkSkySuccessPulse(trigger: $favoritePulse)
            }
            if isFavorite {
                ToolbarItem(placement: .secondaryAction) {
                    Button("Remove", role: .destructive) {
                        appModel.favorites.remove(park)
                    }
                    .font(.footnote)
                    .accessibilityLabel("Remove \(park.fullName) from favorites")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !isFavorite {
                ParkSkyPrimaryBottomBar {
                    toggleFavorite()
                } label: {
                    Label("Add to favorites", systemImage: "heart")
                        .font(.headline)
                }
            }
        }
        .task { await load() }
        .refreshable { await load() }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
            HStack {
                ParkCodeBadge(code: park.parkCode)
                Spacer()
                if isFavorite {
                    HStack(spacing: ParkSkySpacing.xs) {
                        FavoriteHeartIcon(isFavorite: true, size: .caption)
                        Text("Saved")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(ParkSkyColors.accent)
                }
            }
            if !park.states.isEmpty {
                Label(park.states, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .parkSkyCard()
    }

    private func toggleFavorite() {
        if isFavorite {
            appModel.favorites.remove(park)
        } else if appModel.canAddFavorite() {
            appModel.favorites.add(park)
            favoritePulse = true
        } else {
            showPaywall = true
        }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        errorMessage = nil
        do {
            async let wx = appModel.weatherClient.forecast(for: park, days: 7)
            if !Secrets.npsAPIKey.isEmpty {
                async let al = appModel.npsClient.alerts(parkCode: park.parkCode)
                forecast = try await wx
                alerts = try await al
            } else {
                forecast = try await wx
            }
        } catch {
            errorMessage = "Couldn't load weather for this park."
        }
    }
}