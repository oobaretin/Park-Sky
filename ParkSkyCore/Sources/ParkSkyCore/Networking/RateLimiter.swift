import Foundation

/// Simple token-bucket style limiter for API calls (thread-safe via actor).
public actor RateLimiter {
    private let maxRequests: Int
    private let window: TimeInterval
    private var timestamps: [Date] = []

    public init(maxRequests: Int, per window: TimeInterval) {
        self.maxRequests = maxRequests
        self.window = window
    }

    public func acquire() async throws {
        let now = Date()
        timestamps.removeAll { now.timeIntervalSince($0) > window }
        if timestamps.count >= maxRequests {
            if let oldest = timestamps.first {
                let wait = window - now.timeIntervalSince(oldest)
                if wait > 0 {
                    try await Task.sleep(nanoseconds: UInt64(wait * 1_000_000_000))
                }
            }
            timestamps.removeAll { Date().timeIntervalSince($0) > window }
        }
        timestamps.append(Date())
    }
}

public enum NPSRateLimits {
    /// Documented NPS developer API: ~1,000 requests/hour per API key (verify in NPS portal).
    public static let requestsPerHour = 1000
    public static let limiter = RateLimiter(maxRequests: 900, per: 3600)
}

public enum OpenMeteoRateLimits {
    /// Open-Meteo free tier: fair use; we throttle client-side conservatively.
    public static let limiter = RateLimiter(maxRequests: 60, per: 60)
}