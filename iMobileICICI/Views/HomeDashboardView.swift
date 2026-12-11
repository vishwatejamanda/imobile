import SwiftUI

struct HomeDashboardView: View {
    @EnvironmentObject private var bankVM: BankViewModel
    @Binding var selectedTab: Int
    @State private var showCopiedToast = false
    @State private var selectedContact: QuickPayContact?
    @State private var showTransferSheet = false
    @State private var selectedTransaction: BankTransaction?

    private let serviceItems: [(title: String, icon: String, color: Color, targetTab: Int)] = [
        ("Fund Transfer", "arrow.left.arrow.right.circle.fill", ICICITheme.orange, 2),
        ("BHIM UPI", "qrcode.viewfinder", ICICITheme.burgundy, 2),
        ("Passbook", "doc.text.magnifyingglass", ICICITheme.deepOrange, 1),
        ("Bill Pay", "bolt.fill", Color(red: 0.15, green: 0.45, blue: 0.78), 2),
        ("Cards", "creditcard.fill", ICICITheme.burgundy, 3),
        ("Deposits", "indianrupeesign.circle.fill", ICICITheme.creditGreen, 3),
        ("FASTag", "car.fill", ICICITheme.orange, 3),
        ("More", "square.grid.2x2.fill", ICICITheme.textSecondary, 3)
    ]

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                ICICITheme.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        topHeader
                        accountSummaryCard
                        upiStrip
                        quickPaySection
                        servicesGrid
                        recentTransactionsSection
                    }
                    .padding(.bottom, 24)
                }

                if showCopiedToast {
                    Text("Account number copied")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.8))
                        .clipShape(Capsule())
                        .padding(.top, 12)
                        .transition(.opacity)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showTransferSheet) {
                PayTransferView(preselectedContact: selectedContact)
                    .environmentObject(bankVM)
            }
            .sheet(item: $selectedTransaction) { tx in
                TransactionDetailSheet(transaction: tx)
            }
        }
    }

    private var topHeader: some View {
        HStack(spacing: 12) {
            ICICIBadgeLogo(size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text("Namaste, \(bankVM.profile.shortName)")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("Last login: Today, iMobile Pay")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.85))
            }
            Spacer()
            Button {
                bankVM.logout()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Logout")
                }
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.18))
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 22)
        .background(
            ICICITheme.headerGradient
                .clipShape(RoundedCorner(radius: 22, corners: [.bottomLeft, .bottomRight]))
                .ignoresSafeArea(edges: .top)
        )
    }

    private var accountSummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(bankVM.profile.accountType.uppercased())
                        .font(.caption2.bold())
                        .foregroundColor(.white.opacity(0.85))
                    Text("A/C: \(bankVM.profile.accountNumber)")
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                        .foregroundColor(.white)
                }
                Spacer()
                Button {
                    UIPasteboard.general.string = bankVM.profile.accountNumber
                    withAnimation { showCopiedToast = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                        withAnimation { showCopiedToast = false }
                    }
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.white.opacity(0.18))
                        .clipShape(Circle())
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Available Balance")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
                HStack(spacing: 10) {
                    Text(bankVM.showBalance ? ICICITheme.formatINR(bankVM.currentBalance) : "₹ ••••••")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            bankVM.showBalance.toggle()
                        }
                    } label: {
                        Image(systemName: bankVM.showBalance ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    selectedTab = 1
                } label: {
                    Label("Statement", systemImage: "list.bullet.rectangle")
                        .font(.caption.bold())
                        .foregroundColor(ICICITheme.burgundy)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    selectedContact = nil
                    showTransferSheet = true
                } label: {
                    Label("Send Money", systemImage: "paperplane.fill")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Color.white.opacity(0.22))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(18)
        .background(ICICITheme.cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: ICICITheme.burgundy.opacity(0.22), radius: 10, y: 5)
        .padding(.horizontal, 16)
        .padding(.top, -10)
    }

    private var upiStrip: some View {
        HStack {
            Image(systemName: "qrcode")
                .font(.title3)
                .foregroundColor(ICICITheme.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("My UPI ID")
                    .font(.caption2)
                    .foregroundColor(ICICITheme.textSecondary)
                Text(bankVM.profile.upiId)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(ICICITheme.textPrimary)
            }
            Spacer()
            Button {
                selectedTab = 2
            } label: {
                Text("Scan & Pay")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(ICICITheme.orange)
                    .clipShape(Capsule())
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(ICICITheme.subtleBorder, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var quickPaySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Pay Contacts")
                .font(.subheadline.bold())
                .foregroundColor(ICICITheme.textPrimary)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(bankVM.quickContacts) { contact in
                        Button {
                            selectedContact = contact
                            showTransferSheet = true
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    Circle()
                                        .fill(ICICITheme.softOrangeTint)
                                        .frame(width: 50, height: 50)
                                    Text(contact.initials)
                                        .font(.subheadline.bold())
                                        .foregroundColor(ICICITheme.burgundy)
                                }
                                Text(contact.name)
                                    .font(.caption2.weight(.medium))
                                    .foregroundColor(ICICITheme.textPrimary)
                                    .lineLimit(1)
                            }
                            .frame(width: 68)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var servicesGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Banking & Services")
                .font(.subheadline.bold())
                .foregroundColor(ICICITheme.textPrimary)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 14) {
                ForEach(serviceItems, id: \.title) { item in
                    Button {
                        selectedTab = item.targetTab
                    } label: {
                        VStack(spacing: 7) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(item.color.opacity(0.12))
                                    .frame(width: 46, height: 46)
                                Image(systemName: item.icon)
                                    .font(.title3)
                                    .foregroundColor(item.color)
                            }
                            Text(item.title)
                                .font(.caption2.weight(.medium))
                                .foregroundColor(ICICITheme.textPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(ICICITheme.subtleBorder, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Recent Transactions")
                    .font(.subheadline.bold())
                    .foregroundColor(ICICITheme.textPrimary)
                Spacer()
                Button("View All (\(bankVM.transactions.count))") {
                    selectedTab = 1
                }
                .font(.caption.bold())
                .foregroundColor(ICICITheme.orange)
            }

            VStack(spacing: 0) {
                ForEach(Array(bankVM.transactions.prefix(5).enumerated()), id: \.element.id) { index, tx in
                    Button {
                        selectedTransaction = tx
                    } label: {
                        TransactionRowView(transaction: tx)
                    }
                    if index < min(4, bankVM.transactions.count - 1) {
                        Divider()
                            .padding(.leading, 54)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(ICICITheme.subtleBorder, lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
    }
}
