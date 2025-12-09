import Foundation
import SwiftData
import SwiftUI

@Observable
class CreditCardViewModel {
    var cards: [CreditCard] = []
    var cardToEdit: CreditCard? // Düzenlenecek kart
    
    // Form Alanları
    var cardName: String = ""
    var cutoffDay: Int = 1
    var paymentDueDay: Int = 10
    var currentDebt: String = ""
    
    var errorMessage: String?
    var showError: Bool = false
    
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    var totalDebt: Double {
        cards.reduce(0) { $0 + $1.currentDebt }
    }
    
    // Kartları Yükle
    func loadCards() {
        do {
            let descriptor = FetchDescriptor<CreditCard>()
            cards = try modelContext.fetch(descriptor)
        } catch {
            print("Kartlar yüklenemedi: \(error)")
        }
    }
    
    // Kart Ekle
    // Kart Kaydet (Ekle veya Güncelle)
    // Kart Kaydet (Ekle veya Güncelle)
    func saveCard() -> Bool {
        guard !cardName.isEmpty else {
            errorMessage = "Kart ismi boş olamaz."
            showError = true
            return false
        }
        
        guard let debtValue = CurrencyFormatter.shared.parseDouble(currentDebt) else {
            errorMessage = "Geçerli bir borç miktarı giriniz."
            showError = true
            return false
        }
        
        if let card = cardToEdit {
            // GÜNCELLEME
            card.cardName = cardName
            card.cutoffDay = cutoffDay
            card.paymentDueDay = paymentDueDay
            card.currentDebt = debtValue
            
            // SwiftData update için özel bir şey gerekmez, save yeterli.
        } else {
            // YENİ EKLEME
            let newCard = CreditCard(
                cardName: cardName,
                cutoffDay: cutoffDay,
                paymentDueDay: paymentDueDay,
                currentDebt: debtValue
            )
            modelContext.insert(newCard)
        }
        
        do {
            try modelContext.save()
            resetForm()
            loadCards()
            return true
        } catch {
            errorMessage = "Kart kaydedilemedi: \(error.localizedDescription)"
            showError = true
            return false
        }
    }
    
    // Düzenleme için form doldur
    func prepareForEdit(_ card: CreditCard) {
        cardToEdit = card
        cardName = card.cardName
        cutoffDay = card.cutoffDay
        paymentDueDay = card.paymentDueDay
        
        // Debt formatla
        currentDebt = CurrencyFormatter.shared.formatDouble(card.currentDebt)
    }
    
    // Kart Sil
    func deleteCard(_ card: CreditCard) {
        modelContext.delete(card)
        do {
            try modelContext.save()
            loadCards()
        } catch {
            print("Silme hatası: \(error)")
        }
    }
    
    func resetForm() {
        cardToEdit = nil
        cardName = ""
        cutoffDay = 1
        paymentDueDay = 10
        currentDebt = ""
    }
}
