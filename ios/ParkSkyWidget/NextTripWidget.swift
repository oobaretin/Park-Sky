import SwiftUI
import WidgetKit
import ParkSkyCore

struct NextTripWidget: Widget {
    static let kind = AppGroupConstants.nextTripWidgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: NextTripProvider()) { entry in
            NextTripWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.98, blue: 0.96),
                            Color(red: 0.96, green: 0.97, blue: 0.95)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Next trip")
        .description("Best favorite park for this weekend.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct NextTripEntry: TimelineEntry {
    let date: Date
    let snapshot: WeekendWidgetSnapshot?
}

struct NextTripProvider: TimelineProvider {
    func placeholder(in context: Context) -> NextTripEntry {
        NextTripEntry(
            date: .now,
            snapshot: WeekendWidgetSnapshot(
                weekendLabel: "This weekend",
                isProUnlocked: true,
                hasFavorites: true,
                leaderParkName: "Yosemite National Park",
                leaderParkCode: "yose",
                saturdayScore: 78,
                sundayScore: 82,
                bestDayShortLabel: "Sun 82",
                bestScore: 82
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (NextTripEntry) -> Void) {
        completion(NextTripEntry(date: .now, snapshot: WeekendWidgetSnapshotStore.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NextTripEntry>) -> Void) {
        let snapshot = WeekendWidgetSnapshotStore.load()
        let entry = NextTripEntry(date: .now, snapshot: snapshot)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

private enum WidgetPalette {
    static let accent = Color(red: 0.15, green: 0.52, blue: 0.38)

    static func scoreColor(_ score: Double) -> Color {
        if score >= 70 { return Color(red: 0.13, green: 0.59, blue: 0.38) }
        if score >= 45 { return Color(red: 0.85, green: 0.55, blue: 0.12) }
        return Color(red: 0.78, green: 0.22, blue: 0.24)
    }
}

struct NextTripWidgetView: View {
    let entry: NextTripEntry

    var body: some View {
        if let snapshot = entry.snapshot {
            content(snapshot)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                headerIcon
                Text("Open Park Sky to load your weekend pick.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    private var headerIcon: some View {
        Label("Park Sky", systemImage: "mountain.2.fill")
            .font(.caption.bold())
            .foregroundStyle(WidgetPalette.accent)
    }

    @ViewBuilder
    private func content(_ snapshot: WeekendWidgetSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                headerIcon
                Spacer()
                Text(snapshot.weekendLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            if !snapshot.isProUnlocked {
                Text("Park Sky Pro")
                    .font(.headline)
                Text("Upgrade for home screen weekend scores.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else if !snapshot.hasFavorites {
                Text("No favorites yet")
                    .font(.headline)
                Text("Save parks in the app.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else if let name = snapshot.leaderParkName {
                Text(shortName(name))
                    .font(.subheadline.bold())
                    .lineLimit(2)
                HStack(spacing: 12) {
                    scorePill("Sat", snapshot.saturdayScore)
                    scorePill("Sun", snapshot.sundayScore)
                }
                if let best = snapshot.bestDayShortLabel {
                    Text("Best: \(best)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(WidgetPalette.accent)
                }
            } else {
                Text("Loading scores…")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func shortName(_ name: String) -> String {
        name.replacingOccurrences(of: " National Park & Preserve", with: "")
            .replacingOccurrences(of: " National Park", with: "")
            .replacingOccurrences(of: " National Preserve", with: "")
    }

    private func scorePill(_ title: String, _ value: Double?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
            if let value {
                Text(String(format: "%.0f", value))
                    .font(.title3.monospacedDigit().bold())
                    .foregroundStyle(WidgetPalette.scoreColor(value))
            } else {
                Text("—")
                    .foregroundStyle(.tertiary)
            }
        }
    }
}