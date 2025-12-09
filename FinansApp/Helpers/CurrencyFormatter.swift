import Foundation

class CurrencyFormatter {
    static let shared = CurrencyFormatter()
    
    private let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = "."
        f.decimalSeparator = ","
        f.maximumFractionDigits = 0 // Tam kısım için kuruş istemiyoruz burada
        f.locale = Locale(identifier: "tr_TR")
        return f
    }()
    
    private let decimalFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: "tr_TR")
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        f.groupingSeparator = "."
        f.decimalSeparator = ","
        return f
    }()
    
    func formatDouble(_ value: Double) -> String {
        return decimalFormatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
    
    func parseDouble(_ input: String) -> Double? {
        let cleanInput = input.trimmingCharacters(in: .whitespacesAndNewlines)
        // Eğer boş ise 0 döndürme, nil döndür (veya 0? Duruma göre). ViewModel nil check yapıyor.
        // Ama decimalFormatter "1.000" gibi inputs (decimalsız) kabul eder mi? Evet.
        
        if let number = decimalFormatter.number(from: cleanInput) {
            return Double(exactly: number)
        }
        
        // Fallback: Noktayı sil (binlik), virgülü nokta yap.
        // Standart "24.000,50" -> TR locale parse eder.
        // Ama olur da başarısız olursa manuel parse deneyelim:
        
        let normalized = cleanInput.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
    
    func formatInput(_ input: String) -> String {
        // 1. Virgül kontrolü
        if input.contains(",") {
            let parts = input.split(separator: ",", maxSplits: 1, omittingEmptySubsequences: false)
            
            // Sol Taraf (Tam Sayı)
            let leftPart = String(parts[0])
            let cleanLeft = leftPart.filter { "0123456789".contains($0) }
            
            // Baştaki fazla sıfırları sil (örn: 05 -> 5)
            var formattedLeft = cleanLeft
            if let number = Int(cleanLeft) {
                formattedLeft = formatter.string(from: NSNumber(value: number)) ?? cleanLeft
            } else if cleanLeft.isEmpty {
                formattedLeft = "0"
            }
            
            // Sağ Taraf (Kuruş)
            // parts[1] string olarak alıyoruz
            var formattedRight = ""
            if parts.count > 1 {
                let rightPart = String(parts[1])
                // Sadece rakamları al ve max 2 hane
                let cleanRight = rightPart.filter { "0123456789".contains($0) }
                formattedRight = String(cleanRight.prefix(2))
            }
            
            return "\(formattedLeft),\(formattedRight)"
        }
        
        // 2. Virgül yok. Nokta ile bitiyorsa (Kullanıcı decimal girmek istiyor)
        if input.hasSuffix(".") {
            let cleanInput = input.filter { "0123456789".contains($0) }
            if let number = Int(cleanInput) {
                let formatted = formatter.string(from: NSNumber(value: number)) ?? cleanInput
                return "\(formatted),"
            } else {
                return "0,"
            }
        }
        
        // 3. Normal Tam Sayı Girişi
        let cleanInput = input.filter { "0123456789".contains($0) }
        if cleanInput.isEmpty { return "" }
        
        // Baştaki sıfırları engellemek için Int'e çevirip geri string yapıyoruz
        if let number = Int(cleanInput) {
             return formatter.string(from: NSNumber(value: number)) ?? cleanInput
        }
        
        return cleanInput
    }
}
