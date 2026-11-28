import Foundation
import SwiftData
import ParkSkyCore

@Model
final class FavoriteParkRecord {
    @Attribute(.unique) var parkCode: String
    var fullName: String
    var parkDescription: String
    var latitude: String
    var longitude: String
    var states: String
    var url: String?
    var sortOrder: Int
    var addedAt: Date

    init(
        parkCode: String,
        fullName: String,
        parkDescription: String,
        latitude: String,
        longitude: String,
        states: String,
        url: String? = nil,
        sortOrder: Int,
        addedAt: Date = .now
    ) {
        self.parkCode = parkCode
        self.fullName = fullName
        self.parkDescription = parkDescription
        self.latitude = latitude
        self.longitude = longitude
        self.states = states
        self.url = url
        self.sortOrder = sortOrder
        self.addedAt = addedAt
    }

    convenience init(park: Park, sortOrder: Int) {
        self.init(
            parkCode: park.parkCode,
            fullName: park.fullName,
            parkDescription: park.description,
            latitude: park.latitude,
            longitude: park.longitude,
            states: park.states,
            url: park.url,
            sortOrder: sortOrder
        )
    }

    func toPark() -> Park {
        Park(
            id: parkCode,
            parkCode: parkCode,
            fullName: fullName,
            description: parkDescription,
            latitude: latitude,
            longitude: longitude,
            states: states,
            url: url
        )
    }
}