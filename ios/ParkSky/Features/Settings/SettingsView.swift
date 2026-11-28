import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var showPaywall = false

    var body: some View {
        List {
            Section {
                HStack(spacing: ParkSkySpacing.md) {
                    ParkSkyMarkView(height: 36)
                    VStack(alignment: .leading, spacing: ParkSkySpacing.xs) {
                        Text("Park Sky")
                            .font(.headline)
                        Text(appModel.subscriptionService.isPro ? "All Pro features unlocked" : "Free plan")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if appModel.subscriptionService.isPro {
                        ProBadge()
                    } else {
                        Button("Upgrade") { showPaywall = true }
                            .buttonStyle(.borderedProminent)
                            .tint(ParkSkyColors.accent)
                            .controlSize(.small)
                    }
                }
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
            }

            Section("Park search") {
                if Secrets.npsAPIKey.isEmpty {
                    VStack(alignment: .leading, spacing: ParkSkySpacing.sm) {
                        Label("Limited search", systemImage: "exclamationmark.circle")
                            .foregroundStyle(ParkSkyColors.warning)
                        Text("Add your free NPS API key in Secrets.plist to search all national parks. See Secrets.plist.example in the project.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Link("Get an NPS API key", destination: URL(string: "https://www.nps.gov/subjects/developer/get-started.htm")!)
                            .font(.footnote.weight(.medium))
                    }
                } else {
                    Label("Full NPS search enabled", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(ParkSkyColors.accent)
                }
            }

            Section("Attribution") {
                Text("Park data © U.S. National Park Service. Weather from Open-Meteo.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Link("NPS Developer API", destination: URL(string: "https://www.nps.gov/subjects/developer/api-documentation.htm")!)
                Link("Open-Meteo", destination: URL(string: "https://open-meteo.com/")!)
            }

            Section("About") {
                LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Settings")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}