import Foundation
import SwiftData
import SwiftUI

@Observable
class HomeViewModel {
    var transactions: [Transaction] = []
    var totalBalance: Double = 0.0
    var totalIncome: Double = 0.0
    var totalExpense: Double = 0.0
    
    private let repository: TransactionRepositoryProtocol
    
    init(repository: TransactionRepositoryProtocol) {
        self.repository = repository
        setupObservers()
    }
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(forName: .didUpdateTransactions, object: nil, queue: .main) { [weak self] _ in
            Task {
                await self?.loadData()
            }
        }
    }
    
    // Verileri Yükle
    func loadData() async {
        do {
            transactions = try await repository.fetchTransactions()
            calculateFinancials()
        } catch {
            print("Veri yüklenirken hata oluştu: \(error)")
        }
    }
    
    // Yedekleme Yapısı
    struct TransactionBackup {
        let amount: Double
        let date: Date
        let category: String
        let note: String?
        let type: TransactionType
        let paymentMethod: PaymentMethod?
        let frequency: RecurringFrequency?
        let necessity: TransactionNecessity?
    }
    
    // İşlem Silme
    func deleteTransaction(_ transaction: Transaction) async -> TransactionBackup? {
        let backup = TransactionBackup(
            amount: transaction.amount,
            date: transaction.date,
            category: transaction.category,
            note: transaction.note,
            type: transaction.type,
            paymentMethod: transaction.paymentMethod,
            frequency: transaction.frequency,
            necessity: transaction.necessity
        )
        
        do {
            try await repository.deleteTransaction(transaction)
            await loadData() // Listeyi güncelle
            return backup
        } catch {
            print("Silme işlemi başarısız: \(error)")
            return nil
        }
    }
    
    // İşlem Geri Alma
    func undoDelete(_ backup: TransactionBackup) async {
        let transaction = Transaction(
            amount: backup.amount,
            date: backup.date,
            category: backup.category,
            note: backup.note,
            type: backup.type,
            paymentMethod: backup.paymentMethod,
            frequency: backup.frequency ?? .never,
            necessity: backup.necessity ?? .need
        )
        
        do {
            try await repository.addTransaction(transaction)
            await loadData()
        } catch {
            print("Geri alma başarısız: \(error)")
        }
    }
    
    // Hesaplamalar
    private func calculateFinancials() {
        totalIncome = transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
        totalExpense = transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
        totalBalance = totalIncome - totalExpense
        
        prepareChartData()
    }
    
    // Grafik Verisi
    struct DailyTransaction: Identifiable {
        var id = UUID()
        var date: Date
        var amount: Double
    }
    
    var weeklyData: [DailyTransaction] = []
    
    private func prepareChartData() {
        let calendar = Calendar.current
        let today = Date()
        guard let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: today) else { return }
        
        let expenses = transactions.filter { $0.type == .expense && $0.date >= sevenDaysAgo }
        
        // Son 7 günü oluştur
        var data: [DailyTransaction] = []
        for i in 0...6 {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                // O günün başlangıcı ve bitişi
                let startOfDay = calendar.startOfDay(for: date)
                let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
                
                let dayAmount = expenses.filter { $0.date >= startOfDay && $0.date < endOfDay }
                                        .reduce(0) { $0 + $1.amount }
                
                data.append(DailyTransaction(date: date, amount: dayAmount))
            }
        }
        
        weeklyData = data.reversed() // Eskiden yeniye
    }
}
