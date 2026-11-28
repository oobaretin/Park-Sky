import Foundation

/// Plain-language explanation for a visit score (shown in UI).
public enum VisitDaySummary {
    public static func headline(score: Double, weatherCode: Int) -> String {
        let condition = WeatherCodeDescription.label(for: weatherCode).lowercased()
        let quality = ParkSkyScoreLabel.short(for: score)
        return "\(quality) day — \(condition)"
    }

    public static func detail(forecast: DailyForecast) -> String {
        var parts: [String] = []
        let highF = Int((forecast.temperatureMaxC * 9 / 5) + 32)
        parts.append("High near \(highF)°F")
        if forecast.precipitationMM > 0.5 {
            parts.append(String(format: "%.0f mm rain expected", forecast.precipitationMM))
        } else if let prob = forecast.precipitationProbability, prob > 30 {
            parts.append("\(prob)% chance of rain")
        } else {
            parts.append("little precipitation")
        }
        if forecast.windSpeedMaxKmh > 35 {
            parts.append("windy")
        }
        return parts.joined(separator: " · ")
    }
}

public enum ParkSkyScoreLabel {
    public static func short(for score: Double) -> String {
        if score >= 70 { return "Great" }
        if score >= 45 { return "Fair" }
        return "Poor"
    }

    public static let legendText = "Scores favor dry days with comfortable temps (0–100). 70+ great, 45–69 fair, below 45 poor."
}