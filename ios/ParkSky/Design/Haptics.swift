import UIKit

enum ParkSkyHaptics {
    private static let successGenerator = UINotificationFeedbackGenerator()
    private static let lightImpact = UIImpactFeedbackGenerator(style: .light)

    static func success() {
        successGenerator.prepare()
        successGenerator.notificationOccurred(.success)
    }

    static func lightTap() {
        lightImpact.prepare()
        lightImpact.impactOccurred(intensity: 0.65)
    }
}