import SwiftUI
import SwiftData

struct LogVisitView: View {
    let sync: SyncService
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var shopName = ""
    @State private var outcome = VisitOutcome.orderPlaced
    @State private var note = ""
    @State private var errorMessage = ""
    @State private var showingError = false

    private var name: String { shopName.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Shop") {
                    TextField("Shop name", text: $shopName)
                        .textInputAutocapitalization(.words)
                }
                Picker("Outcome", selection: $outcome) {
                    ForEach(VisitOutcome.allCases, id: \.self) { Text($0.rawValue) }
                }
                Section("Note") {
                    TextField("Optional", text: $note, axis: .vertical)
                        .lineLimit(3...8)
                }
            }
            .navigationTitle("Log visit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(name.isEmpty)
                }
            }
            .alert("Couldn’t save visit", isPresented: $showingError) {
                Button("OK", role: .cancel) {}
            } message: { Text(errorMessage) }
        }
    }

    private func save() {
        guard !name.isEmpty else { return }
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        context.insert(Visit(shopName: name, outcome: outcome, note: trimmed.isEmpty ? nil : trimmed))
        do {
            try context.save()
            dismiss()
            Task { await sync.sync() }
        } catch {
            context.rollback()
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
}
