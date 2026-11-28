import SwiftUI

struct CustomDatesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var dayA = Date()
    @State private var dayB = Date()
    let onCompare: (Date, Date) async -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("First day", selection: $dayA, displayedComponents: .date)
                    DatePicker("Second day", selection: $dayB, displayedComponents: .date)
                } footer: {
                    Text("Scores all favorite parks for the two days you pick.")
                        .font(.footnote)
                }
            }
            .navigationTitle("Compare dates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Compare") {
                        Task {
                            await onCompare(dayA, dayB)
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                }
            }
            .tint(ParkSkyColors.accent)
        }
    }
}