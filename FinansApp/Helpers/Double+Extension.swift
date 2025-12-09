import Foundation

extension Double {
    var formattedCurrency: String {
        return CurrencyFormatter.shared.formatDouble(self)
    }
}
