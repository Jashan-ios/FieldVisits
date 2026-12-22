enum VisitOutcome: String, Codable, CaseIterable {
    case orderPlaced = "Order placed"
    case noOrder = "No order"
    case followUp = "Follow up"
    case shopClosed = "Shop closed"
}
