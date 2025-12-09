import Foundation
import SwiftData

@Model
final class CreditCard {
    @Attribute(.unique) var id: UUID
    var cardName: String
    var cutoffDay: Int // Hesap kesim günü (1-31)
    var paymentDueDay: Int // Son ödeme günü (1-31)
    var currentDebt: Double // Güncel borç
    var limit: Double // Kart limiti (Opsiyonel ama iyi olur, şimdilik user istemedi ama ekleyebiliriz, user sadece borç dedi. User request'e sadık kalıp limit'i sonra ekleyelim ya da opsiyonel yapalım. User 've kalan borç miktarını' demiş. Biz sadece borç ekleyelim.)
    
    init(cardName: String, cutoffDay: Int, paymentDueDay: Int, currentDebt: Double) {
        self.id = UUID()
        self.cardName = cardName
        self.cutoffDay = cutoffDay
        self.paymentDueDay = paymentDueDay
        self.currentDebt = currentDebt
        self.limit = 0.0 // Placeholder
    }
}
