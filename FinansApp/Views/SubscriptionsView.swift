import SwiftUI
import SwiftData

struct SubscriptionsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SubscriptionViewModel?
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                if let viewModel = viewModel {
                    List {
                        // Section A: Özet Kartı
                        Section {
                            VStack(spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Aylık Toplam")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.8))
                                        Text("\(viewModel.totalMonthlyCost.formattedCurrency) ₺")
                                            .font(.system(size: 32, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing) {
                                        Text("\(viewModel.activeSubscriptionCount) Abonelik")
                                            .font(.caption)
                                            .padding(6)
                                            .background(Color.white.opacity(0.2))
                                            .cornerRadius(6)
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                Divider().overlay(Color.white.opacity(0.2))
                                
                                HStack {
                                    Text("Yıllık Tahmini")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.8))
                                    Spacer()
                                    Text("\(viewModel.annualEstimatedCost.formattedCurrency) ₺")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(20)
                            .background(
                                LinearGradient(colors: [Color.blue, Color.purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .cornerRadius(20)
                            .shadow(radius: 10)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                            .padding(.bottom, 20)
                        }
                        
                        // Section B: Abonelik Listesi
                        Section(header: Text("Aboneliklerim").font(.headline)) {
                            ForEach(viewModel.subscriptions) { sub in
                                HStack(spacing: 12) {
                                    // İkon
                                    Image(systemName: sub.icon)
                                        .font(.title3)
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
                                        .background(Color.gray.opacity(0.2))
                                        .clipShape(Circle())
                                    
                                    // Bilgi
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(sub.name)
                                            .font(.body)
                                            .bold()
                                            .foregroundColor(.textPrimary)
                                        
                                        Text(viewModel.renewalText(for: sub.renewalDate))
                                            .font(.caption2)
                                            .foregroundColor(viewModel.isUrgent(for: sub.renewalDate) ? .red : .textSecondary)
                                            .bold(viewModel.isUrgent(for: sub.renewalDate))
                                    }
                                    
                                    Spacer()
                                    
                                    // Fiyat
                                    Text("\(sub.price.formattedCurrency) ₺")
                                        .font(.callout)
                                        .bold()
                                        .foregroundColor(.textPrimary)
                                }
                                .padding(.vertical, 6)
                                .listRowBackground(viewModel.isUrgent(for: sub.renewalDate) ? Color.red.opacity(0.05) : Color.cardBackground)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) {
                                        viewModel.deleteSubscription(sub)
                                        HapticManager.shared.notification(type: .success)
                                    } label: {
                                        Label("Sil", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden) 
                    .refreshable {
                        viewModel.fetchSubscriptions()
                    }
                } else {
                    ProgressView()
                }
            }
            .navigationTitle("Abonelikler")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: {
                        showingAddSheet = true
                        HapticManager.shared.impact(style: .medium)
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                if let viewModel = viewModel {
                    AddSubscriptionView(viewModel: viewModel)
                        .presentationDetents([.medium, .large])
                }
            }
            .task {
                if viewModel == nil {
                    viewModel = SubscriptionViewModel(modelContext: modelContext)
                }
            }
        }
    }
}
