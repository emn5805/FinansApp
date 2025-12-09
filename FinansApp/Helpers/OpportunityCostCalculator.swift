import Foundation

struct OpportunityCostCalculator {
    static let chickenPricePerKg: Double = 250.0
    static let standardWorkHours: Double = 160.0
    
    static func calculateChickenEquivalent(amount: Double) -> Double {
        return amount / chickenPricePerKg
    }
    
    static func calculateWorkHours(amount: Double, monthlyIncome: Double) -> Double {
        guard monthlyIncome > 0 else { return 0 }
        let hourlyRate = monthlyIncome / standardWorkHours
        return amount / hourlyRate
    }
}
