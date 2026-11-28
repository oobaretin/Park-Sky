import SwiftUI
import ParkSkyCore

struct ScoreLegendView: View {
    var maskedReveal: Bool = false
    var revealDelay: Double = 0.28

    var body: some View {
        Group {
            if maskedReveal {
                legendContent
                    .parkSkyMaskedReveal(delay: revealDelay)
            } else {
                legendContent
            }
        }
    }

    private var legendContent: some View {
        VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
            HStack(spacing: ParkSkySpacing.md) {
                legendChip("70+", label: "Great", color: ParkSkyScoreStyle.color(for: 75))
                legendChip("45–69", label: "Fair", color: ParkSkyScoreStyle.color(for: 55))
                legendChip("<45", label: "Poor", color: ParkSkyScoreStyle.color(for: 30))
            }
            Text(ParkSkyScoreLabel.legendText)
                .font(.caption)
                .foregroundStyle(ParkSkyColors.secondaryText)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Score legend. \(ParkSkyScoreLabel.legendText)")
    }

    private func legendChip(_ range: String, label: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text("\(range) \(label)")
                .font(.caption2.weight(.medium))
        }
    }
}