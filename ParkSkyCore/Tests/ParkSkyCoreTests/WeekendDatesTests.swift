import XCTest
@testable import ParkSkyCore

final class WeekendDatesTests: XCTestCase {

    func testWednesdayYieldsUpcomingSaturday() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Denver")!
        let components = DateComponents(year: 2026, month: 3, day: 18) // Wednesday
        let wednesday = calendar.date(from: components)!
        let (saturday, sunday) = WeekendDates.upcomingWeekend(from: wednesday, calendar: calendar)
        XCTAssertEqual(calendar.component(.weekday, from: saturday), 7)
        XCTAssertEqual(calendar.component(.weekday, from: sunday), 1)
        XCTAssertEqual(calendar.component(.day, from: saturday), 21)
        XCTAssertEqual(calendar.component(.day, from: sunday), 22)
    }

    func testSaturdayYieldsSameWeekend() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Denver")!
        let saturdayRef = calendar.date(from: DateComponents(year: 2026, month: 3, day: 21))!
        let (saturday, _) = WeekendDates.upcomingWeekend(from: saturdayRef, calendar: calendar)
        XCTAssertTrue(calendar.isDate(saturday, inSameDayAs: saturdayRef))
    }
}