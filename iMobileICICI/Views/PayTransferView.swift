import SwiftUI

struct PayTransferView: View {
    @EnvironmentObject private var bankVM: BankViewModel
    @Environment(\.dismiss) private var dismiss

    var preselectedContact: QuickPayContact?

    @State private var recipientName: String = ""
    @State private var upiOrAccount: String = ""
    @State private var amountText: String = ""
    @State private var remarks: String = ""
    @State private var errorMessage: String?
    @State private var showSuccessReceipt: Bool = false
    @State private var lastPaidAmount: Double = 0

    private let quickAmounts = [100, 500, 1000, 2000]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    balanceBanner

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Quick Select Payee")
                            .font(.caption.bold())
                            .foregroundColor(ICICITheme.textSecondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(bankVM.quickContacts) { contact in
                                    Button {
                                        recipientName = contact.name
                                        upiOrAccount = contact.upiId
                                    } label: {
                                        HStack(spacing: 6) {
                                            Text(contact.initials)
                                                .font(.caption2.bold())
                                                .padding(6)
                                                .background(ICICITheme.softOrangeTint)
                                                .foregroundColor(ICICITheme.burgundy)
                                                .clipShape(Circle())
                                            Text(contact.name)
                                                .font(.caption.weight(.medium))
                                                .foregroundColor(ICICITheme.textPrimary)
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.white)
                                        .clipShape(Capsule())
                                        .overlay(
                                            Capsule()
                                                .stroke(upiOrAccount == contact.upiId ? ICICITheme.orange : ICICITheme.subtleBorder, lineWidth: 1)
                                        )
                                    }
                                }
                            }
                        }

                        inputField(title: "Payee Name", placeholder: "e.g. Manda Vish", text: $recipientName)
                        inputField(title: "UPI ID / Account Number", placeholder: "e.g. 9949397920@pty", text: $upiOrAccount)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Amount (INR)")
                                .font(.caption.bold())
                                .foregroundColor(ICICITheme.textSecondary)
                            HStack {
                                Text("₹")
                                    .font(.title2.bold())
                                    .foregroundColor(ICICITheme.burgundy)
                                TextField("0.00", text: $amountText)
                                    .keyboardType(.decimalPad)
                                    .font(.title2.bold())
                            }
                            .padding(12)
                            .background(ICICITheme.warmBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                            HStack(spacing: 8) {
                                ForEach(quickAmounts, id: \.self) { amt in
                                    Button("+₹\(amt)") {
                                        amountText = "\(amt)"
                                    }
                                    .font(.caption.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(ICICITheme.softOrangeTint)
                                    .foregroundColor(ICICITheme.burgundy)
                                    .clipShape(Capsule())
                                }
                            }
                            .padding(.top, 4)
                        }

                        inputField(title: "Remarks (Optional)", placeholder: "Payment note", text: $remarks)

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(ICICITheme.debitRed)
                        }

                        Button {
                            submitPayment()
                        } label: {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                Text("Pay Now")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(ICICITheme.headerGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(.top, 6)
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                    )
                }
                .padding(16)
            }
            .background(ICICITheme.warmBackground.ignoresSafeArea())
            .navigationTitle("Send Money / UPI")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let preselectedContact {
                    recipientName = preselectedContact.name
                    upiOrAccount = preselectedContact.upiId
                }
            }
            .alert("Payment Successful", isPresented: $showSuccessReceipt) {
                Button("Done") {
                    amountText = ""
                    remarks = ""
                    dismiss()
                }
            } message: {
                Text("\(ICICITheme.formatINR(lastPaidAmount)) paid to \(recipientName). Updated balance: \(ICICITheme.formatINR(bankVM.currentBalance)).")
            }
        }
    }

    private var balanceBanner: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("From Savings A/C \(bankVM.profile.maskedAccountNumber)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
                Text("Available: \(ICICITheme.formatINR(bankVM.currentBalance))")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            Spacer()
            ICICIBadgeLogo(size: 32)
        }
        .padding(14)
        .background(ICICITheme.headerGradient)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func inputField(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.bold())
                .foregroundColor(ICICITheme.textSecondary)
            TextField(placeholder, text: text)
                .autocorrectionDisabled()
                .padding(12)
                .background(ICICITheme.warmBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func submitPayment() {
        let cleanName = recipientName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanUpi = upiOrAccount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty, !cleanUpi.isEmpty else {
            errorMessage = "Please enter payee name and UPI ID or account number."
            return
        }
        guard let amount = Double(amountText), amount > 0 else {
            errorMessage = "Please enter a valid amount."
            return
        }
        guard amount <= bankVM.currentBalance else {
            errorMessage = "Insufficient balance (\(ICICITheme.formatINR(bankVM.currentBalance)))."
            return
        }

        if bankVM.performDemoTransfer(recipient: cleanName, upiOrAccount: cleanUpi, amount: amount, note: remarks) {
            errorMessage = nil
            lastPaidAmount = amount
            showSuccessReceipt = true
        }
    }
}
