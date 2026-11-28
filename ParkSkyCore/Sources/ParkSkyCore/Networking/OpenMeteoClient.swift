import Foundation

public enum OpenMeteoError: Error, LocalizedError, Sendable {
    case invalidCoordinates
    case invalidURL
    case httpStatus(Int)
    case decoding(Error)

    public var errorDescription: String? {
        switch self {
        case .invalidCoordinates: return "Park coordinates are missing or invalid."
        case .invalidURL: return "Invalid Open-Meteo request URL."
        case .httpStatus(let code): return "Open-Meteo returned HTTP \(code)."
        case .decoding(let error): return "Failed to parse forecast: \(error.localizedDescription)"
        }
    }
}

/// Client for Open-Meteo Forecast API (no API key required).
/// Docs: https://open-meteo.com/en/docs
public final class OpenMeteoClient: Sendable {
    public static let baseURL = URL(string: "https://api.open-meteo.com/v1/forecast")!

    private let session: URLSession
    private let cache: ResponseCache
    private let limiter: RateLimiter
    private let scoringConfig: WeatherScoringConfig

    public init(
        session: URLSession = .shared,
        cache: ResponseCache = ResponseCache(defaultTTL: 1800),
        limiter: RateLimiter = OpenMeteoRateLimits.limiter,
        scoringConfig: WeatherScoringConfig = .default
    ) {
        self.session = session
        self.cache = cache
        self.limiter = limiter
        self.scoringConfig = scoringConfig
    }

    public func forecast(latitude: Double, longitude: Double, days: Int = 7) async throws -> [DailyForecast] {
        var components = URLComponents(url: Self.baseURL, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "daily", value: "weathercode,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,windspeed_10m_max"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: String(days))
        ]
        guard let url = components.url else { throw OpenMeteoError.invalidURL }

        let cacheKey = "meteo:\(latitude),\(longitude):\(days)"
        let data: Data
        if let cached = await cache.data(for: cacheKey) {
            data = cached
        } else {
            try await limiter.acquire()
            let (raw, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                let code = (response as? HTTPURLResponse)?.statusCode ?? -1
                throw OpenMeteoError.httpStatus(code)
            }
            await cache.set(raw, for: cacheKey, ttl: 1800)
            data = raw
        }

        let decoder = JSONDecoder()
        let parsed: OpenMeteoForecastResponse
        do {
            parsed = try decoder.decode(OpenMeteoForecastResponse.self, from: data)
        } catch {
            throw OpenMeteoError.decoding(error)
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)

        var result: [DailyForecast] = []
        let daily = parsed.daily
        for index in daily.time.indices {
            guard let date = formatter.date(from: daily.time[index]) else { continue }
            let prob = daily.precipitationProbabilityMax?[safe: index]
            let forecast = WeatherScoring.buildDailyForecast(
                date: date,
                weatherCode: daily.weathercode[index],
                temperatureMaxC: daily.temperature2mMax[index],
                temperatureMinC: daily.temperature2mMin[index],
                precipitationMM: daily.precipitationSum[index],
                precipitationProbability: prob,
                windSpeedMaxKmh: daily.windspeed10mMax[index],
                config: scoringConfig
            )
            result.append(forecast)
        }
        return result
    }

    public func forecast(for park: Park, days: Int = 7) async throws -> [DailyForecast] {
        guard let lat = park.lat, let lon = park.lon else {
            throw OpenMeteoError.invalidCoordinates
        }
        return try await forecast(latitude: lat, longitude: lon, days: days)
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}