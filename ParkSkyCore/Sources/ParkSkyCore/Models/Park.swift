import Foundation

/// A US National Park from the NPS API.
public struct Park: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let parkCode: String
    public let fullName: String
    public let description: String
    public let latitude: String
    public let longitude: String
    public let states: String
    public let url: String?

    public var lat: Double? { Double(latitude) }
    public var lon: Double? { Double(longitude) }

    enum CodingKeys: String, CodingKey {
        case id
        case parkCode = "parkCode"
        case fullName = "fullName"
        case description
        case latitude
        case longitude
        case states
        case url
    }

    public init(
        id: String,
        parkCode: String,
        fullName: String,
        description: String,
        latitude: String,
        longitude: String,
        states: String,
        url: String? = nil
    ) {
        self.id = id
        self.parkCode = parkCode
        self.fullName = fullName
        self.description = description
        self.latitude = latitude
        self.longitude = longitude
        self.states = states
        self.url = url
    }
}

public struct NPSParksResponse: Codable, Sendable {
    public let total: String
    public let data: [Park]
}