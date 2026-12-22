import Foundation
import Testing
@testable import FieldVisits

@MainActor
struct FakeVisitAPITests {
    @Test func lostResponseAndRelaunchKeepOneID() async throws {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let visit = Visit(shopName: "Market", outcome: .orderPlaced)
        let api = FakeVisitAPI(delay: .zero, failureRate: 0, defaults: defaults)
        try await api.upload(visit)
        let reopened = FakeVisitAPI(delay: .zero, failureRate: 0, defaults: defaults)
        #expect(reopened.ids.contains(visit.id))
        try await reopened.upload(visit)
        #expect(reopened.ids.count == 1)
    }
}
