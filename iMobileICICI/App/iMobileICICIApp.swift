import SwiftUI

@main
struct iMobileICICIApp: App {
    @StateObject private var bankVM = BankViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if bankVM.isAuthenticated {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
            .environmentObject(bankVM)
        }
    }
}
