import Foundation
import SwiftData

@Observable
class AddTransactionViewModel {
    var amount: String = ""
    var category: String = "" // Dinamik olarak atanacak
    var note: String = ""
    var type: TransactionType = .expense {
        didSet {
            // Tip değişirse kategoriyi sıfırla/ilkini seç
            category = availableCategories.first ?? "Diğer"
            // Tip değişirse ödeme yöntemini nakit yapalım (giderse)
            if type == .expense {
                paymentMethod = .creditCard
            } else {
                paymentMethod = nil
            }
        }
    }
    var paymentMethod: PaymentMethod? = .creditCard // Varsayılan Kredi Kartı
    var date: Date = Date()
    var frequency: RecurringFrequency = .never
    var necessity: TransactionNecessity = .need
    var monthlyIncome: Double = 0
    var errorMessage: String?
    var showError: Bool = false
    
    // Kategori Listeleri
    private let expenseCategories = ["Market", "Ulaşım", "Yemek", "Kira", "Fatura", "Abonelikler", "Eğlence", "Sağlık", "Giyim", "Diğer"]
    private let incomeCategories = ["Maaş", "Ek Kazanç", "Yatırım", "Diğer"]
    
    var availableCategories: [String] {
        type == .income ? incomeCategories : expenseCategories
    }
    
    private let repository: TransactionRepositoryProtocol
    private var transactionToEdit: Transaction?
    
    init(repository: TransactionRepositoryProtocol, transactionToEdit: Transaction? = nil) {
        self.repository = repository
        self.transactionToEdit = transactionToEdit
        
        if let transaction = transactionToEdit {
            self.type = transaction.type // Önce tipi set et ki kategoriler güncellensin
            self.amount = CurrencyFormatter.shared.formatDouble(transaction.amount) // Var olan tutarı formatla
            self.category = transaction.category
            self.note = transaction.note ?? ""
            self.date = transaction.date
            self.frequency = transaction.frequency ?? .never
            self.necessity = transaction.necessity ?? .need
            self.paymentMethod = transaction.paymentMethod
        } else {
            self.category = expenseCategories.first ?? "Market"
        }
    }
    
    func calculateMonthlyIncome() async {
        do {
            let all = try await repository.fetchTransactions()
            let calendar = Calendar.current
            let currentMonthIncome = all.filter {
                $0.type == .income && calendar.isDate($0.date, equalTo: Date(), toGranularity: .month)
            }.reduce(0) { $0 + $1.amount }
            
            self.monthlyIncome = currentMonthIncome
        } catch {
            print("Gelir hesaplanamadı: \(error)")
        }
    }
    
    var isEditing: Bool {
        return transactionToEdit != nil
    }
    
    func save() async -> Bool {
        // TR Locale Formatında Parse
        guard let amountValue = CurrencyFormatter.shared.parseDouble(amount), amountValue > 0 else {
             print("DEBUG: Tutar gecersiz: \(amount)")
             errorMessage = "Lütfen geçerli bir tutar giriniz. (Örn: 15,50)"
             showError = true
             return false
        }
        
        return await saveTransaction(amountValue: amountValue)
    }
    
    private func saveTransaction(amountValue: Double) async -> Bool {
        do {
            if let transaction = transactionToEdit {
                // UPDATE
                transaction.amount = amountValue
                transaction.date = date
                transaction.category = category
                transaction.note = note.isEmpty ? nil : note
                transaction.type = type
                transaction.paymentMethod = paymentMethod
                transaction.frequency = frequency
                transaction.necessity = necessity
                
                try await repository.updateTransaction(transaction)
            } else {
                // CREATE
                let transaction = Transaction(
                    amount: amountValue,
                    date: date,
                    category: category,
                    note: note.isEmpty ? nil : note,
                    type: type,
                    paymentMethod: paymentMethod,
                    frequency: frequency,
                    necessity: necessity
                )
                try await repository.addTransaction(transaction)
            }
            
            print("DEBUG: Kayit/Guncelleme basarili.")
            
            // Veri güncelleme bildirimi gönder
            NotificationCenter.default.post(name: .didUpdateTransactions, object: nil)
            
            return true
        } catch {
            print("DEBUG: Kayit hatasi: \(error)")
            errorMessage = "İşlem sırasında bir hata oluştu: \(error.localizedDescription)"
            showError = true
            return false
        }
    }
}
