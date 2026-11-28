import XCTest
@testable import ParkSky
import ParkSkyCore

@MainActor
final class ParkSkyAccessibilityTests: XCTestCase {
    func testDayScoreLabelIncludesQuality() {
        let day = DayScore(
            date: .now,
            score: 72,
            forecast: nil
        )
        let label = ParkSkyAccessibility.dayScoreLabel(dayName: "Saturday", day: day)
        XCTAssertTrue(label.contains("Saturday"))
        XCTAssertTrue(label.contains("72"))
        XCTAssertTrue(label.contains("Great"))
    }

    func testDayScoreLabelWhenMissing() {
        let label = ParkSkyAccessibility.dayScoreLabel(dayName: "Sunday", day: nil)
        XCTAssertEqual(label, "Sunday, no score")
    }
}