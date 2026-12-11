import SwiftUI

struct StatementView: View {
    @EnvironmentObject private var bankVM: BankViewModel
    @State private var searchText: String = ""
    @State private var selectedChannel: TransactionChannel? = nil
    @State private var selectedType: TransactionType? = nil
    @State private var selectedTransaction: BankTransaction?

    private var filteredTransactions: [BankTransaction] {
        bankVM.transactions.filter { tx in
            let matchesChannel = selectedChannel == nil || tx.channel == selectedChannel
            let matchesType = selectedType == nil || tx.type == selectedType
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty ||
                tx.title.localizedCaseInsensitiveContains(query) ||
                tx.remarks.localizedCaseInsensitiveContains(query) ||
                tx.date.localizedCaseInsensitiveContains(query)
            return matchesChannel && matchesType && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                statementHeader

                VStack(spacing: 10) {
                    searchBar
                    channelFilterBar
                }
                .padding(.vertical, 10)
                .background(ICICITheme.warmBackground)

                if filteredTransactions.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(ICICITheme.textSecondary)
                        Text("No matching transactions")
                            .font(.headline)
                            .foregroundColor(ICICITheme.textPrimary)
                        Text("Try clearing your search or channel filter.")
                            .font(.caption)
                            .foregroundColor(ICICITheme.textSecondary)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(filteredTransactions) { tx in
                            Button {
                                selectedTransaction = tx
                            } label: {
                                TransactionRowView(transaction: tx)
                            }
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.white)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(ICICITheme.warmBackground.ignoresSafeArea())
            .navigationBarHidden(true)
            .sheet(item: $selectedTransaction) { tx in
                TransactionDetailSheet(transaction: tx)
            }
        }
    }

    private var statementHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Account Statement")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    Text("A/C \(bankVM.profile.accountNumber) • \(bankVM.profile.statementPeriod)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Text("\(filteredTransactions.count) txns")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.2))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current Balance")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                    Text(ICICITheme.formatINR(bankVM.currentBalance))
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("IFSC")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                    Text(bankVM.profile.ifscCode)
                        .font(.caption.bold().monospaced())
                        .foregroundColor(.white)
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.14))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(16)
        .background(ICICITheme.headerGradient)
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(ICICITheme.textSecondary)
            TextField("Search payee, UPI ID, NEFT, date...", text: $searchText)
                .font(.subheadline)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(ICICITheme.textSecondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(ICICITheme.subtleBorder, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var channelFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All", isSelected: selectedType == nil && selectedChannel == nil) {
                    selectedType = nil
                    selectedChannel = nil
                }
                filterChip(title: "Credit", isSelected: selectedType == .credit) {
                    selectedType = selectedType == .credit ? nil : .credit
                }
                filterChip(title: "Debit", isSelected: selectedType == .debit) {
                    selectedType = selectedType == .debit ? nil : .debit
                }
                ForEach(TransactionChannel.allCases, id: \.self) { channel in
                    filterChip(title: channel.rawValue, isSelected: selectedChannel == channel) {
                        selectedChannel = selectedChannel == channel ? nil : channel
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? ICICITheme.burgundy : Color.white)
                .foregroundColor(isSelected ? .white : ICICITheme.textPrimary)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? ICICITheme.burgundy : ICICITheme.subtleBorder, lineWidth: 1)
                )
        }
    }
}

struct TransactionRowView: View {
    let transaction: BankTransaction

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(transaction.type == .credit ? ICICITheme.creditGreen.opacity(0.12) : ICICITheme.debitRed.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: transaction.type == .credit ? "arrow.down.left" : "arrow.up.right")
                    .font(.subheadline.bold())
                    .foregroundColor(transaction.type == .credit ? ICICITheme.creditGreen : ICICITheme.debitRed)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(ICICITheme.textPrimary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(transaction.date)
                        .font(.caption2)
                        .foregroundColor(ICICITheme.textSecondary)

                    Text(transaction.channel.rawValue)
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(ICICITheme.softOrangeTint)
                        .foregroundColor(ICICITheme.burgundy)
                        .clipShape(Capsule())
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(transaction.type == .credit ? "+" : "-") \(ICICITheme.formatINR(transaction.amount))")
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundColor(transaction.type == .credit ? ICICITheme.creditGreen : ICICITheme.debitRed)

                Text("Bal: \(ICICITheme.formatINR(transaction.balanceAfter))")
                    .font(.caption2.monospacedDigit())
                    .foregroundColor(ICICITheme.textSecondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}

struct TransactionDetailSheet: View {
    let transaction: BankTransaction
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 6) {
                        Text(transaction.type == .credit ? "Amount Credited" : "Amount Debited")
                            .font(.caption.bold())
                            .foregroundColor(ICICITheme.textSecondary)
                        Text("\(transaction.type == .credit ? "+" : "-") \(ICICITheme.formatINR(transaction.amount))")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(transaction.type == .credit ? ICICITheme.creditGreen : ICICITheme.debitRed)
                        Text(transaction.title)
                            .font(.headline)
                            .foregroundColor(ICICITheme.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(spacing: 12) {
                        detailRow("Serial No.", "#\(transaction.serialNumber)")
                        Divider()
                        detailRow("Transaction Date", transaction.date)
                        Divider()
                        detailRow("Channel", transaction.channel.rawValue)
                        Divider()
                        detailRow("Type", transaction.type == .credit ? "Credit (Deposit)" : "Debit (Withdrawal)")
                        Divider()
                        detailRow("Balance After", ICICITheme.formatINR(transaction.balanceAfter))
                        Divider()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Transaction Remarks")
                                .font(.caption)
                                .foregroundColor(ICICITheme.textSecondary)
                            Text(transaction.remarks)
                                .font(.caption.monospaced())
                                .foregroundColor(ICICITheme.textPrimary)
                                .textSelection(.enabled)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
            }
            .background(ICICITheme.warmBackground.ignoresSafeArea())
            .navigationTitle("Transaction Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(ICICITheme.burgundy)
                }
            }
        }
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(ICICITheme.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(ICICITheme.textPrimary)
        }
    }
}
