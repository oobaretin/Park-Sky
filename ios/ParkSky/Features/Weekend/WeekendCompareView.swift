import SwiftUI
import ParkSkyCore

struct WeekendCompareView: View {
    @EnvironmentObject private var appModel: AppModel
    @Binding var selectedTab: MainTab

    @State private var viewModel: WeekendViewModel?
    @State private var showSettings = false
    @State private var showCustomDates = false
    @Namespace private var parkZoom

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    content(viewModel)
                } else {
                    ProgressView()
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("This weekend")
            .toolbar { toolbarContent }
            .navigationDestination(for: Park.self) { park in
                ParkDetailView(park: park)
                    .parkZoomDestination(parkCode: park.parkCode, namespace: parkZoom)
            }
            .sheet(isPresented: $showSettings) {
                NavigationStack { SettingsView() }
            }
            .sheet(isPresented: $showCustomDates) {
                if let viewModel {
                    CustomDatesSheet { dayA, dayB in
                        await viewModel.compareCustom(dayA: dayA, dayB: dayB)
                    }
                }
            }
            .task {
                if viewModel == nil {
                    viewModel = WeekendViewModel(appModel: appModel)
                }
                await viewModel?.loadCachedThenRefresh()
            }
            .refreshable {
                await viewModel?.refresh()
            }
        }
    }

    @ViewBuilder
    private func content(_ viewModel: WeekendViewModel) -> some View {
        if viewModel.isEmptyFavorites {
            ContentUnavailableView {
                Label("Add parks to compare", systemImage: "heart")
            } description: {
                Text("Save at least one national park to see this weekend's scores.")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom) {
                ParkSkyPrimaryBottomBar {
                    selectedTab = .parks
                } label: {
                    Label("Find parks", systemImage: "leaf")
                        .font(.headline)
                }
            }
        } else if viewModel.showFullScreenLoader {
            WeekendLoadingPlaceholder()
        } else {
            weekendScroll(viewModel)
        }
    }

    private func weekendScroll(_ viewModel: WeekendViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ParkSkySpacing.xl) {
                Text(viewModel.weekendLabel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, ParkSkySpacing.lg)

                if let winner = viewModel.scores.first {
                    NavigationLink(value: winner.park) {
                        WeekendHeroCard(winner: winner, runnerUp: viewModel.scores.dropFirst().first)
                            .parkZoomSource(parkCode: winner.park.parkCode, namespace: parkZoom)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, ParkSkySpacing.lg)
                    .parkSkyStaggeredAppear(index: 0)
                    .id(viewModel.stageToken)
                }

                if let errorMessage = viewModel.errorMessage {
                    VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .font(.subheadline)
                        Button("Retry") {
                            Task { await viewModel.refresh() }
                        }
                        .buttonStyle(.bordered)
                    }
                    .parkSkyCard()
                    .padding(.horizontal, ParkSkySpacing.lg)
                }

                if viewModel.scores.count > 1 {
                    VStack(alignment: .leading, spacing: ParkSkySpacing.md) {
                        Text("Other parks")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .textCase(.uppercase)
                            .padding(.horizontal, ParkSkySpacing.lg)
                            .parkSkyStaggeredAppear(index: 1)

                        ForEach(Array(viewModel.scores.enumerated()), id: \.element.id) { index, item in
                            if index > 0 {
                                NavigationLink(value: item.park) {
                                    WeekendScoreRow(item: item, rank: index + 1)
                                        .parkZoomSource(parkCode: item.park.parkCode, namespace: parkZoom)
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, ParkSkySpacing.lg)
                                .parkSkyStaggeredAppear(index: index)
                                .id("\(viewModel.stageToken.uuidString)-\(item.id)")
                            }
                        }
                    }
                    .parkSkyStagedFocus(active: true)
                }

                ScoreLegendView(
                    maskedReveal: true,
                    revealDelay: ParkSkyMotion.maxStagger + 0.15
                )
                    .parkSkyCard(padding: ParkSkySpacing.md)
                    .padding(.horizontal, ParkSkySpacing.lg)
                    .parkSkyStagedFocus(active: viewModel.scores.count > 1)
                    .id("legend-\(viewModel.stageToken.uuidString)")

                if let lastUpdated = viewModel.lastUpdated {
                    HStack {
                        Image(systemName: "clock")
                        Text("Updated \(lastUpdated, style: .relative) ago")
                    }
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, ParkSkySpacing.xl)
                }
            }
            .padding(.top, ParkSkySpacing.sm)
        }
        .overlay(alignment: .top) {
            if viewModel.isLoading && !viewModel.scores.isEmpty {
                ProgressView()
                    .padding(ParkSkySpacing.sm)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, ParkSkySpacing.sm)
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            if appModel.subscriptionService.isPro {
                Button("Dates") { showCustomDates = true }
            }
            Button {
                Task { await viewModel?.refresh() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .contentTransition(.symbolEffect(.replace))
            }
            .accessibilityLabel("Refresh weekend scores")
            .disabled(viewModel?.isLoading == true)
        }
        ToolbarItem(placement: .topBarLeading) {
            Button { showSettings = true } label: {
                Image(systemName: "gearshape")
            }
            .accessibilityLabel("Settings")
        }
    }
}