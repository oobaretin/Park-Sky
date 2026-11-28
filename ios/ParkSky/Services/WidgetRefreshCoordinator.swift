import Foundation
import ParkSkyCore
import WidgetKit

@MainActor
enum WidgetRefreshCoordinator {
    private static var weekendLabel: String {
        let (sat, sun) = WeekendDates.upcomingWeekend()
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return "\(formatter.string(from: sat)) – \(formatter.string(from: sun))"
    }

    static func update(from scores: [ParkWeekendScores], isPro: Bool, parksEmpty: Bool) {
        let label = weekendLabel

        let snapshot: WeekendWidgetSnapshot
        if !isPro {
            snapshot = .locked(weekendLabel: label)
        } else if parksEmpty {
            snapshot = .noFavorites(weekendLabel: label, isProUnlocked: true)
        } else if let leader = scores.first {
            let dayFormatter = DateFormatter()
            dayFormatter.dateFormat = "EEE"
            let bestLabel: String? = leader.bestDay.map { day in
                "\(dayFormatter.string(from: day.date)) \(Int(day.score))"
            }
            snapshot = WeekendWidgetSnapshot(
                weekendLabel: label,
                isProUnlocked: true,
                hasFavorites: true,
                leaderParkName: leader.park.fullName,
                leaderParkCode: leader.park.parkCode,
                saturdayScore: leader.saturday?.score,
                sundayScore: leader.sunday?.score,
                bestDayShortLabel: bestLabel,
                bestScore: leader.bestDay?.score
            )
        } else {
            snapshot = WeekendWidgetSnapshot(
                weekendLabel: label,
                isProUnlocked: true,
                hasFavorites: true
            )
        }

        WeekendWidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: AppGroupConstants.nextTripWidgetKind)
    }

    static func sync(weekendService: WeekendComparisonService, parks: [Park], isPro: Bool) async {
        if !isPro {
            update(from: [], isPro: false, parksEmpty: parks.isEmpty)
            return
        }
        guard !parks.isEmpty else {
            update(from: [], isPro: true, parksEmpty: true)
            return
        }
        do {
            let scores = try await weekendService.compareWeekend(parks: parks)
            update(from: scores, isPro: true, parksEmpty: false)
        } catch {
            if let existing = WeekendWidgetSnapshotStore.load() {
                WeekendWidgetSnapshotStore.save(existing)
            }
            WidgetCenter.shared.reloadTimelines(ofKind: AppGroupConstants.nextTripWidgetKind)
        }
    }
}