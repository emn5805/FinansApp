import Foundation
import SwiftData
import SwiftUI

@Observable
class SubscriptionViewModel {
    var subscriptions: [Subscription] = []
    
    // Computed Properties for Header
    var totalMonthlyCost: Double {
        subscriptions.reduce(0) { $0 + $1.price }
    }
    
    var activeSubscriptionCount: Int {
        subscriptions.count
    }
    
    var annualEstimatedCost: Double {
        totalMonthlyCost * 12
    }
    
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchSubscriptions()
    }
    
    func fetchSubscriptions() {
        do {
            let descriptor = FetchDescriptor<Subscription>(sortBy: [SortDescriptor(\.renewalDate)])
            subscriptions = try modelContext.fetch(descriptor)
        } catch {
            print("Abonelikler yüklenemedi: \(error)")
        }
    }
    
    func addSubscription(name: String, price: Double, renewalDate: Date, icon: String) {
        let subscription = Subscription(name: name, price: price, renewalDate: renewalDate, icon: icon)
        modelContext.insert(subscription)
        try? modelContext.save()
        fetchSubscriptions()
    }
    
    func deleteSubscription(_ subscription: Subscription) {
        modelContext.delete(subscription)
        try? modelContext.save()
        fetchSubscriptions()
    }
    
    // Yardımcı: Kalan gün hesaplama
    func daysUntilRenewal(for date: Date) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Bu yılki yenileme tarihi geçmişse gelecek aya/yıla bakmalı mı?
        // Basitlik için: Seçilen tarih her ay tekrarlıyor varsayalım (veya sadece o tarih)
        // Kullanıcı "Yenileme Günü" giriyor. Gelecek en yakın o gün ne zaman?
        
        let targetComponent = calendar.component(.day, from: date)
        
        // Bugünün günü
        let todayComponent = calendar.component(.day, from: today)
        
        if targetComponent >= todayComponent {
            return targetComponent - todayComponent
        } else {
            // Gelecek ayın o günü için yaklaşık gün (basit yaklaşım)
            // Daha hassas hesaplama için DateComponents kullanılabilir ama şimdilik "Günü geçti" veya gelecek ay
            // "X gün kaldı" mantığı için gelecek tarihi oluşturup farkı alalım.
            if let nextMonthDate = calendar.date(byAdding: .month, value: 1, to: today),
               let nextTarget = calendar.date(bySetting: .day, value: targetComponent, of: nextMonthDate) {
                 return calendar.dateComponents([.day], from: today, to: nextTarget).day ?? 0
            }
            return 0
        }
    }
    
    // Basit gün formatlayıcı
    func renewalText(for date: Date) -> String {
        let days = daysUntilRenewal(for: date)
        if days == 0 {
            return "Bugün yenileniyor"
        } else if days == 1 {
            return "Yarın yenileniyor"
        } else {
            return "\(days) gün sonra yenileniyor"
        }
    }
    
    func isUrgent(for date: Date) -> Bool {
        return daysUntilRenewal(for: date) <= 3
    }
}
