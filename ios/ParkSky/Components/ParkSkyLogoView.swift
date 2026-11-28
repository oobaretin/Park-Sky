import SwiftUI

/// Full wordmark logo from Assets (`ParkSkyLogo`).
struct ParkSkyLogoView: View {
    var maxWidth: CGFloat = 240

    var body: some View {
        Image("ParkSkyLogo")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: maxWidth)
            .accessibilityLabel("Park Sky Pro")
    }
}

/// App mark + product name (replaces wordmark image until a new asset exists).
struct ParkSkyBrandHeader: View {
    var markSize: CGFloat = 72
    var showPro: Bool = false

    var body: some View {
        VStack(spacing: ParkSkySpacing.md) {
            ParkSkyMarkView(height: markSize)
            HStack(spacing: ParkSkySpacing.sm) {
                Text("Park Sky")
                    .font(.title.bold())
                if showPro {
                    ProBadge()
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(showPro ? "Park Sky Pro" : "Park Sky")
    }
}

/// Mountain mark only (`ParkSkyMark`) — settings rows, compact headers.
struct ParkSkyMarkView: View {
    var height: CGFloat = 40

    var body: some View {
        Image("ParkSkyMark")
            .resizable()
            .scaledToFit()
            .frame(width: height, height: height)
            .clipShape(RoundedRectangle(cornerRadius: height * 0.22, style: .continuous))
            .accessibilityLabel("Park Sky")
    }
}