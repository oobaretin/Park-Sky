import SwiftUI

/// HIG minimum hit target (Fitts's Law).
enum ParkSkyTouchTarget {
    static let minimum: CGFloat = 44
}

struct ParkSkyPrimaryBottomBar<Label: View>: View {
    var disabled: Bool = false
    let action: () -> Void
    @ViewBuilder var label: () -> Label

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            Button(action: action, label: label)
                .buttonStyle(.borderedProminent)
                .tint(ParkSkyColors.accent)
                .controlSize(.large)
                .frame(maxWidth: .infinity, minHeight: ParkSkyTouchTarget.minimum)
                .disabled(disabled)
                .padding(.horizontal, ParkSkySpacing.lg)
                .padding(.vertical, ParkSkySpacing.md)
                .background(.bar)
        }
    }
}

extension View {
    /// Ensures accessibility/frame meets the 44pt minimum.
    func parkSkyMinTouchTarget() -> some View {
        frame(minWidth: ParkSkyTouchTarget.minimum, minHeight: ParkSkyTouchTarget.minimum)
    }
}