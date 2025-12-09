import SwiftUI

struct AddSubscriptionView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    var viewModel: SubscriptionViewModel
    
    @State private var name: String = ""
    @State private var price: String = ""
    @State private var renewalDate: Date = Date()
    @State private var icon: String = "creditcard.fill"
    
    // Basit İkon Seçici (Örnek)
    let icons = ["creditcard.fill", "music.note", "play.tv.fill", "gamecontroller.fill", "cloud.fill", "cart.fill", "phone.fill", "house.fill"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Abonelik Detayları")) {
                    TextField("Abonelik Adı (örn. Netflix)", text: $name)
                    
                    HStack {
                        Text("₺")
                            .foregroundColor(.secondary)
                        TextField("Tutar", text: $price)
                            .keyboardType(.decimalPad)
                            .onChange(of: price) { oldValue, newValue in
                                HapticManager.shared.impact(style: .light)
                                let formatted = CurrencyFormatter.shared.formatInput(newValue)
                                if formatted != newValue {
                                    price = formatted
                                }
                            }
                    }
                    
                    DatePicker("Yenilenme Tarihi", selection: $renewalDate, displayedComponents: .date)
                }
                
                Section(header: Text("İkon Seç")) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))]) {
                        ForEach(icons, id: \.self) { iconName in
                            Button(action: {
                                self.icon = iconName
                                HapticManager.shared.impact(style: .medium)
                            }) {
                                Image(systemName: iconName)
                                    .font(.title2)
                                    .padding(10)
                                    .background(self.icon == iconName ? Color.blue.opacity(0.2) : Color.clear)
                                    .clipShape(Circle())
                                    .foregroundColor(self.icon == iconName ? .blue : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Abonelik Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        saveSubscription()
                    }
                    .disabled(name.isEmpty || price.isEmpty)
                }
            }
        }
    }
    
    func saveSubscription() {
        var finalAmount: Double? = CurrencyFormatter.shared.parseDouble(price)
        
        // Fallback: Eğer standart parser hata verirse, basitçe virgülü nokta yapıp dene
        if finalAmount == nil {
            let cleanup = price.replacingOccurrences(of: ",", with: ".")
            let digitsAndDot = cleanup.filter { "0123456789.".contains($0) }
            finalAmount = Double(digitsAndDot)
        }
        
        guard let priceValue = finalAmount else { return }
        
        viewModel.addSubscription(
            name: name,
            price: priceValue,
            renewalDate: renewalDate,
            icon: icon
        )
        
        HapticManager.shared.notification(type: .success)
        dismiss()
    }
}
