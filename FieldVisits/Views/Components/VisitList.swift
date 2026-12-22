import SwiftUI
import SwiftData

struct VisitList: View {
    @Query private var visits: [Visit]
    let offline: Bool

    init(day: Date, offline: Bool) {
        self.offline = offline
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: day)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        _visits = Query(filter: #Predicate<Visit> {
            $0.createdAt >= start && $0.createdAt < end
        }, sort: \.createdAt, order: .reverse)
    }

    var body: some View {
        List {
            if visits.isEmpty {
                ContentUnavailableView("No visits today", systemImage: "storefront",
                    description: Text("Tap + to log your first visit."))
                    .listRowBackground(Color.clear)
                    .padding(.top, 80)
            } else {
                ForEach(visits) { visit in
                    VisitRow(visit: visit, offline: offline)
                }
            }
        }
    }
}
