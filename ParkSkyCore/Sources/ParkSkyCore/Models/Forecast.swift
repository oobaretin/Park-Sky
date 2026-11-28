import Foundation

public struct DailyForecast: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let date: Date
    public let weatherCode: Int
    public let temperatureMaxC: Double
    public let temperatureMinC: Double
    public let precipitationMM: Double
    public let precipitationProbability: Int?
    public let windSpeedMaxKmh: Double
    public let score: Double

    public init(
        date: Date,
        weatherCode: Int,
        temperatureMaxC: Double,
        temperatureMinC: Double,
        precipitationMM: Double,
        precipitationProbability: Int?,
        windSpeedMaxKmh: Double,
        score: Double
    ) {
        self.id = ISO8601DateFormatter().string(from: date)
        self.date = date
        self.weatherCode = weatherCode
        self.temperatureMaxC = temperatureMaxC
        self.temperatureMinC = temperatureMinC
        self.precipitationMM = precipitationMM
        self.precipitationProbability = precipitationProbability
        self.windSpeedMaxKmh = windSpeedMaxKmh
        self.score = score
    }
}

public struct OpenMeteoDailyResponse: Codable, Sendable {
    public let daily: OpenMeteoDaily
}

public struct OpenMeteoDaily: Codable, Sendable {
    public let time: [String]
    public let weathercode: [Int]
    public let temperature2mMax: [Double]
    public let temperature2mMin: [Double]
    public let precipitationSum: [Double]
    public let precipitationProbabilityMax: [Int]?
    public let windspeed10mMax: [Double]

    enum CodingKeys: String, CodingKey {
        case time
        case weathercode
        case temperature2mMax = "temperature_2m_max"
        case temperature2mMin = "temperature_2m_min"
        case precipitationSum = "precipitation_sum"
        case precipitationProbabilityMax = "precipitation_probability_max"
        case windspeed10mMax = "windspeed_10m_max"
    }
}

public struct OpenMeteoForecastResponse: Codable, Sendable {
    public let daily: OpenMeteoDaily
}