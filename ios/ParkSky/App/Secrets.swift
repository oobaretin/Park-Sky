import Foundation

enum Secrets {
    /// Load NPS API key from Secrets.plist (copy from Secrets.plist.example).
    static var npsAPIKey: String {
        if let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
           let data = try? Data(contentsOf: url),
           let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
           let key = dict["NPS_API_KEY"] as? String,
           !key.isEmpty,
           key != "YOUR_NPS_API_KEY_HERE" {
            return key
        }
        if let env = ProcessInfo.processInfo.environment["NPS_API_KEY"], !env.isEmpty {
            return env
        }
        return ""
    }
}