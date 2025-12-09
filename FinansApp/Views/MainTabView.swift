import SwiftUI

enum Tab {
    case home
    case cards
    case summary
    case subscriptions
}

struct MainTabView: View {
    @State private var selectedTab: Tab = .home
    @State private var isAddingTransaction = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Main Content
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .cards:
                    CreditCardListView()
                case .summary:
                     MonthlySummaryView()
                case .subscriptions:
                     SubscriptionsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Tab Bar
            HStack {
                // Home Button
                Button(action: { selectedTab = .home }) {
                    VStack {
                        Image(systemName: "house.fill")
                            .font(.title2)
                        Text("Ana Sayfa")
                            .font(.caption2)
                    }
                    .foregroundColor(selectedTab == .home ? .primaryAction : .textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Summary Button
                Button(action: { selectedTab = .summary }) {
                    VStack {
                        Image(systemName: "chart.pie.fill")
                            .font(.title2)
                        Text("Özet")
                            .font(.caption2)
                    }
                    .foregroundColor(selectedTab == .summary ? .primaryAction : .textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Subscriptions Button
                Button(action: { selectedTab = .subscriptions }) {
                    VStack {
                        Image(systemName: "repeat")
                            .font(.title2)
                        Text("Abonelik")
                            .font(.caption2)
                    }
                    .foregroundColor(selectedTab == .subscriptions ? .primaryAction : .textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Cards Button
                Button(action: { selectedTab = .cards }) {
                    VStack {
                        Image(systemName: "creditcard.fill")
                            .font(.title2)
                        Text("Kartlar")
                            .font(.caption2)
                    }
                    .foregroundColor(selectedTab == .cards ? .primaryAction : .textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.top, 12)
            .padding(.bottom, 34) // Safe Area
            .background(
                Color.cardBackground
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: -5)
            )
            
            // FAB (Floating Action Button)
            if selectedTab != .subscriptions && selectedTab != .cards {
                Button(action: { isAddingTransaction = true }) {
                    ZStack {
                        Circle()
                            .fill(Color.primaryAction)
                            .frame(width: 60, height: 60)
                            .shadow(color: Color.primaryAction.opacity(0.4), radius: 10, x: 0, y: 5)
                        
                        Image(systemName: "plus")
                            .font(.title)
                            .foregroundColor(.white)
                    }
                }
                .offset(y: -90) // TabBar'ın oldukça üzerinde dursun
            }
        }
        .edgesIgnoringSafeArea(.bottom)
        .sheet(isPresented: $isAddingTransaction) {
            AddTransactionView()
        }
    }
}
