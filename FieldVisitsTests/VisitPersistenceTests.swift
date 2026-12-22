import Foundation
import SwiftData
import Testing
@testable import FieldVisits

@MainActor
struct VisitPersistenceTests {
    @Test func pendingVisitSurvivesRestart() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "Visits.store")
        let id = try saveVisit(at: url)
        let reopened = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(url: url))
        let rows = try reopened.mainContext.fetch(FetchDescriptor<Visit>())
        let visit = try #require(rows.first)
        #expect(rows.count == 1)
        #expect(visit.id == id)
        #expect(visit.note == "Call Friday")
        #expect(!visit.isSynced)
        let api = FakeVisitAPI(delay: .zero, failureRate: 0, defaults: nil)
        await SyncService(context: reopened.mainContext, api: api).sync()
        #expect(api.ids == [id])
    }

    private func saveVisit(at url: URL) throws -> UUID {
        let store = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(url: url))
        let visit = Visit(shopName: "Market", outcome: .followUp, note: "Call Friday")
        store.mainContext.insert(visit)
        try store.mainContext.save()
        return visit.id
    }
}
