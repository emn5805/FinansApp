import Foundation
import SwiftData

@Model
final class Subscription {
    @Attribute(.unique) var id: UUID
    var name: String
    var price: Double
    var renewalDate: Date
    var icon: String
    var isActive: Bool
    
    init(name: String, price: Double, renewalDate: Date, icon: String = "creditcard.fill", isActive: Bool = true) {
        self.id = UUID()
        self.name = name
        self.price = price
        self.renewalDate = renewalDate
        self.icon = icon
        self.isActive = isActive
    }
}
