import SwiftUI
import ParkSkyCore

struct OnboardingView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var step = 0
    @State private var selected: Set<String> = []

    var body: some View {
        Group {
            if step == 0 {
                welcomeStep
            } else {
                pickParksStep
            }
        }
        .padding(.horizontal, ParkSkySpacing.lg)
        .padding(.top, ParkSkySpacing.lg)
        .parkSkyScreenBackground()
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    private var welcomeStep: some View {
        VStack(spacing: ParkSkySpacing.lg) {
            Spacer()
            ParkSkyBrandHeader(markSize: 80)
                .padding(.bottom, ParkSkySpacing.sm)
            Text("Pick the best park\nfor this weekend")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text("We compare Sat & Sun weather across the parks you care about.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer(minLength: ParkSkySpacing.xxl)
        }
        .safeAreaInset(edge: .bottom) {
            ParkSkyPrimaryBottomBar {
                step = 1
            } label: {
                Text("Choose my parks")
                    .font(.headline)
            }
        }
    }

    private var pickParksStep: some View {
        VStack(alignment: .leading, spacing: ParkSkySpacing.md) {
            Text("Select a few favorites")
                .font(.title2.bold())
            Text("Start with popular parks—you can search for more later.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ScrollView {
                LazyVStack(spacing: ParkSkySpacing.sm) {
                    ForEach(CuratedParks.starters) { park in
                        let isOn = selected.contains(park.parkCode)
                        Button {
                            if isOn {
                                selected.remove(park.parkCode)
                                ParkSkyHaptics.lightTap()
                            } else if selected.count < appModel.freeFavoriteLimit || appModel.subscriptionService.isPro {
                                selected.insert(park.parkCode)
                                ParkSkyHaptics.lightTap()
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(park.fullName).font(.headline)
                                    Text(park.states).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                    .contentTransition(.symbolEffect(.replace))
                                    .symbolEffect(.bounce, value: isOn)
                                    .foregroundStyle(isOn ? ParkSkyColors.accent : .secondary)
                            }
                            .padding(ParkSkySpacing.md)
                            .frame(minHeight: ParkSkyTouchTarget.minimum)
                            .background(
                                isOn ? ParkSkyColors.accent.opacity(0.08) : Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(isOn ? ParkSkyColors.accent.opacity(0.25) : ParkSkyColors.cardStroke, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: ParkSkySpacing.sm) {
                ParkSkyPrimaryBottomBar(disabled: selected.isEmpty) {
                    finishOnboarding()
                } label: {
                    Text("See weekend scores")
                        .font(.headline)
                }

                Button("Skip for now") {
                    appModel.completeOnboarding()
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .parkSkyMinTouchTarget()
            }
            .padding(.bottom, ParkSkySpacing.sm)
            .background(.bar)
        }
    }

    private func finishOnboarding() {
        for park in CuratedParks.starters where selected.contains(park.parkCode) {
            if !appModel.favorites.contains(park) {
                appModel.favorites.add(park)
            }
        }
        ParkSkyHaptics.success()
        appModel.completeOnboarding()
    }
}