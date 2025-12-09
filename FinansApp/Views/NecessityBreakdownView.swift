import SwiftUI
import SwiftData

struct NecessityBreakdownView: View {
    let transactions: [Transaction]
    
    var needTotal: Double {
        transactions.filter { ($0.necessity ?? .need) == .need && $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    var wantTotal: Double {
        transactions.filter { ($0.necessity ?? .need) == .want && $0.type == .expense }.reduce(0) { $0 + $1.amount }
    }
    
    var totalExpense: Double {
        needTotal + wantTotal
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Akıllı Harcama Analizi")
                .font(.headline)
                .foregroundColor(.textPrimary)
            
            if totalExpense > 0 {
                VStack(spacing: 12) {
                    // Progress Bar
                    GeometryReader { geo in
                        HStack(spacing: 0) {
                            // Need Segment
                            Rectangle()
                                .fill(Color.green.opacity(0.8))
                                .frame(width: geo.size.width * CGFloat(needTotal / totalExpense))
                            
                            // Want Segment
                            Rectangle()
                                .fill(Color.orange.opacity(0.8))
                                .frame(width: geo.size.width * CGFloat(wantTotal / totalExpense))
                        }
                    }
                    .frame(height: 12)
                    .clipShape(Capsule())
                    
                    // Legend & Totals
                    HStack {
                        VStack(alignment: .leading) {
                            HStack {
                                Circle().fill(Color.green.opacity(0.8)).frame(width: 8, height: 8)
                                Text("İhtiyaç")
                                    .font(.caption)
                                    .foregroundColor(.textSecondary)
                            }
                            Text("\(needTotal.formattedCurrency) ₺")
                                .font(.subheadline)
                                .bold()
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            HStack {
                                Circle().fill(Color.orange.opacity(0.8)).frame(width: 8, height: 8)
                                Text("İstek")
                                    .font(.caption)
                                    .foregroundColor(.textSecondary)
                            }
                            Text("\(wantTotal.formattedCurrency) ₺")
                                .font(.subheadline)
                                .bold()
                        }
                    }
                }
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.05), radius: 3)
            } else {
                Text("Analiz için harcama verisi bekleniyor...")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }
}
