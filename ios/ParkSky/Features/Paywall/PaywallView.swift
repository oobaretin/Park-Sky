import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ParkSkySpacing.xl) {
                    VStack(spacing: ParkSkySpacing.md) {
                        ParkSkyBrandHeader(markSize: 72, showPro: true)
                        Text("Plan smarter trips with more parks, custom dates, and a home-screen widget.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, ParkSkySpacing.lg)

                    VStack(alignment: .leading, spacing: ParkSkySpacing.md) {
                        FeatureCheckRow(title: "Unlimited favorite parks", systemImage: "infinity")
                        FeatureCheckRow(title: "Compare any two dates", systemImage: "calendar.badge.clock")
                        FeatureCheckRow(title: "Home screen weekend widget", systemImage: "widget.small")
                    }
                    .parkSkyCard()

                    if appModel.subscriptionService.isPro {
                        HStack {
                            Spacer()
                            Label("You're on Pro — thank you!", systemImage: "checkmark.seal.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ParkSkyColors.accent)
                            Spacer()
                        }
                        .parkSkyCard()
                    } else if appModel.subscriptionService.products.isEmpty {
                        HStack {
                            Spacer()
                            ProgressView("Loading plans…")
                            Spacer()
                        }
                        .padding(ParkSkySpacing.xl)
                    } else {
                        VStack(spacing: ParkSkySpacing.md) {
                            ForEach(appModel.subscriptionService.products, id: \.id) { product in
                                productRow(product)
                            }
                        }
                    }

                    Button("Restore purchases") {
                        Task { await appModel.subscriptionService.restore() }
                    }
                    .font(.footnote.weight(.medium))
                    .frame(maxWidth: .infinity, minHeight: ParkSkyTouchTarget.minimum)
                }
                .padding(ParkSkySpacing.lg)
                .padding(.bottom, ParkSkySpacing.xxl)
            }
            .parkSkyScreenBackground()
            .safeAreaInset(edge: .bottom) {
                if !appModel.subscriptionService.isPro,
                   let primary = preferredProduct {
                    ParkSkyPrimaryBottomBar {
                        Task { await appModel.subscriptionService.purchase(primary) }
                    } label: {
                        VStack(spacing: 2) {
                            Text("Subscribe — \(primary.displayPrice)")
                                .font(.headline)
                            Text(primary.displayName)
                                .font(.caption)
                        }
                    }
                    .disabled(appModel.subscriptionService.purchaseInFlight)
                }
            }
            .navigationTitle("Upgrade")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .task { await appModel.subscriptionService.loadProducts() }
        }
    }

    private var preferredProduct: Product? {
        let products = appModel.subscriptionService.products
        return products.first { $0.id.contains("yearly") } ?? products.first
    }

    @ViewBuilder
    private func productRow(_ product: Product) -> some View {
        let isPrimary = product.id == preferredProduct?.id
        Button {
            Task { await appModel.subscriptionService.purchase(product) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.displayName)
                        .font(isPrimary ? .headline : .subheadline)
                        .foregroundStyle(.primary)
                    if product.id.contains("yearly") {
                        Text("Best value")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ParkSkyColors.accent)
                    }
                }
                Spacer()
                Text(product.displayPrice)
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.primary)
            }
            .parkSkyCard()
            .opacity(isPrimary ? 1 : 0.92)
        }
        .buttonStyle(.plain)
        .frame(minHeight: ParkSkyTouchTarget.minimum)
        .disabled(appModel.subscriptionService.purchaseInFlight)
    }
}