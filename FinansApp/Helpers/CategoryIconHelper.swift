import Foundation

struct CategoryIconHelper {
    static func icon(for category: String) -> String {
        switch category {
        case "Market": return "basket.fill"
        case "Ulaşım": return "car.fill"
        case "Yemek": return "fork.knife"
        case "Kira": return "house.fill"
        case "Fatura": return "doc.text.fill"
        case "Abonelikler": return "repeat"
        case "Eğlence": return "gamecontroller.fill"
        case "Sağlık": return "cross.case.fill"
        case "Giyim": return "tshirt.fill"
        case "Maaş": return "banknote.fill"
        case "Ek Kazanç": return "star.fill"
        case "Yatırım": return "chart.bar.fill"
        case "Eğitim": return "book.fill"
        case "Tatil": return "airplane"
        case "Teknoloji": return "desktopcomputer"
        default: return "tag.fill"
        }
    }
}
