import Foundation

public enum WeekendDates {
    /// Returns the upcoming Saturday and Sunday in the given calendar (default: current locale).
    public static func upcomingWeekend(from reference: Date = .now, calendar: Calendar = .current) -> (saturday: Date, sunday: Date) {
        let startOfDay = calendar.startOfDay(for: reference)
        let weekday = calendar.component(.weekday, from: startOfDay)

        let daysUntilSaturday: Int = {
            if weekday == 7 { return 0 }
            if weekday == 1 { return 6 }
            return 7 - weekday
        }()

        guard let saturday = calendar.date(byAdding: .day, value: daysUntilSaturday, to: startOfDay),
              let sunday = calendar.date(byAdding: .day, value: 1, to: saturday) else {
            return (startOfDay, startOfDay)
        }
        return (saturday, sunday)
    }

    public static func isSameDay(_ a: Date, _ b: Date, calendar: Calendar = .current) -> Bool {
        calendar.isDate(a, inSameDayAs: b)
    }
}