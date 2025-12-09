import SwiftUI
import SwiftData

struct AddTransactionView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AddTransactionViewModel?
    @FocusState private var isAmountFocused: Bool
    var transactionToEdit: Transaction? // Düzenlenecek işlem
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.cardBackground.ignoresSafeArea()
                
                if let viewModel = viewModel {
                    VStack(spacing: 0) {
                        ScrollView {
                            VStack(spacing: 24) {
                                // İşlem Türü Seçici
                                Picker("Transaction Type", selection: Bindable(viewModel).type) {
                                    ForEach(TransactionType.allCases, id: \.self) { type in
                                        Text(type.rawValue).tag(type)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .padding(.horizontal)
                                .padding(.top, 20)
                                .onChange(of: viewModel.type) {
                                    HapticManager.shared.impact(style: .light)
                                }
                                
                                // Ödeme Yöntemi Seçici (Sadece Gider İçin)
                                if viewModel.type == .expense {
                                    Picker("Payment Method", selection: Bindable(viewModel).paymentMethod) {
                                        ForEach(PaymentMethod.allCases, id: \.self) { method in
                                            Text(method.rawValue).tag(method as PaymentMethod?)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                    .padding(.horizontal)
                                }
                                
                                // Tutar Girişi
                                VStack(spacing: 10) {
                                    Text("Tutar Girin")
                                        .font(.caption)
                                        .foregroundColor(.textSecondary)
                                    
                                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                                        Text("₺")
                                            .font(.system(size: 40, weight: .bold))
                                            .foregroundColor(.textSecondary)
                                        
                                        TextField("0", text: Bindable(viewModel).amount)
                                            .keyboardType(.decimalPad)
                                            .font(.system(size: 70, weight: .bold, design: .rounded))
                                            .multilineTextAlignment(.center)
                                            .focused($isAmountFocused)
                                            .foregroundColor(viewModel.type == .income ? .green : .primary)
                                            .onChange(of: viewModel.amount) { oldValue, newValue in
                                                HapticManager.shared.impact(style: .light)
                                                let formatted = CurrencyFormatter.shared.formatInput(newValue)
                                                if formatted != newValue {
                                                    viewModel.amount = formatted
                                                }
                                            }
                                    }
                                }
                                .padding(.vertical, 20)
                                
                                // İhtiyaç / İstek Seçimi (Sadece Gider İçin)
                                if viewModel.type == .expense {
                                    Picker("Necessity", selection: Bindable(viewModel).necessity) {
                                        ForEach(TransactionNecessity.allCases, id: \.self) { necessity in
                                            Text(necessity.rawValue).tag(necessity)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                    .padding(.horizontal)
                                }
                                
                                // Tarih ve Tekrar Seçimi
                                VStack(spacing: 16) {
                                    HStack {
                                        Image(systemName: "calendar")
                                            .foregroundColor(.primaryAction)
                                        DatePicker("Tarih", selection: Bindable(viewModel).date, displayedComponents: .date)
                                            .labelsHidden()
                                        
                                        Spacer()
                                        
                                        Picker("Sıklık", selection: Bindable(viewModel).frequency) {
                                            ForEach(RecurringFrequency.allCases, id: \.self) { freq in
                                                Text(freq.rawValue).tag(freq as RecurringFrequency)
                                            }
                                        }
                                        .pickerStyle(.menu)
                                        .accentColor(.primaryAction)
                                    }
                                    .padding()
                                    .background(Color.cardBackground)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.05), radius: 5)
                                    .padding(.horizontal)
                                }
                                
                                // Kategori Seçimi
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Kategori")
                                        .font(.headline)
                                        .padding(.horizontal)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(viewModel.availableCategories, id: \.self) { category in
                                                Button(action: {
                                                    viewModel.category = category
                                                    HapticManager.shared.impact(style: .light)
                                                }) {
                                                    Text(category)
                                                        .font(.subheadline)
                                                        .bold()
                                                        .padding(.vertical, 12)
                                                        .padding(.horizontal, 20)
                                                        .background(viewModel.category == category ? Color.primaryAction : Color.cardBackground)
                                                        .foregroundColor(viewModel.category == category ? .white : .textPrimary)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: 20)
                                                                .stroke(Color.primaryAction.opacity(0.3), lineWidth: 1)
                                                        )
                                                        .clipShape(RoundedRectangle(cornerRadius: 20))
                                                        .shadow(color: viewModel.category == category ? Color.primaryAction.opacity(0.4) : Color.clear, radius: 5, x: 0, y: 3)
                                                }
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                }
                                
                                // Not Alanı
                                TextField("Not ekle (İsteğe bağlı)", text: Bindable(viewModel).note)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                            }
                            .padding(.bottom, 20)
                        }
                        
                        // Kaydet Butonu (Sabit Alt)
                        ZStack {
                            Color.cardBackground.ignoresSafeArea(edges: .bottom)
                                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: -5)
                            
                            Button(action: {
                                Task {
                                    if await viewModel.save() {
                                        HapticManager.shared.notification(type: .success)
                                        dismiss()
                                    } else {
                                        HapticManager.shared.notification(type: .error)
                                    }
                                }
                            }) {
                                Text(viewModel.isEditing ? "Güncelle" : "Kaydet")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.primaryAction)
                                    .cornerRadius(16)
                                    .shadow(color: Color.primaryAction.opacity(0.4), radius: 10, x: 0, y: 5)
                            }
                            .padding(.horizontal)
                            .padding(.top, 10)
                            .padding(.bottom, 10) // Klavye açılınca otomatik yukarı kaysın diye safe area
                        }
                        .frame(height: 80)
                    }
                    .alert("Hata", isPresented: Bindable(viewModel).showError) {
                        Button("Tamam", role: .cancel) { }
                    } message: {
                        Text(viewModel.errorMessage ?? "Bilinmeyen bir hata oluştu.")
                    }
                } else {
                    ProgressView()
                }
            }
            .onTapGesture {
                isAmountFocused = false
            }
            .navigationTitle(viewModel?.isEditing == true ? "İşlemi Düzenle" : "Harcama Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .keyboard) {
                    Spacer()
                    Button("Bitti") {
                        isAmountFocused = false
                    }
                }
                
                ToolbarItem(placement: .topBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .task {
                        if viewModel == nil {
                            let repo = TransactionRepository(modelContext: modelContext)
                            viewModel = AddTransactionViewModel(repository: repo, transactionToEdit: transactionToEdit)
                        }
                        await viewModel?.calculateMonthlyIncome()
                        // Klavye açılsın
                        try? await Task.sleep(nanoseconds: 500_000_000)
                        isAmountFocused = true
                    }
            }
        }
    }
