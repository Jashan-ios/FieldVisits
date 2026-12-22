import SwiftUI

struct SyncStatusView: View {
    let visit: Visit
    let offline: Bool

    var body: some View {
        if visit.isSynced {
            Label("Synced", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
        } else if offline || visit.attempts == 0 {
            Label("Not synced", systemImage: "icloud.slash").foregroundStyle(.secondary)
        } else {
            Label("Retrying", systemImage: "arrow.clockwise").foregroundStyle(.orange)
        }
    }
}
