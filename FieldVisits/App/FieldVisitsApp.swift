import SwiftUI
import SwiftData

@main
struct FieldVisitsApp: App {
    private let container: ModelContainer
    private let api: FakeVisitAPI
    private let sync: SyncService

    init() {
        do {
            container = try ModelContainer(for: Visit.self)
        } catch {
            fatalError("Could not open the visit store: \(error)")
        }
        api = FakeVisitAPI()
        sync = SyncService(context: container.mainContext, api: api)
    }

    var body: some Scene {
        WindowGroup {
            TodayView(api: api, sync: sync)
                .task { sync.start() }
        }
        .modelContainer(container)
    }
}
