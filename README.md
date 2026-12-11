# iMobile Pay (ICICI Demo iOS App)

An iOS SwiftUI banking demo app modeled after ICICI Bank's **iMobile Pay**, pre-populated with the sample account profile and all 78 statement transactions (`08 Jun 2026 – 08 Dec 2026`) and a starting available balance of **₹6,100.00**.

## Sample Login Credentials (Local Storage Only)
- **Account Holder**: `MANDA VISHWATEJA GOUD`
- **Face ID**: Prompted automatically on launch (or tap **Sign in with Face ID**)
- **Passcode / MPIN**: `0505`
- **User ID**: `004001665644`
- **Password**: `icici@2026`
- **Data Persistence**: All account balance updates and transactions are stored locally on device (`UserDefaults`) with no external network calls.

## Features
- **Login Screen**: 4-digit MPIN keypad, Face ID biometric option, User ID/Password tab, and one-tap Quick Demo Login.
- **Dashboard**: Account card for `A/C 004001665644` with `₹6,100.00` balance, hide/show balance toggle, Quick Pay contacts, UPI ID strip, and services grid.
- **Account Statement**: All 78 transactions from the statement with search, channel filters (`UPI`, `NEFT`, `IMPS`, `CASH`, `INT`), and detailed transaction sheet.
- **Pay & UPI**: Simulated UPI / fund transfer that updates the balance and inserts new debit transactions into the statement.
- **Cards & Profile**: Virtual ICICI Coral Debit Card preview, card controls, branch/customer details, and a reset button to restore `₹6,100.00`.

## Build & Download `.ipa` via GitHub Actions
1. Push this repository to GitHub (`main` or `master` branch).
2. Open the **Actions** tab in your GitHub repository.
3. Wait for **Build iOS IPA** to complete (runs on `macos-latest` using `xcodegen` and `xcodebuild`).
4. Download the **`iMobilePay-ICICI-unsigned-ipa`** artifact to get `iMobilePay-ICICI-unsigned.ipa`.
5. Install on iPhone using **Sideloadly**, **AltStore**, or **Apple Developer signing**.
