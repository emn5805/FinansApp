import Foundation
import SwiftData
import SwiftUI

@Observable
class MonthlySummaryViewModel {
    var selectedDate: Date = Date()
    var transactions: [Transaction] = []
    
    // Pie Chart Data
    struct CategoryData: Identifiable {
        var id = UUID()
        var category: String
        var amount: Double
        var color: Color
    }
    
    var incomeData: [CategoryData] = []
    var expenseData: [CategoryData] = []
    
    var totalIncome: Double = 0
    var totalExpense: Double = 0
    
    private let repository: TransactionRepositoryProtocol
    
    init(repository: TransactionRepositoryProtocol) {
        self.repository = repository
    }
    
    func loadData() async {
        do {
            let allTransactions = try await repository.fetchTransactions()
            
            // Seçili ayın işlemlerini filtrele
            let calendar = Calendar.current
            transactions = allTransactions.filter { 
                calendar.isDate($0.date, equalTo: selectedDate, toGranularity: .month)
            }
            
            calculateChartData()
        } catch {
            print("Veri yüklenirken hata: \(error)")
        }
    }
    
    func previousMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: -1, to: selectedDate) {
            selectedDate = newDate
            Task { await loadData() }
        }
    }
    
    func nextMonth() {
        if let newDate = Calendar.current.date(byAdding: .month, value: 1, to: selectedDate) {
            selectedDate = newDate
            Task { await loadData() }
        }
    }
    
    private func calculateChartData() {
        // Gelirler
        let incomes = transactions.filter { $0.type == .income }
        let incomeCategories = Dictionary(grouping: incomes, by: { $0.category })
        
        incomeData = incomeCategories.map { (category, transactions) in
            CategoryData(category: category, amount: transactions.reduce(0) { $0 + $1.amount }, color: .green)
        }.sorted { $0.amount > $1.amount }
        
        totalIncome = incomeData.reduce(0) { $0 + $1.amount }
        
        // Giderler
        let expenses = transactions.filter { $0.type == .expense }
        let expenseCategories = Dictionary(grouping: expenses, by: { $0.category })
        
        // Renkler için basit bir döngü veya hash kullanılabilir. Şimdilik rastgelemsi bir yapı.
        let colors: [Color] = [.red, .orange, .blue, .purple, .pink, .yellow, .cyan, .mint, .indigo, .brown]
        
        expenseData = expenseCategories.enumerated().map { (index, element) in
            CategoryData(
                category: element.key,
                amount: element.value.reduce(0) { $0 + $1.amount },
                color: colors[index % colors.count]
            )
        }.sorted { $0.amount > $1.amount }
        
        totalExpense = expenseData.reduce(0) { $0 + $1.amount }
    }
}
