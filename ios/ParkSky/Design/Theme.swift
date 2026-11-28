import SwiftUI
import UIKit
import ParkSkyCore

private enum ParkSkyDynamicColor {
    static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
    }
}

enum ParkSkySpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum ParkSkyColors {
    static let accent = ParkSkyDynamicColor.adaptive(
        light: UIColor(red: 0.15, green: 0.52, blue: 0.38, alpha: 1),
        dark: UIColor(red: 0.35, green: 0.72, blue: 0.55, alpha: 1)
    )
    static let heroGradientTop = ParkSkyDynamicColor.adaptive(
        light: UIColor(red: 0.94, green: 0.98, blue: 0.96, alpha: 1),
        dark: UIColor(red: 0.12, green: 0.16, blue: 0.15, alpha: 1)
    )
    static let heroGradientBottom = ParkSkyDynamicColor.adaptive(
        light: UIColor(red: 0.98, green: 0.95, blue: 0.90, alpha: 1),
        dark: UIColor(red: 0.10, green: 0.12, blue: 0.14, alpha: 1)
    )
    static let cardStroke = Color.primary.opacity(0.08)
    /// Slightly stronger than `.secondary` for WCAG AA on grouped backgrounds.
    static let secondaryText = ParkSkyDynamicColor.adaptive(
        light: UIColor(red: 0.35, green: 0.38, blue: 0.40, alpha: 1),
        dark: UIColor(red: 0.72, green: 0.74, blue: 0.76, alpha: 1)
    )
    static let warning = ParkSkyDynamicColor.adaptive(
        light: UIColor(red: 0.85, green: 0.45, blue: 0.12, alpha: 1),
        dark: UIColor(red: 0.95, green: 0.62, blue: 0.28, alpha: 1)
    )
}

enum ParkSkyScoreStyle {
    static func color(for score: Double) -> Color {
        if score >= 70 {
            return ParkSkyDynamicColor.adaptive(
                light: UIColor(red: 0.13, green: 0.59, blue: 0.38, alpha: 1),
                dark: UIColor(red: 0.45, green: 0.82, blue: 0.58, alpha: 1)
            )
        }
        if score >= 45 {
            return ParkSkyDynamicColor.adaptive(
                light: UIColor(red: 0.85, green: 0.55, blue: 0.12, alpha: 1),
                dark: UIColor(red: 0.95, green: 0.70, blue: 0.35, alpha: 1)
            )
        }
        return ParkSkyDynamicColor.adaptive(
            light: UIColor(red: 0.78, green: 0.22, blue: 0.24, alpha: 1),
            dark: UIColor(red: 0.95, green: 0.45, blue: 0.48, alpha: 1)
        )
    }

    static func label(for score: Double) -> String {
        if score >= 70 { return "Great" }
        if score >= 45 { return "Fair" }
        return "Poor"
    }

    static func displayScore(_ day: DayScore?) -> String {
        guard let day else { return "—" }
        return String(format: "%.0f", day.score)
    }
}

enum ParkSkyTemperature {
    static func fahrenheit(fromCelsius c: Double) -> Int {
        Int((c * 9 / 5) + 32)
    }

    static func rangeF(maxC: Double, minC: Double) -> String {
        "\(fahrenheit(fromCelsius: maxC))° / \(fahrenheit(fromCelsius: minC))°"
    }
}

/// Rounded card container used across weekend and parks screens.
struct ParkSkyCardModifier: ViewModifier {
    var padding: CGFloat = ParkSkySpacing.lg

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(ParkSkyColors.cardStroke, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }
}

extension View {
    func parkSkyCard(padding: CGFloat = ParkSkySpacing.lg) -> some View {
        modifier(ParkSkyCardModifier(padding: padding))
    }

    func parkSkyScreenBackground() -> some View {
        background(Color(uiColor: .systemGroupedBackground))
    }
}

struct ParkCodeBadge: View {
    let code: String

    var body: some View {
        Text(code.uppercased())
            .font(.caption2.weight(.bold))
            .foregroundStyle(ParkSkyColors.accent)
            .padding(.horizontal, ParkSkySpacing.sm)
            .padding(.vertical, ParkSkySpacing.xs)
            .background(ParkSkyColors.accent.opacity(0.12), in: Capsule())
            .accessibilityHidden(true)
    }
}

struct ProBadge: View {
    var body: some View {
        Label("Pro", systemImage: "sparkles")
            .font(.caption.weight(.bold))
            .foregroundStyle(ParkSkyColors.accent)
            .padding(.horizontal, ParkSkySpacing.sm)
            .padding(.vertical, ParkSkySpacing.xs)
            .background(ParkSkyColors.accent.opacity(0.12), in: Capsule())
    }
}

struct FeatureCheckRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: ParkSkySpacing.md) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(ParkSkyColors.accent)
                .frame(width: 28)
            Text(title)
                .font(.subheadline)
            Spacer()
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(ParkSkyColors.accent.opacity(0.8))
        }
    }
}