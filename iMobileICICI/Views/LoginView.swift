import SwiftUI
import LocalAuthentication

struct LoginView: View {
    @EnvironmentObject private var bankVM: BankViewModel

    enum AuthMode: String, CaseIterable {
        case mpin = "MPIN"
        case password = "User ID"
    }

    @State private var authMode: AuthMode = .mpin
    @State private var mpin: String = ""
    @State private var userId: String = ""
    @State private var password: String = ""
    @State private var shakeOffset: CGFloat = 0
    @State private var didAttemptAutoFaceID: Bool = false

    var body: some View {
        ZStack {
            ICICITheme.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                headerSection

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        Picker("Login Mode", selection: $authMode) {
                            ForEach(AuthMode.allCases, id: \.self) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 24)
                        .padding(.top, 20)

                        if authMode == .mpin {
                            mpinSection
                        } else {
                            credentialsSection
                        }

                        if let error = bankVM.loginError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(ICICITheme.debitRed)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        demoCredentialsCard
                    }
                    .padding(.bottom, 24)
                }

                securityFooter
            }
        }
        .onAppear {
            if !didAttemptAutoFaceID {
                didAttemptAutoFaceID = true
                authenticateWithBiometrics(isAutomatic: true)
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 10) {
            HStack {
                ICICIBadgeLogo(size: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text("iMobile Pay")
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    Text("ICICI Bank Mobile Banking")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Text("DEMO")
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Namaste, \(bankVM.profile.holderName)")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                    Text("A/C \(bankVM.profile.maskedAccountNumber) • \(bankVM.profile.ifscCode)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
                }
                Spacer()
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 22)
        .background(
            ICICITheme.headerGradient
                .clipShape(RoundedCorner(radius: 26, corners: [.bottomLeft, .bottomRight]))
                .ignoresSafeArea(edges: .top)
        )
    }

    private var mpinSection: some View {
        VStack(spacing: 18) {
            Text("Enter 4-Digit Login MPIN")
                .font(.headline)
                .foregroundColor(ICICITheme.textPrimary)

            HStack(spacing: 18) {
                ForEach(0..<4, id: \.self) { index in
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                            .frame(width: 52, height: 56)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        index < mpin.count ? ICICITheme.orange : ICICITheme.subtleBorder,
                                        lineWidth: index < mpin.count ? 2 : 1
                                    )
                            )
                            .shadow(color: .black.opacity(0.04), radius: 4, y: 2)

                        if index < mpin.count {
                            Circle()
                                .fill(ICICITheme.burgundy)
                                .frame(width: 14, height: 14)
                        }
                    }
                }
            }
            .offset(x: shakeOffset)

            // Custom Numeric Keypad
            VStack(spacing: 12) {
                ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { row in
                    HStack(spacing: 18) {
                        ForEach(row, id: \.self) { num in
                            keypadButton(label: "\(num)") {
                                appendDigit("\(num)")
                            }
                        }
                    }
                }

                HStack(spacing: 18) {
                    Button {
                        authenticateWithBiometrics()
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: "faceid")
                                .font(.title2)
                            Text("Face ID")
                                .font(.caption2)
                        }
                        .foregroundColor(ICICITheme.burgundy)
                        .frame(width: 78, height: 58)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                        )
                    }

                    keypadButton(label: "0") {
                        appendDigit("0")
                    }

                    Button {
                        if !mpin.isEmpty {
                            mpin.removeLast()
                            bankVM.loginError = nil
                        }
                    } label: {
                        Image(systemName: "delete.left.fill")
                            .font(.title3)
                            .foregroundColor(ICICITheme.textSecondary)
                            .frame(width: 78, height: 58)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                            )
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func keypadButton(label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.title2.weight(.semibold))
                .foregroundColor(ICICITheme.textPrimary)
                .frame(width: 78, height: 58)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.03), radius: 2, y: 1)
        }
    }

    private var credentialsSection: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Customer ID / User ID")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(ICICITheme.textSecondary)
                TextField("e.g. 004001665644", text: $userId)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Password")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(ICICITheme.textSecondary)
                SecureField("Enter password", text: $password)
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(ICICITheme.subtleBorder, lineWidth: 1)
                    )
            }

            Button {
                _ = bankVM.loginWithCredentials(userId: userId, password: password)
            } label: {
                Text("Login Securely")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(ICICITheme.headerGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 24)
    }

    private var demoCredentialsCard: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "person.badge.key.fill")
                    .foregroundColor(ICICITheme.orange)
                Text("Sample Login Credentials")
                    .font(.subheadline.bold())
                    .foregroundColor(ICICITheme.textPrimary)
                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("• Name: **\(bankVM.profile.holderName)**")
                Text("• Passcode / MPIN: **\(bankVM.profile.demoMPIN)**  |  Face ID Enabled")
                Text("• User ID: **\(bankVM.profile.customerId)**  |  Balance: **₹6,100.00**")
            }
            .font(.caption)
            .foregroundColor(ICICITheme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 10) {
                Button {
                    authenticateWithBiometrics(isAutomatic: false)
                } label: {
                    HStack {
                        Image(systemName: "faceid")
                        Text("Sign in with Face ID")
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(ICICITheme.burgundy)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    if authMode == .mpin {
                        mpin = bankVM.profile.demoMPIN
                        _ = bankVM.loginWithMPIN(mpin)
                    } else {
                        userId = bankVM.profile.customerId
                        password = bankVM.profile.demoPassword
                        _ = bankVM.loginWithCredentials(userId: userId, password: password)
                    }
                } label: {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text("Use 0505")
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(ICICITheme.burgundy)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(ICICITheme.softOrangeTint)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(ICICITheme.subtleBorder, lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }

    private var securityFooter: some View {
        Text("Never share your OTP, CVV, MPIN or passwords with anyone, even if the person claims to be a Bank employee.")
            .font(.caption2)
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(ICICITheme.burgundy)
    }

    private func appendDigit(_ digit: String) {
        guard mpin.count < 4 else { return }
        mpin.append(digit)
        bankVM.loginError = nil

        if mpin.count == 4 {
            let success = bankVM.loginWithMPIN(mpin)
            if !success {
                triggerShake()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    mpin = ""
                }
            }
        }
    }

    private func triggerShake() {
        withAnimation(.default) { shakeOffset = -10 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            withAnimation(.default) { shakeOffset = 10 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.default) { shakeOffset = 0 }
        }
    }

    private func authenticateWithBiometrics(isAutomatic: Bool = false) {
        let context = LAContext()
        context.localizedFallbackTitle = "Use Passcode (0505)"
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Sign in as \(bankVM.profile.holderName)") { success, _ in
                DispatchQueue.main.async {
                    if success {
                        bankVM.loginWithBiometrics()
                    } else if !isAutomatic {
                        bankVM.loginError = "Face ID did not match. Enter passcode 0505."
                    }
                }
            }
        } else if !isAutomatic {
            // Simulator / device without biometrics enrolled fallback
            bankVM.loginWithBiometrics()
        }
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
