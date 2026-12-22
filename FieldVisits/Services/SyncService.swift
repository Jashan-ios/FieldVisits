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
    private var requested = false
    private var forceRequested = false
    private(set) var storageError: String?

    init(context: ModelContext, api: any VisitAPI) {
        self.context = context
        self.api = api
    }

    func start() {
        guard loop == nil else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled, self != nil {
                await self?.sync()
                try? await Task.sleep(for: .seconds(5))
            }
        }
    }

    func syncNow() async {
        forceRequested = true
        await sync()
    }

    func sync() async {
        // A save or refresh can arrive while an upload is suspended.
        requested = true
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        while requested {
            requested = false
            let force = forceRequested
            forceRequested = false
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
        min(60, pow(2.0, Double(min(attempts, 6))))
    }
}
