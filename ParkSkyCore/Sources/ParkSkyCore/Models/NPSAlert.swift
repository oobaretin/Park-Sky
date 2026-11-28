import Foundation

public struct NPSAlert: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let description: String
    public let parkCode: String
    public let category: String
    public let url: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case parkCode = "parkCode"
        case category
        case url
    }
}

public struct NPSAlertsResponse: Codable, Sendable {
    public let total: String
    public let data: [NPSAlert]
}