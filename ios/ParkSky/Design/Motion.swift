import SwiftUI

/// Central animation tokens — respect Reduce Motion at call sites.
enum ParkSkyMotion {
    static let snappy = Animation.spring(response: 0.32, dampingFraction: 0.82)
    static let rubberBand = Animation.interpolatingSpring(stiffness: 280, damping: 22)
    static let successPulse = Animation.spring(response: 0.28, dampingFraction: 0.55)
    static let reveal = Animation.easeOut(duration: 0.35)
    static let staggerStep: Double = 0.06
    static let maxStagger: Double = 0.4

    static func staggered(index: Int, reduceMotion: Bool) -> Double {
        guard !reduceMotion else { return 0 }
        return min(Double(index) * staggerStep, maxStagger)
    }
}

extension View {
    func parkSkyAnimation<V: Equatable>(_ animation: Animation?, value: V, reduceMotion: Bool) -> some View {
        self.animation(reduceMotion ? nil : animation, value: value)
    }
}

struct ParkSkySuccessPulseModifier: ViewModifier {
    @Binding var isTriggered: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scale: CGFloat = 1
    @State private var glow: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .shadow(color: ParkSkyColors.accent.opacity(glow * 0.35), radius: 12 * glow)
            .onChange(of: isTriggered) { _, active in
                guard active else { return }
                isTriggered = false
                guard !reduceMotion else {
                    ParkSkyHaptics.success()
                    return
                }
                ParkSkyHaptics.success()
                withAnimation(ParkSkyMotion.successPulse) {
                    scale = 1.05
                    glow = 1
                }
                withAnimation(ParkSkyMotion.snappy.delay(0.18)) {
                    scale = 1
                    glow = 0
                }
            }
    }
}

extension View {
    func parkSkySuccessPulse(trigger: Binding<Bool>) -> some View {
        modifier(ParkSkySuccessPulseModifier(isTriggered: trigger))
    }
}