import Foundation
import SwiftData

enum TransactionType: String, Codable, CaseIterable {
    case income = "Gelir"
    case expense = "Gider"
}

enum PaymentMethod: String, Codable, CaseIterable {
    case cash = "Nakit"
    case creditCard = "Kredi Kartı"
}

enum RecurringFrequency: String, Codable, CaseIterable, Identifiable {
    case never = "Hiçbir Zaman"
    case daily = "Günlük"
    case weekly = "Haftalık"
    case monthly = "Aylık"
    case yearly = "Yıllık"
    
    var id: Self { self }
}

enum TransactionNecessity: String, Codable, CaseIterable {
    case need = "İhtiyaç"
    case want = "İstek"
}

@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var amount: Double
    var date: Date
    var category: String
    var note: String?
    var type: TransactionType
    var paymentMethod: PaymentMethod?
    var frequency: RecurringFrequency?
    var necessity: TransactionNecessity? // Opsiyonel: Eski veriler patlamasın diye
    
    init(amount: Double, date: Date = Date(), category: String, note: String? = nil, type: TransactionType = .expense, paymentMethod: PaymentMethod? = nil, frequency: RecurringFrequency = .never, necessity: TransactionNecessity = .need) {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.category = category
        self.note = note
        self.type = type
        self.paymentMethod = paymentMethod
        self.frequency = frequency
        self.necessity = necessity
    }
}
