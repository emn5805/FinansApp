import SwiftUI
import SwiftData

struct OpportunityCostView: View {
    let transactionAmount: Double
    let monthlyIncome: Double
    
    var chickenAmount: Double {
        OpportunityCostCalculator.calculateChickenEquivalent(amount: transactionAmount)
    }
    
    var workHours: Double {
        OpportunityCostCalculator.calculateWorkHours(amount: transactionAmount, monthlyIncome: monthlyIncome)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Alternatif Maliyet")
                .font(.headline)
                .foregroundColor(.orange)
            
            HStack(spacing: 16) {
                // Chicken Card
                HStack {
                    Text("🍗")
                        .font(.title)
                    VStack(alignment: .leading) {
                        Text(String(format: "%.1f kg", chickenAmount))
                            .font(.headline)
                        Text("Tavuk Göğsü")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(12)
                
                // Work Hours Card
                if monthlyIncome > 0 {
                    HStack {
                        Text("⏳")
                            .font(.title)
                        VStack(alignment: .leading) {
                            Text(String(format: "%.1f saat", workHours))
                                .font(.headline)
                            Text("Çalışma")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                }
            }
            
            Text("Bu harcamayı yaparken bunları göz önünde bulundur.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3)
    }
}
