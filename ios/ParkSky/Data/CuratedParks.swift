import Foundation
import ParkSkyCore

enum CuratedParks {
    /// Popular parks for onboarding and quick search chips (coordinates from NPS).
    static let starters: [Park] = [
        Park(id: "yose", parkCode: "yose", fullName: "Yosemite National Park", description: "",
             latitude: "37.8651", longitude: "-119.5383", states: "CA"),
        Park(id: "zion", parkCode: "zion", fullName: "Zion National Park", description: "",
             latitude: "37.2982", longitude: "-113.0263", states: "UT"),
        Park(id: "grca", parkCode: "grca", fullName: "Grand Canyon National Park", description: "",
             latitude: "36.0544", longitude: "-112.1401", states: "AZ"),
        Park(id: "yell", parkCode: "yell", fullName: "Yellowstone National Park", description: "",
             latitude: "44.4280", longitude: "-110.5885", states: "WY"),
        Park(id: "grte", parkCode: "grte", fullName: "Grand Teton National Park", description: "",
             latitude: "43.7904", longitude: "-110.6818", states: "WY"),
        Park(id: "acad", parkCode: "acad", fullName: "Acadia National Park", description: "",
             latitude: "44.3386", longitude: "-68.2733", states: "ME")
    ]
}