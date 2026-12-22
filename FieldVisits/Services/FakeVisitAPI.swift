import Foundation
import Observation

@MainActor
protocol VisitAPI {
    func upload(_ visit: Visit) async throws
}

@Observable
final class FakeVisitAPI: VisitAPI {
    var isOffline = false
    private(set) var ids: Set<UUID>
    private let delay: Duration
    private let failureRate: Double
    private let defaults: UserDefaults?

    init(delay: Duration = .milliseconds(500), failureRate: Double = 0.2,
         defaults: UserDefaults? = .standard) {
        self.delay = delay
        self.failureRate = failureRate
        self.defaults = defaults
        let saved = defaults?.stringArray(forKey: "acceptedVisits") ?? []
        ids = Set(saved.compactMap(UUID.init(uuidString:)))
    }

    func upload(_ visit: Visit) async throws {
        try await Task.sleep(for: delay)
        if isOffline { throw URLError(.notConnectedToInternet) }
        if Double.random(in: 0..<1) < failureRate { throw URLError(.timedOut) }

        if ids.insert(visit.id).inserted {
            defaults?.set(ids.map(\.uuidString), forKey: "acceptedVisits")
        }
    }
}
