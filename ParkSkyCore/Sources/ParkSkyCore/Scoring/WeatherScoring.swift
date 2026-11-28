import Foundation

/// Tunable weights for visit-day scoring (0–100, higher is better).
public struct WeatherScoringConfig: Sendable {
    public var idealTempMinC: Double
    public var idealTempMaxC: Double
    public var precipPenaltyPerMM: Double
    public var precipProbPenaltyPerPercent: Double
    public var windPenaltyPerKmh: Double
    public var severeWeatherCodes: Set<Int>

    public static let `default` = WeatherScoringConfig(
        idealTempMinC: 10,
        idealTempMaxC: 28,
        precipPenaltyPerMM: 4.0,
        precipProbPenaltyPerPercent: 0.35,
        windPenaltyPerKmh: 0.25,
        severeWeatherCodes: [45, 48, 51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 71, 73, 75, 77, 80, 81, 82, 85, 86, 95, 96, 99]
    )

    public init(
        idealTempMinC: Double,
        idealTempMaxC: Double,
        precipPenaltyPerMM: Double,
        precipProbPenaltyPerPercent: Double,
        windPenaltyPerKmh: Double,
        severeWeatherCodes: Set<Int>
    ) {
        self.idealTempMinC = idealTempMinC
        self.idealTempMaxC = idealTempMaxC
        self.precipPenaltyPerMM = precipPenaltyPerMM
        self.precipProbPenaltyPerPercent = precipProbPenaltyPerPercent
        self.windPenaltyPerKmh = windPenaltyPerKmh
        self.severeWeatherCodes = severeWeatherCodes
    }
}

public enum WeatherScoring {
    /// Score a single day: comfortable temperature, lower precip/wind = higher score.
    public static func score(
        temperatureMaxC: Double,
        precipitationMM: Double,
        precipitationProbability: Int?,
        windSpeedMaxKmh: Double,
        weatherCode: Int,
        config: WeatherScoringConfig = .default
    ) -> Double {
        var value = 100.0

        let midpoint = (config.idealTempMinC + config.idealTempMaxC) / 2
        let halfRange = max((config.idealTempMaxC - config.idealTempMinC) / 2, 1)
        let tempDeviation = abs(temperatureMaxC - midpoint) / halfRange
        value -= min(tempDeviation * 25, 40)

        value -= min(precipitationMM * config.precipPenaltyPerMM, 50)
        if let prob = precipitationProbability {
            value -= min(Double(prob) * config.precipProbPenaltyPerPercent, 25)
        }

        value -= min(windSpeedMaxKmh * config.windPenaltyPerKmh, 15)

        if config.severeWeatherCodes.contains(weatherCode) {
            value -= 20
        }

        return max(0, min(100, value))
    }

    public static func buildDailyForecast(
        date: Date,
        weatherCode: Int,
        temperatureMaxC: Double,
        temperatureMinC: Double,
        precipitationMM: Double,
        precipitationProbability: Int?,
        windSpeedMaxKmh: Double,
        config: WeatherScoringConfig = .default
    ) -> DailyForecast {
        let score = score(
            temperatureMaxC: temperatureMaxC,
            precipitationMM: precipitationMM,
            precipitationProbability: precipitationProbability,
            windSpeedMaxKmh: windSpeedMaxKmh,
            weatherCode: weatherCode,
            config: config
        )
        return DailyForecast(
            date: date,
            weatherCode: weatherCode,
            temperatureMaxC: temperatureMaxC,
            temperatureMinC: temperatureMinC,
            precipitationMM: precipitationMM,
            precipitationProbability: precipitationProbability,
            windSpeedMaxKmh: windSpeedMaxKmh,
            score: score
        )
    }
}