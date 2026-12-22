import Foundation
import SwiftData
import Testing
@testable import FieldVisits

@MainActor
struct SyncServiceTests {
    let container: ModelContainer
    let api = FakeVisitAPI(delay: .zero, failureRate: 0, defaults: nil)
    let sync: SyncService
    let visit = Visit(shopName: "Corner Store", outcome: .followUp)

    init() throws {
        container = try ModelContainer(for: Visit.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        sync = SyncService(context: container.mainContext, api: api)
        container.mainContext.insert(visit)
        try container.mainContext.save()
    }

    @Test func uploadsPendingVisit() async {
        await sync.sync()
        #expect(visit.isSynced)
        #expect(api.ids == [visit.id])
    }

    @Test func failureWaitsUntilDue() async throws {
        api.isOffline = true
        await sync.sync()
        #expect(!visit.isSynced)
        #expect(visit.attempts == 1)
        #expect(visit.nextRetryAt != nil)
        let count = try container.mainContext.fetchCount(FetchDescriptor<Visit>())
        #expect(count == 1)

        api.isOffline = false
        visit.nextRetryAt = .distantFuture
        await sync.sync()
        #expect(api.ids.isEmpty)
        visit.nextRetryAt = .distantPast
        await sync.sync()
        #expect(visit.isSynced)
        #expect(visit.nextRetryAt == nil)
    }

    @Test func manualRetryBypassesBackoff() async {
        visit.nextRetryAt = .distantFuture
        await sync.syncNow()
        #expect(visit.isSynced)
    }

    @Test func cappedBackoff() {
        let delays = (1...7).map { SyncService.backoff($0) }
        #expect(delays == [2, 4, 8, 16, 32, 60, 60])
        #expect(SyncService.backoff(10000) == 60)
    }

    @Test func overlappingRequestsStaySerialAndOldestFirst() async throws {
        let older = Visit(shopName: "Market", outcome: .noOrder, createdAt: .distantPast)
        container.mainContext.insert(older)
        try container.mainContext.save()
        visit.nextRetryAt = .distantFuture
        let recorder = RecordingAPI()
        let service = SyncService(context: container.mainContext, api: recorder)
        recorder.onUpload = {
            await service.syncNow()
            await service.sync()
        }
        await service.sync()
        #expect(recorder.ids == [older.id, visit.id])
        #expect(!recorder.overlapped)
    }
}

@MainActor
private final class RecordingAPI: VisitAPI {
    var ids: [UUID] = []
    var onUpload: (() async -> Void)?
    var overlapped = false
    private var uploading = false

    func upload(_ visit: Visit) async throws {
        if uploading { overlapped = true }
        uploading = true
        ids.append(visit.id)
        let refresh = onUpload
        onUpload = nil
        await refresh?()
        uploading = false
    }
}
