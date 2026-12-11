import SwiftUI

struct CardsServicesView: View {
    @EnvironmentObject private var bankVM: BankViewModel
    @State private var onlineTxEnabled = true
    @State private var contactlessEnabled = true
    @State private var internationalEnabled = false
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    virtualDebitCard

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Card Controls")
                            .font(.subheadline.bold())
                            .foregroundColor(ICICITheme.textPrimary)

                        Toggle("Online & E-Commerce Payments", isOn: $onlineTxEnabled)
                            .tint(ICICITheme.orange)
                        Divider()
                        Toggle("Tap & Pay (Contactless)", isOn: $contactlessEnabled)
                            .tint(ICICITheme.orange)
                        Divider()
                        Toggle("International Usage", isOn: $internationalEnabled)
                            .tint(ICICITheme.orange)
                    }
                    .font(.subheadline)
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Account & Branch Profile")
                            .font(.subheadline.bold())
                            .foregroundColor(ICICITheme.textPrimary)

                        profileRow("Account Holder", bankVM.profile.holderName)
                        Divider()
                        profileRow("Account No.", bankVM.profile.accountNumber)
                        Divider()
                        profileRow("IFSC Code", bankVM.profile.ifscCode)
                        Divider()
                        profileRow("Base Branch", bankVM.profile.branchName)
                        Divider()
                        profileRow("Branch Address", bankVM.profile.branchAddress)
                        Divider()
                        profileRow("Customer Address", bankVM.profile.holderAddress)
                    }
                    .padding(16)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                    )

                    Button {
                        bankVM.resetDemoAccount()
                        showResetAlert = true
                    } label: {
                        Label("Reset Demo Balance to ₹6,100.00", systemImage: "arrow.counterclockwise")
                            .font(.subheadline.bold())
                            .foregroundColor(ICICITheme.burgundy)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(ICICITheme.softOrangeTint)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(16)
            }
            .background(ICICITheme.warmBackground.ignoresSafeArea())
            .navigationTitle("Cards & Profile")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Demo Reset", isPresented: $showResetAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Balance restored to ₹6,100.00 and statement transactions reset.")
            }
        }
    }

    private var virtualDebitCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                ICICIBadgeLogo(size: 30)
                Text("ICICI Bank Coral Debit")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Spacer()
                Text("VISA")
                    .font(.headline.bold().italic())
                    .foregroundColor(.white)
            }

            Text("4375  ••••  ••••  5644")
                .font(.title3.bold().monospaced())
                .foregroundColor(.white)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("CARD HOLDER")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.75))
                    Text(bankVM.profile.holderName)
                        .font(.caption.bold())
                        .foregroundColor(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("VALID THRU")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.75))
                    Text("12/29")
                        .font(.caption.bold().monospaced())
                        .foregroundColor(.white)
                }
            }
        }
        .padding(20)
        .background(ICICITheme.cardGradient)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: ICICITheme.burgundy.opacity(0.25), radius: 8, y: 4)
    }

    private func profileRow(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.caption2.bold())
                .foregroundColor(ICICITheme.textSecondary)
            Text(value)
                .font(.caption)
                .foregroundColor(ICICITheme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
