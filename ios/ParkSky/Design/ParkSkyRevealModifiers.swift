import SwiftUI

struct ParkSkyStaggeredAppearModifier: ViewModifier {
    let index: Int
    let isEnabled: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var visible = false

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 14)
            .onAppear { runReveal() }
            .onChange(of: isEnabled) { _, enabled in
                if enabled { runReveal() }
            }
    }

    private func runReveal() {
        guard isEnabled else {
            visible = true
            return
        }
        if reduceMotion {
            visible = true
            return
        }
        visible = false
        let delay = ParkSkyMotion.staggered(index: index, reduceMotion: false)
        withAnimation(ParkSkyMotion.snappy.delay(delay)) {
            visible = true
        }
    }
}

struct ParkSkyMaskedRevealModifier: ViewModifier {
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealProgress: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .mask(alignment: .top) {
                Rectangle()
                    .scaleEffect(y: max(revealProgress, 0.001), anchor: .top)
            }
            .onAppear { animateReveal() }
    }

    private func animateReveal() {
        if reduceMotion {
            revealProgress = 1
            return
        }
        revealProgress = 0
        withAnimation(ParkSkyMotion.reveal.delay(delay)) {
            revealProgress = 1
        }
    }
}

struct ParkSkyStagedFocusModifier: ViewModifier {
    let active: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var prominence: CGFloat = 0.62

    func body(content: Content) -> some View {
        content
            .opacity(prominence)
            .onAppear { updateProminence() }
            .onChange(of: active) { _, _ in updateProminence() }
    }

    private func updateProminence() {
        guard active else {
            prominence = 1
            return
        }
        if reduceMotion {
            prominence = 1
            return
        }
        prominence = 0.62
        withAnimation(ParkSkyMotion.reveal.delay(ParkSkyMotion.maxStagger + 0.1)) {
            prominence = 1
        }
    }
}

extension View {
    func parkSkyStaggeredAppear(index: Int, isEnabled: Bool = true) -> some View {
        modifier(ParkSkyStaggeredAppearModifier(index: index, isEnabled: isEnabled))
    }

    func parkSkyMaskedReveal(delay: Double = 0.22) -> some View {
        modifier(ParkSkyMaskedRevealModifier(delay: delay))
    }

    /// Dims secondary content briefly so the hero reads first.
    func parkSkyStagedFocus(active: Bool) -> some View {
        modifier(ParkSkyStagedFocusModifier(active: active))
    }
}