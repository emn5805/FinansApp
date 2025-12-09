import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel?
    @State private var editingTransaction: Transaction? // Düzenleme için state
    @State private var showUndoToast = false
    @State private var lastDeletedBackup: HomeViewModel.TransactionBackup?
    @State private var undoTimer: Task<Void, Never>?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if let viewModel = viewModel {
                    List {
                        // Section 1: Dashboard
                        Section {
                            VStack(spacing: 24) {
                                headerView
                                
                                BalanceCard(
                                    balance: viewModel.totalBalance,
                                    income: viewModel.totalIncome,
                                    expense: viewModel.totalExpense
                                )
                                
                                GrafikKarti(data: viewModel.weeklyData)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .padding(.top)
                        }
                        
                        // Section 2: Transactions
                        Section(header: Text("Son İşlemler").font(.headline).foregroundColor(.textPrimary)) {
                            ForEach(viewModel.transactions) { transaction in
                                TransactionRow(transaction: transaction)
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                    .swipeActions(edge: .leading) {
                                        Button {
                                            editingTransaction = transaction
                                        } label: {
                                            Label("Düzenle", systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                    }
                            }
                            .onDelete { indexSet in
                                Task {
                                    for index in indexSet {
                                        let transaction = viewModel.transactions[index]
                                        // Haptic
                                        HapticManager.shared.impact(style: .medium)
                                        
                                        // Delete and Backup
                                        if let backup = await viewModel.deleteTransaction(transaction) {
                                            lastDeletedBackup = backup
                                            withAnimation {
                                                showUndoToast = true
                                            }
                                            
                                            // Timer restart
                                            undoTimer?.cancel()
                                            undoTimer = Task {
                                                try? await Task.sleep(nanoseconds: 3_000_000_000)
                                                await MainActor.run {
                                                    if !Task.isCancelled {
                                                        withAnimation {
                                                            showUndoToast = false
                                                            lastDeletedBackup = nil
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // Fab için footer boşluğu
                            Color.clear
                                .frame(height: 80)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await viewModel.loadData()
                    }
                } else {
                    ProgressView()
                }
            }
            .overlay(alignment: .bottom) {
                if showUndoToast {
                    HStack {
                        Text("İşlem silindi.")
                            .foregroundColor(.white)
                        Spacer()
                        Button("Geri Al") {
                            if let backup = lastDeletedBackup {
                                Task {
                                    await viewModel?.undoDelete(backup)
                                    withAnimation {
                                        showUndoToast = false
                                    }
                                    undoTimer?.cancel()
                                    HapticManager.shared.notification(type: .success)
                                }
                            }
                        }
                        .bold()
                        .foregroundColor(.yellow)
                    }
                    .padding()
                    .background(Color.black.opacity(0.85))
                    .cornerRadius(12)
                    .shadow(radius: 10)
                    .padding(.horizontal)
                    .padding(.bottom, 50) // Home Indicator ve varsa TabBar üstünde kalsın
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .task {
                if viewModel == nil {
                    let repo = TransactionRepository(modelContext: modelContext)
                    viewModel = HomeViewModel(repository: repo)
                }
                await viewModel?.loadData()
            }
            .sheet(item: $editingTransaction, onDismiss: {
                Task { await viewModel?.loadData() }
            }) { transaction in
                AddTransactionView(transactionToEdit: transaction)
            }
        }
    }
    
    var headerView: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Merhaba,")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                Text("Finansal Durum")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.textPrimary)
            }
            Spacer()
            // Profil ikonu veya tarih olabilir
            Image(systemName: "person.crop.circle")
                .font(.title)
                .foregroundColor(.textSecondary)
        }
        .padding(.horizontal)
    }
}

// MARK: - Alt Bileşenler (Components)
struct BalanceCard: View {
    var balance: Double
    var income: Double
    var expense: Double
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("Toplam Bakiye")
                    .font(.caption)
                    .opacity(0.8)
                Text("\(balance.formattedCurrency) ₺")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
            }
            
            HStack(spacing: 40) {
                VStack {
                    HStack {
                        Image(systemName: "arrow.down.left")
                        Text("Gelir")
                    }
                    .font(.caption)
                    .opacity(0.8)
                    Text("\(income.formattedCurrency)")
                        .font(.headline)
                }
                
                Divider()
                    .frame(height: 30)
                    .overlay(Color.white.opacity(0.3))
                
                VStack {
                    HStack {
                        Image(systemName: "arrow.up.right")
                        Text("Gider")
                    }
                    .font(.caption)
                    .opacity(0.8)
                    Text("\(expense.formattedCurrency)")
                        .font(.headline)
                }
            }
        }
        .foregroundColor(.white)
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(colors: [Color.primaryAction, Color.primaryAction.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color.primaryAction.opacity(0.3), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }
}

struct GrafikKarti: View {
    var data: [HomeViewModel.DailyTransaction]
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Son 7 Günlük Harcamalar")
                .font(.headline)
                .padding(.horizontal)
            
            Chart(data) { daily in
                BarMark(
                    x: .value("Gün", daily.date, unit: .day),
                    y: .value("Tutar", daily.amount)
                )
                .foregroundStyle(Color.secondaryAction)
                .cornerRadius(8)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                }
            }
            .frame(height: 180)
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.05), radius: 5)
            .padding(.horizontal)
        }
    }
}

struct TransactionRow: View {
    var transaction: Transaction
    
    var body: some View {
        HStack {
            // Kategori İkonu
            Circle()
                .fill(transaction.type == .income ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: CategoryIconHelper.icon(for: transaction.category))
                        .foregroundColor(transaction.type == .income ? .green : .red)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.category)
                    .font(.body)
                    .bold()
                if let note = transaction.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                } else {
                    Text(transaction.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(transaction.type == .income ? "+" : "-")\(transaction.amount.formattedCurrency) ₺")
                    .font(.headline)
                    .foregroundColor(transaction.type == .income ? .green : .red)
                
                if let method = transaction.paymentMethod {
                    Text(method.rawValue)
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}
