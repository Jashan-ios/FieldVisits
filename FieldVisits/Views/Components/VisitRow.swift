import SwiftUI

struct VisitRow: View {
    let visit: Visit
    let offline: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(visit.shopName).font(.headline)
                Spacer()
                Text(visit.createdAt, style: .time)
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            if let note = visit.note {
                Text(note).font(.subheadline).foregroundStyle(.secondary)
            }
            ViewThatFits {
                HStack {
                    Text(visit.outcome.rawValue)
                    Spacer()
                    SyncStatusView(visit: visit, offline: offline)
                }.fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading) {
                    Text(visit.outcome.rawValue)
                    SyncStatusView(visit: visit, offline: offline)
                }
            }
            .font(.footnote.weight(.medium))
        }
        .padding(.vertical, 6)
    }
}
