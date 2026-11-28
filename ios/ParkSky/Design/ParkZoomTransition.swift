import SwiftUI

enum ParkZoomTransitionID {
    static func make(_ parkCode: String) -> String { "park-zoom-\(parkCode)" }
}

private struct ParkZoomSourceModifier: ViewModifier {
    let parkCode: String
    let namespace: Namespace.ID
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *), !reduceMotion {
            content
                .matchedTransitionSource(id: ParkZoomTransitionID.make(parkCode), in: namespace)
        } else {
            content
        }
    }
}

private struct ParkZoomDestinationModifier: ViewModifier {
    let parkCode: String
    let namespace: Namespace.ID
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *), !reduceMotion {
            content
                .navigationTransition(
                    .zoom(sourceID: ParkZoomTransitionID.make(parkCode), in: namespace)
                )
        } else {
            content
        }
    }
}

extension View {
    /// Marks the tappable card/list row that morphs into park detail (iOS 18+).
    func parkZoomSource(parkCode: String, namespace: Namespace.ID) -> some View {
        modifier(ParkZoomSourceModifier(parkCode: parkCode, namespace: namespace))
    }

    /// Applied on `ParkDetailView` when pushed from a zoom source.
    func parkZoomDestination(parkCode: String, namespace: Namespace.ID) -> some View {
        modifier(ParkZoomDestinationModifier(parkCode: parkCode, namespace: namespace))
    }
}