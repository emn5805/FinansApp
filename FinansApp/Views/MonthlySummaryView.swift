import SwiftUI
import SwiftData
import Charts

struct MonthlySummaryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: MonthlySummaryViewModel?
    @State private var selectedType: TransactionType = .expense
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if let viewModel = viewModel {
                    VStack(spacing: 0) {
                        // Header (Ay ve Toggle)
                        VStack(spacing: 20) {
                            // Ay Seçici
                            HStack {
                                Button(action: viewModel.previousMonth) {
                                    Image(systemName: "chevron.left")
                                        .foregroundColor(.textPrimary)
                                }
                                Spacer()
                                Text(viewModel.selectedDate.formatted(.dateTime.month(.wide).year()).uppercased())
                                    .font(.headline)
                                    .kerning(1.2)
                                    .foregroundColor(.textPrimary)
                                Spacer()
                                Button(action: viewModel.nextMonth) {
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.textPrimary)
                                }
                            }
                            .padding(.horizontal)
                            
                            // Gelir/Gider Toggle
                            HStack(spacing: 12) {
                                TypeButton(type: .expense, selectedType: $selectedType)
                                TypeButton(type: .income, selectedType: $selectedType)
                            }
                            .padding(.horizontal)
                        }
                        .padding(.top, 10)
                        
                        ScrollView {
                            VStack(spacing: 24) { // 32 -> 24 fit
                                // Chart Area
                                ZStack {
                                    let activeData = selectedType == .expense ? viewModel.expenseData : viewModel.incomeData
                                    let activeTotal = selectedType == .expense ? viewModel.totalExpense : viewModel.totalIncome
                                    
                                    if activeData.isEmpty {
                                        Text("Bu ay veri yok")
                                            .foregroundColor(.textSecondary)
                                            .padding(40)
                                    } else {
                                        Chart(activeData) { item in
                                            SectorMark(
                                                angle: .value("Tutar", item.amount),
                                                innerRadius: .ratio(0.65), // Donut
                                                angularInset: 2
                                            )
                                            .foregroundStyle(item.color)
                                            .cornerRadius(4)
                                            .annotation(position: .overlay) {
                                                let percentage = (item.amount / activeTotal) * 100
                                                if percentage > 5 { // %5'ten küçükse gösterme, sığmaz
                                                    Text(String(format: "%%%.0f", percentage))
                                                        .font(.caption2)
                                                        .bold()
                                                        .foregroundColor(.white)
                                                        .shadow(color: .black.opacity(0.3), radius: 2)
                                                }
                                            }
                                        }
                                        .frame(height: 240) // 280 -> 240
                                        .chartBackground { proxy in
                                            VStack(spacing: 4) {
                                                Image(systemName: selectedType == .expense ? "cart" : "arrow.down.left")
                                                    .font(.title2)
                                                    .foregroundColor(.white)
                                                    .padding(12)
                                                    .background(Circle().fill(selectedType == .expense ? Color.red.opacity(0.8) : Color.green.opacity(0.8)))
                                                
                                                Text(activeTotal > 0 ? "100%" : "0%")
                                                    .font(.caption)
                                                    .foregroundColor(.textSecondary)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                
                                // Category List
                                VStack(alignment: .leading, spacing: 20) {
                                    let title = selectedType == .expense ? "Giderler by Category" : "Gelirler by Category"
                                    
                                    // El yazısı stilinde başlık (Sistem fontu ile simüle)
                                    Text(selectedType == .expense ? "Giderler" : "Gelirler")
                                        .font(.system(size: 32, weight: .light, design: .serif))
                                        .italic()
                                        .foregroundColor(.textPrimary)
                                        .padding(.leading)
                                    
                                    
                                    let activeData = selectedType == .expense ? viewModel.expenseData : viewModel.incomeData
                                    let activeTotal = selectedType == .expense ? viewModel.totalExpense : viewModel.totalIncome
                                    
                                    LazyVStack(spacing: 0) {
                                        ForEach(activeData) { item in
                                            CategoryRow(item: item, total: activeTotal)
                                            
                                            // Divider (Last item hariç)
                                            if item.id != activeData.last?.id {
                                                Divider()
                                                    .padding(.leading, 60)
                                            }
                                        }
                                    }
                                }
                                
                                // Smart Analysis (Yeni Eklenen Modüller)
                                if selectedType == .expense {
                                    VStack(spacing: 20) {
                                        NecessityBreakdownView(transactions: viewModel.transactions)
                                        LatteFactorView(transactions: viewModel.transactions)
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.bottom, 40)
                            .padding(.top, 20)
                        }
                    }
                    .refreshable {
                        await viewModel.loadData()
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationBarHidden(true) // Kendi header'ımızı kullanıyoruz
            .task {
                if viewModel == nil {
                    let repo = TransactionRepository(modelContext: modelContext)
                    viewModel = MonthlySummaryViewModel(repository: repo)
                }
                await viewModel?.loadData()
            }
        }
    }
}

// MARK: - Components

struct TypeButton: View {
    let type: TransactionType
    @Binding var selectedType: TransactionType
    
    var isSelected: Bool { selectedType == type }
    
    var body: some View {
        Button(action: {
            withAnimation(.spring()) {
                selectedType = type
            }
        }) {
            HStack {
                Image(systemName: type == .expense ? "cart" : "arrow.down.left")
                Text(type.rawValue.uppercased())
                    .font(.caption)
                    .bold()
            }
            .foregroundColor(isSelected ? (type == .expense ? .red : .green) : .textSecondary)
            .padding(.vertical, 12)
            .padding(.horizontal, 24)
            .background(
                Capsule()
                    .stroke(isSelected ? (type == .expense ? Color.red.opacity(0.3) : Color.green.opacity(0.3)) : Color.gray.opacity(0.2), lineWidth: 1)
                    .background(isSelected ? (type == .expense ? Color.red.opacity(0.05) : Color.green.opacity(0.05)) : Color.clear)
            )
        }
    }
}

struct CategoryRow: View {
    let item: MonthlySummaryViewModel.CategoryData
    let total: Double
    
    var percentage: Double {
        return total > 0 ? (item.amount / total) * 100 : 0
    }
    
    var body: some View {
        HStack(spacing: 12) { // 16 -> 12
            // Icon Background
            ZStack {
                Circle()
                    .fill(item.color.opacity(0.2))
                    .frame(width: 40, height: 40) // 48 -> 40
                
                // Icon (Simulated logic based on category name)
                Image(systemName: iconForCategory(item.category))
                    .foregroundColor(item.color)
                    .font(.callout) // body -> callout
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.category)
                    .font(.body)
                    .foregroundColor(.textPrimary)
                
                // Progress Bar Background
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 4)
                        
                        Capsule()
                            .fill(item.color)
                            .frame(width: geo.size.width * CGFloat(percentage / 100), height: 4)
                    }
                }
                .frame(height: 4)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(item.amount.formattedCurrency) ₺")
                    .font(.body)
                    .bold()
                    .foregroundColor(.textPrimary)
                
                Text("%\(percentage, specifier: "%.1f")")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding()
    }
    
    func iconForCategory(_ category: String) -> String {
        switch category {
        case "Market": return "basket"
        case "Ulaşım": return "car"
        case "Yemek": return "fork.knife"
        case "Kira": return "house"
        case "Fatura": return "doc.text"
        case "Abonelikler": return "repeat"
        case "Eğlence": return "gamecontroller"
        case "Sağlık": return "cross.case"
        case "Giyim": return "tshirt"
        case "Maaş": return "banknote"
        case "Ek Kazanç": return "star"
        case "Yatırım": return "chart.bar"
        default: return "tag"
        }
    }
}
