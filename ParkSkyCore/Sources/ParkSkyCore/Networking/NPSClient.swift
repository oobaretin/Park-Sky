import Foundation

public enum NPSError: Error, LocalizedError, Sendable {
    case missingAPIKey
    case invalidURL
    case httpStatus(Int)
    case decoding(Error)

    public var errorDescription: String? {
        switch self {
        case .missingAPIKey: return "NPS API key is not configured."
        case .invalidURL: return "Invalid NPS request URL."
        case .httpStatus(let code): return "NPS API returned HTTP \(code)."
        case .decoding(let error): return "Failed to parse NPS response: \(error.localizedDescription)"
        }
    }
}

/// Client for U.S. National Park Service API v1.
/// Docs: https://www.nps.gov/subjects/developer/api-documentation.htm
public final class NPSClient: Sendable {
    public static let baseURL = URL(string: "https://developer.nps.gov/api/v1")!

    private let apiKey: String
    private let session: URLSession
    private let cache: ResponseCache
    private let limiter: RateLimiter

    public init(
        apiKey: String,
        session: URLSession = .shared,
        cache: ResponseCache = ResponseCache(defaultTTL: 3600),
        limiter: RateLimiter = NPSRateLimits.limiter
    ) {
        self.apiKey = apiKey
        self.session = session
        self.cache = cache
        self.limiter = limiter
    }

    /// `GET /parks` — search by query, optional state filter.
    public func searchParks(query: String, limit: Int = 25) async throws -> [Park] {
        var components = URLComponents(url: Self.baseURL.appendingPathComponent("parks"), resolvingAgainstBaseURL: false)!
        var items = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "api_key", value: apiKey)
        ]
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            items.append(URLQueryItem(name: "q", value: trimmed))
        }
        components.queryItems = items
        guard let url = components.url else { throw NPSError.invalidURL }

        let data = try await fetchCached(url: url, cacheKey: "parks:\(trimmed):\(limit)")
        do {
            let response = try JSONDecoder().decode(NPSParksResponse.self, from: data)
            return response.data
        } catch {
            throw NPSError.decoding(error)
        }
    }

    /// `GET /parks?parkCode=xxx`
    public func park(parkCode: String) async throws -> Park? {
        var components = URLComponents(url: Self.baseURL.appendingPathComponent("parks"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "parkCode", value: parkCode),
            URLQueryItem(name: "limit", value: "1"),
            URLQueryItem(name: "api_key", value: apiKey)
        ]
        guard let url = components.url else { throw NPSError.invalidURL }
        let data = try await fetchCached(url: url, cacheKey: "park:\(parkCode)")
        let response = try JSONDecoder().decode(NPSParksResponse.self, from: data)
        return response.data.first
    }

    /// `GET /alerts?parkCode=xxx`
    public func alerts(parkCode: String) async throws -> [NPSAlert] {
        var components = URLComponents(url: Self.baseURL.appendingPathComponent("alerts"), resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "parkCode", value: parkCode),
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "api_key", value: apiKey)
        ]
        guard let url = components.url else { throw NPSError.invalidURL }
        let data = try await fetchCached(url: url, cacheKey: "alerts:\(parkCode)", ttl: 1800)
        let response = try JSONDecoder().decode(NPSAlertsResponse.self, from: data)
        return response.data
    }

    private func fetchCached(url: URL, cacheKey: String, ttl: TimeInterval? = nil) async throws -> Data {
        if let cached = await cache.data(for: cacheKey) {
            return cached
        }
        try await limiter.acquire()
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw NPSError.httpStatus(-1)
        }
        guard (200...299).contains(http.statusCode) else {
            throw NPSError.httpStatus(http.statusCode)
        }
        await cache.set(data, for: cacheKey, ttl: ttl)
        return data
    }
}