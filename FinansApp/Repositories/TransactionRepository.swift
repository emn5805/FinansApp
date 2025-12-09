import Foundation
import SwiftData

protocol TransactionRepositoryProtocol {
    func addTransaction(_ transaction: Transaction) async throws
    func deleteTransaction(_ transaction: Transaction) async throws
    func fetchTransactions() async throws -> [Transaction]
    func updateTransaction(_ transaction: Transaction) async throws
}

@MainActor
class TransactionRepository: TransactionRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func addTransaction(_ transaction: Transaction) async throws {
        modelContext.insert(transaction)
        try modelContext.save()
    }
    
    func deleteTransaction(_ transaction: Transaction) async throws {
        modelContext.delete(transaction)
        try modelContext.save()
    }
    
    func fetchTransactions() async throws -> [Transaction] {
        let descriptor = FetchDescriptor<Transaction>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return try modelContext.fetch(descriptor)
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        // SwiftData'da obje referansı üzerinden değişiklik yapıldığı için
        // sadece context'i kaydetmek yeterlidir.
        try modelContext.save()
    }
}
