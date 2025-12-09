import SwiftUI
import SwiftData

struct CreditCardListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: CreditCardViewModel?
    @State private var isAddingCard = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if let viewModel = viewModel {
                    if viewModel.cards.isEmpty {
                        ContentUnavailableView("Henüz Kart Eklenmemiş", systemImage: "creditcard", description: Text("Sağ üstteki + butonuna basarak kart ekleyebilirsiniz."))
                    } else {
                        VStack(spacing: 0) {
                            Text("Toplam Borç: \(viewModel.totalDebt.formattedCurrency) ₺")
                                .font(.headline)
                                .foregroundColor(.red.opacity(0.8))
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(Color.appBackground)
                                .overlay(
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundColor(Color.gray.opacity(0.1)),
                                    alignment: .bottom
                                )
                            
                            List {
                                ForEach(viewModel.cards) { card in
                                CreditCardRow(card: card)
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            viewModel.prepareForEdit(card)
                                            isAddingCard = true
                                        } label: {
                                            Label("Düzenle", systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                    }
                            }
                            .onDelete { indexSet in
                                for index in indexSet {
                                    viewModel.deleteCard(viewModel.cards[index])
                                }
                            }
                        }
                        .listStyle(.plain)
                        }
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Kredi Kartlarım")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        viewModel?.resetForm()
                        isAddingCard = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isAddingCard) {
                if let viewModel = viewModel {
                    AddCardSheet(viewModel: viewModel, isPresented: $isAddingCard)
                        .presentationDetents([.medium, .large])
                }
            }
            .task {
                if viewModel == nil {
                    viewModel = CreditCardViewModel(modelContext: modelContext)
                }
                viewModel?.loadCards()
            }
        }
    }
}

struct CreditCardRow: View {
    let card: CreditCard
    
    var body: some View {
        HStack {
            // Kart İkonu
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 50, height: 35)
                
                Image(systemName: "creditcard.fill")
                    .foregroundColor(.white.opacity(0.8))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(card.cardName)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                Text("Borç: \(card.currentDebt.formattedCurrency) ₺")
                    .font(.subheadline)
                    .foregroundColor(.red)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("Kesim: \(card.cutoffDay)")
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
                Text("Son Ödeme: \(card.paymentDueDay)")
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
                    .bold()
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3)
    }
}

struct AddCardSheet: View {
    @Bindable var viewModel: CreditCardViewModel
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Kart Bilgileri")) {
                    TextField("Kart İsmi (Örn: Bonus)", text: $viewModel.cardName)
                    
                    TextField("Güncel Borç", text: $viewModel.currentDebt)
                        .keyboardType(.decimalPad)
                        .onChange(of: viewModel.currentDebt) { oldValue, newValue in
                            let formatted = CurrencyFormatter.shared.formatInput(newValue)
                            if formatted != newValue {
                                viewModel.currentDebt = formatted
                            }
                        }
                }
                
                Section(header: Text("Tarihler")) {
                    Picker("Hesap Kesim Günü", selection: $viewModel.cutoffDay) {
                        ForEach(1...31, id: \.self) { day in
                            Text("\(day)").tag(day)
                        }
                    }
                    
                    Picker("Son Ödeme Günü", selection: $viewModel.paymentDueDay) {
                        ForEach(1...31, id: \.self) { day in
                            Text("\(day)").tag(day)
                        }
                    }
                }
                
                Button("Kaydet") {
                    if viewModel.saveCard() {
                        isPresented = false
                    }
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.primaryAction)
                .foregroundColor(.white)
                .bold()
            }
            .navigationTitle(viewModel.cardToEdit == nil ? "Yeni Kart Ekle" : "Kartı Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { isPresented = false }
                }
            }
            .alert("Hata", isPresented: $viewModel.showError) {
                Button("Tamam", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Bilinmeyen hata")
            }
        }
    }
}
