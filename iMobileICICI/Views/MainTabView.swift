import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var bankVM: BankViewModel
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeDashboardView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            StatementView()
                .tabItem {
                    Label("Statement", systemImage: "doc.text.fill")
                }
                .tag(1)

            PayTransferView()
                .tabItem {
                    Label("Pay & UPI", systemImage: "indianrupeesign.circle.fill")
                }
                .tag(2)

            CardsServicesView()
                .tabItem {
                    Label("Cards", systemImage: "creditcard.fill")
                }
                .tag(3)
        }
        .tint(ICICITheme.orange)
    }
}
