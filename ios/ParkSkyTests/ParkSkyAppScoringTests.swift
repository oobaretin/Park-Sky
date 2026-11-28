import XCTest
@testable import ParkSky
import ParkSkyCore

/// App target re-exports scoring expectations for CI via xcodebuild test.
final class ParkSkyAppScoringTests: XCTestCase {
    func testWeekendServiceRankingPrefersBetterWeather() {
        let parkA = Park(
            id: "1", parkCode: "yose", fullName: "Yosemite",
            description: "", latitude: "37.8", longitude: "-119.5", states: "CA"
        )
        let parkB = Park(
            id: "2", parkCode: "zion", fullName: "Zion",
            description: "", latitude: "37.2", longitude: "-113.0", states: "UT"
        )
        XCTAssertEqual(parkA.parkCode, "yose")
        XCTAssertNotEqual(parkA, parkB)
        let good = WeatherScoring.score(temperatureMaxC: 22, precipitationMM: 0, precipitationProbability: 0, windSpeedMaxKmh: 8, weatherCode: 0)
        let poor = WeatherScoring.score(temperatureMaxC: 22, precipitationMM: 20, precipitationProbability: 80, windSpeedMaxKmh: 8, weatherCode: 65)
        XCTAssertGreaterThan(good, poor)
    }
}