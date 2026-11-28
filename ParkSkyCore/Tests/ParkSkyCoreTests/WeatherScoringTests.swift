import XCTest
@testable import ParkSkyCore

final class WeatherScoringTests: XCTestCase {

    func testPerfectDayScoresHigh() {
        let score = WeatherScoring.score(
            temperatureMaxC: 20,
            precipitationMM: 0,
            precipitationProbability: 0,
            windSpeedMaxKmh: 10,
            weatherCode: 0
        )
        XCTAssertGreaterThan(score, 85)
        XCTAssertLessThanOrEqual(score, 100)
    }

    func testHeavyRainScoresLowerThanDry() {
        let dry = WeatherScoring.score(
            temperatureMaxC: 20,
            precipitationMM: 0,
            precipitationProbability: 5,
            windSpeedMaxKmh: 15,
            weatherCode: 1
        )
        let wet = WeatherScoring.score(
            temperatureMaxC: 20,
            precipitationMM: 25,
            precipitationProbability: 90,
            windSpeedMaxKmh: 15,
            weatherCode: 65
        )
        XCTAssertGreaterThan(dry, wet)
        XCTAssertLessThan(wet, 50)
    }

    func testExtremeHeatReducesScore() {
        let mild = WeatherScoring.score(
            temperatureMaxC: 18,
            precipitationMM: 0,
            precipitationProbability: nil,
            windSpeedMaxKmh: 10,
            weatherCode: 0
        )
        let hot = WeatherScoring.score(
            temperatureMaxC: 40,
            precipitationMM: 0,
            precipitationProbability: nil,
            windSpeedMaxKmh: 10,
            weatherCode: 0
        )
        XCTAssertGreaterThan(mild, hot)
    }

    func testCustomConfigAffectsPrecipPenalty() {
        var strict = WeatherScoringConfig.default
        strict.precipPenaltyPerMM = 10
        let score = WeatherScoring.score(
            temperatureMaxC: 20,
            precipitationMM: 5,
            precipitationProbability: nil,
            windSpeedMaxKmh: 10,
            weatherCode: 0,
            config: strict
        )
        let lenient = WeatherScoring.score(
            temperatureMaxC: 20,
            precipitationMM: 5,
            precipitationProbability: nil,
            windSpeedMaxKmh: 10,
            weatherCode: 0,
            config: .default
        )
        XCTAssertLessThan(score, lenient)
    }

    func testScoreClampedToZeroOneHundred() {
        let awful = WeatherScoring.score(
            temperatureMaxC: 50,
            precipitationMM: 100,
            precipitationProbability: 100,
            windSpeedMaxKmh: 80,
            weatherCode: 99
        )
        XCTAssertGreaterThanOrEqual(awful, 0)
        XCTAssertLessThanOrEqual(awful, 100)
    }
}