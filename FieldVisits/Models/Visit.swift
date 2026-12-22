import Foundation
import SwiftData

@Model
final class Visit {
    @Attribute(.unique) var id: UUID
    var shopName: String
    var outcome: VisitOutcome
    var note: String?
    var createdAt: Date
    var isSynced = false
    var attempts = 0
    var nextRetryAt: Date?

    init(shopName: String, outcome: VisitOutcome, note: String? = nil, createdAt: Date = .now) {
        id = UUID()
        self.shopName = shopName
        self.outcome = outcome
        self.note = note
        self.createdAt = createdAt
    }
}

enum VisitOutcome: String, Codable, CaseIterable {
    case orderPlaced = "Order placed"
    case noOrder = "No order"
    case followUp = "Follow up"
    case shopClosed = "Shop closed"
}
