import Foundation
import SwiftUI

enum TransactionType: String, Codable, CaseIterable {
    case credit = "CR"
    case debit = "DR"
}

enum TransactionChannel: String, Codable, CaseIterable {
    case upi = "UPI"
    case neft = "NEFT"
    case imps = "IMPS"
    case cash = "CASH"
    case interest = "INT"
}

struct BankTransaction: Identifiable, Hashable, Codable {
    let id: UUID
    let serialNumber: Int
    let date: String
    let title: String
    let remarks: String
    let amount: Double
    let balanceAfter: Double
    let type: TransactionType
    let channel: TransactionChannel

    init(
        id: UUID = UUID(),
        serialNumber: Int,
        date: String,
        title: String,
        remarks: String,
        amount: Double,
        balanceAfter: Double,
        type: TransactionType = .credit,
        channel: TransactionChannel? = nil
    ) {
        self.id = id
        self.serialNumber = serialNumber
        self.date = date
        self.title = title
        self.remarks = remarks
        self.amount = amount
        self.balanceAfter = balanceAfter
        self.type = type
        if let channel {
            self.channel = channel
        } else if remarks.localizedCaseInsensitiveContains("NEFT") {
            self.channel = .neft
        } else if remarks.localizedCaseInsensitiveContains("IMPS") || remarks.localizedCaseInsensitiveContains("MMT/") {
            self.channel = .imps
        } else if remarks.localizedCaseInsensitiveContains("BY CASH") {
            self.channel = .cash
        } else if remarks.localizedCaseInsensitiveContains("Int.Pd") {
            self.channel = .interest
        } else {
            self.channel = .upi
        }
    }
}

struct AccountProfile {
    let holderName: String
    let shortName: String
    let accountNumber: String
    let maskedAccountNumber: String
    let ifscCode: String
    let accountType: String
    let upiId: String
    let branchName: String
    let branchAddress: String
    let holderAddress: String
    let statementPeriod: String
    let customerId: String
    let demoMPIN: String
    let demoPassword: String
}

struct QuickPayContact: Identifiable {
    let id = UUID()
    let name: String
    let upiId: String
    let initials: String
}

@MainActor
final class BankViewModel: ObservableObject {
    private static let balanceStorageKey = "icici_local_balance_v2"
    private static let transactionsStorageKey = "icici_local_transactions_v4"
    private static let passcodeStorageKey = "icici_local_passcode_v1"

    @Published var isAuthenticated: Bool = false
    @Published var showBalance: Bool = true
    @Published var currentBalance: Double {
        didSet { saveLocalState() }
    }
    @Published var transactions: [BankTransaction] {
        didSet { saveLocalState() }
    }
    @Published var loginError: String?

    let profile = AccountProfile(
        holderName: "MANDA VISHWATEJA GOUD",
        shortName: "Manda Vishwateja Goud",
        accountNumber: "004001665644",
        maskedAccountNumber: "XXXX XXXX 5644",
        ifscCode: "ICIC0000040",
        accountType: "Savings Account",
        upiId: "vishwateja.0040@okicici",
        branchName: "ICICI BANK LIMITED - KONDAPUR",
        branchAddress: "DOOR NO 2-92-2/9, STONERIDGE CENTER, OPP. GOOGLE, MAIN ROAD, KONDAPUR, HYDERABAD, TS, IN, 500033",
        holderAddress: "1-86/2, KUSUMANCHI, KHAMMAM, TELANGANA - INDIA - 507159",
        statementPeriod: "10 Jun 2026 - 11 Dec 2026",
        customerId: "004001665644",
        demoMPIN: "0505",
        demoPassword: "icici@2026"
    )

    init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Self.balanceStorageKey) != nil {
            self.currentBalance = defaults.double(forKey: Self.balanceStorageKey)
        } else {
            self.currentBalance = 6100.00
            defaults.set(6100.00, forKey: Self.balanceStorageKey)
        }

        if let data = defaults.data(forKey: Self.transactionsStorageKey),
           let decoded = try? JSONDecoder().decode([BankTransaction].self, from: data) {
            self.transactions = decoded
        } else {
            self.transactions = SampleStatementData.transactions
            if let encoded = try? JSONEncoder().encode(SampleStatementData.transactions) {
                defaults.set(encoded, forKey: Self.transactionsStorageKey)
            }
        }

        if defaults.string(forKey: Self.passcodeStorageKey) == nil {
            defaults.set("0505", forKey: Self.passcodeStorageKey)
        }
    }

    private func saveLocalState() {
        let defaults = UserDefaults.standard
        defaults.set(currentBalance, forKey: Self.balanceStorageKey)
        if let encoded = try? JSONEncoder().encode(transactions) {
            defaults.set(encoded, forKey: Self.transactionsStorageKey)
        }
    }

    let quickContacts: [QuickPayContact] = [
        QuickPayContact(name: "Manda Vish", upiId: "9949397920@pty", initials: "MV"),
        QuickPayContact(name: "Manda Harsh", upiId: "XX35-3@ibl", initials: "MH"),
        QuickPayContact(name: "Padma Mand", upiId: "XX7596@axl", initials: "PM"),
        QuickPayContact(name: "Vatsa Chai", upiId: "XX8152@ybl", initials: "VC"),
        QuickPayContact(name: "Satya Namdula", upiId: "XXvura@ybl", initials: "SN")
    ]

    func loginWithMPIN(_ mpin: String) -> Bool {
        let storedPasscode = UserDefaults.standard.string(forKey: Self.passcodeStorageKey) ?? profile.demoMPIN
        if mpin == storedPasscode {
            loginError = nil
            withAnimation(.easeInOut(duration: 0.25)) {
                isAuthenticated = true
            }
            return true
        } else {
            loginError = "Invalid passcode. Enter 0505 or use Face ID."
            return false
        }
    }

    func loginWithCredentials(userId: String, password: String) -> Bool {
        let cleanId = userId.trimmingCharacters(in: .whitespacesAndNewlines)
        if (cleanId == profile.customerId || cleanId.lowercased() == "manda vishwateja goud") &&
            (password == profile.demoPassword || password == profile.demoMPIN) {
            loginError = nil
            withAnimation(.easeInOut(duration: 0.25)) {
                isAuthenticated = true
            }
            return true
        } else {
            loginError = "Invalid credentials. Tap 'Quick Demo Login' or use Face ID."
            return false
        }
    }

    func loginWithBiometrics() {
        loginError = nil
        withAnimation(.easeInOut(duration: 0.25)) {
            isAuthenticated = true
        }
    }

    func logout() {
        withAnimation(.easeInOut(duration: 0.2)) {
            isAuthenticated = false
        }
    }

    func performDemoTransfer(recipient: String, upiOrAccount: String, amount: Double, note: String) -> Bool {
        guard amount > 0, amount <= currentBalance else {
            return false
        }
        currentBalance -= amount
        let nextSerial = (transactions.map(\.serialNumber).max() ?? 78) + 1
        let today = Self.formattedToday()
        let refId = Int.random(in: 100000000000...999999999999)
        let newTx = BankTransaction(
            serialNumber: nextSerial,
            date: today,
            title: recipient,
            remarks: "UPI/\(recipient)/\(upiOrAccount)/\(note.isEmpty ? "Paid via iMobile" : note)/ICICI Bank/\(refId)",
            amount: amount,
            balanceAfter: currentBalance,
            type: .debit,
            channel: .upi
        )
        transactions.insert(newTx, at: 0)
        return true
    }

    func resetDemoAccount() {
        currentBalance = 6100.00
        transactions = SampleStatementData.transactions
    }

    private static func formattedToday() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: Date())
    }
}
