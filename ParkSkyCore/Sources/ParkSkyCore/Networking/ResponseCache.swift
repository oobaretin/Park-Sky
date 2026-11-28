import Foundation

public actor ResponseCache {
    private struct Entry {
        let data: Data
        let expiry: Date
    }

    private var storage: [String: Entry] = [:]
    private let defaultTTL: TimeInterval

    public init(defaultTTL: TimeInterval = 900) {
        self.defaultTTL = defaultTTL
    }

    public func data(for key: String) -> Data? {
        guard let entry = storage[key], entry.expiry > Date() else {
            storage.removeValue(forKey: key)
            return nil
        }
        return entry.data
    }

    public func set(_ data: Data, for key: String, ttl: TimeInterval? = nil) {
        let expiry = Date().addingTimeInterval(ttl ?? defaultTTL)
        storage[key] = Entry(data: data, expiry: expiry)
    }

    public func removeAll() {
        storage.removeAll()
    }
}