import SwiftUI
import SwiftData

struct LatteFactorView: View {
    let transactions: [Transaction]
    let threshold: Double = 150.0
    
    var microTransactions: [Transaction] {
        transactions.filter { $0.type == .expense && $0.amount < threshold }
    }
    
    var totalAmount: Double {
        microTransactions.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        if totalAmount > 0 {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title2)
                    .foregroundColor(.yellow)
                    .padding(10)
                    .background(Color.yellow.opacity(0.1))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Mikro Harcamalar (Latte Factor)")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                    
                    Text("Ufak tefek görünen harcamaların bu ay toplam **\(totalAmount.formattedCurrency) ₺** tuttu! Dikkat et, küçük delikler büyük gemileri batırır.")
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .lineLimit(nil)
                }
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 3)
        }
    }
}
