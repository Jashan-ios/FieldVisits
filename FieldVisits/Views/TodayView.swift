import SwiftUI
import SwiftData

struct TodayView: View {
    let api: FakeVisitAPI
    let sync: SyncService
    @State private var showingForm = false
    @State private var today = Date.now

    var body: some View {
        @Bindable var api = api
        NavigationStack {
            VStack(spacing: 0) {
                if api.isOffline { OfflineBanner() }
                if let error = sync.storageError {
                    Text("Couldn’t update sync status. \(error)")
                        .font(.footnote).foregroundStyle(.red).padding()
                }
                VisitList(day: today, offline: api.isOffline)
                    .refreshable { await sync.syncNow() }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack {
                        Text("Simulate offline").font(.subheadline)
                            .accessibilityHidden(true)
                        Toggle("Simulate offline", isOn: $api.isOffline)
                            .labelsHidden()
                            .toggleStyle(.switch)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Log visit", systemImage: "plus") { showingForm = true }
                }
            }
            .sheet(isPresented: $showingForm) { LogVisitView(sync: sync) }
            .onChange(of: api.isOffline) {
                if !api.isOffline { Task { await sync.syncNow() } }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                today = .now
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                today = .now
                Task { await sync.sync() }
            }
        }
    }
}
