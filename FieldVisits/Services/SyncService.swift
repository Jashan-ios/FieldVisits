import Foundation
import SwiftData
import Observation

@MainActor
@Observable
final class SyncService {
    private let context: ModelContext
    private let api: any VisitAPI
    private var loop: Task<Void, Never>?
    private var isSyncing = false
    private var pendingForce: Bool?
    private(set) var storageError: String?

    init(context: ModelContext, api: any VisitAPI) {
        self.context = context
        self.api = api
    }

    func start() {
        guard loop == nil else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled, self != nil {
                if self?.isSyncing == false {
                    Task { [weak self] in await self?.sync() }
                }
                try? await Task.sleep(for: .seconds(5))
            }
        }
    }

    func syncNow() async {
        await sync(force: true)
    }

    func sync(force: Bool = false) async {
        // Keep one pending pass. A later save must never downgrade a manual refresh.
        if pendingForce != true { pendingForce = force }
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        while let force = pendingForce {
            pendingForce = nil
            do {
                try await uploadPending(force: force)
                storageError = nil
            } catch {
                context.rollback()
                storageError = error.localizedDescription
            }
        }
    }

    private func uploadPending(force: Bool) async throws {
        let query = FetchDescriptor<Visit>(
            predicate: #Predicate { !$0.isSynced },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        for visit in try context.fetch(query) {
            if !force, let retry = visit.nextRetryAt, retry > .now { continue }
            do {
                try await api.upload(visit)
                visit.isSynced = true
                visit.nextRetryAt = nil
            } catch is CancellationError {
                return
            } catch {
                visit.attempts += 1
                visit.nextRetryAt = Date.now.addingTimeInterval(Self.backoff(visit.attempts))
            }
            try context.save()
        }
    }

    static func backoff(_ attempts: Int) -> TimeInterval {
        guard attempts < 6 else { return 60 }
        return pow(2, Double(attempts))
    }
}
