import SwiftUI

enum ICICITheme {
    static let orange = Color(red: 0.953, green: 0.494, blue: 0.125)        // #F37E20
    static let deepOrange = Color(red: 0.878, green: 0.376, blue: 0.082)    // #E06015
    static let burgundy = Color(red: 0.600, green: 0.145, blue: 0.114)      // #99251D
    static let darkBurgundy = Color(red: 0.451, green: 0.098, blue: 0.075)  // #731913
    static let warmBackground = Color(red: 0.969, green: 0.961, blue: 0.953)// #F7F5F3
    static let cardBackground = Color.white
    static let subtleBorder = Color(red: 0.902, green: 0.886, blue: 0.871)  // #E6E2DE
    static let textPrimary = Color(red: 0.122, green: 0.129, blue: 0.141)   // #1F2124
    static let textSecondary = Color(red: 0.420, green: 0.447, blue: 0.490) // #6B727D
    static let creditGreen = Color(red: 0.086, green: 0.569, blue: 0.314)   // #169150
    static let debitRed = Color(red: 0.820, green: 0.184, blue: 0.184)      // #D12F2F
    static let softOrangeTint = Color(red: 0.996, green: 0.945, blue: 0.898)

    static let headerGradient = LinearGradient(
        colors: [burgundy, deepOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardGradient = LinearGradient(
        colors: [darkBurgundy, burgundy, orange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    private static let inrFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_IN")
        formatter.currencySymbol = "₹"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    static func formatINR(_ amount: Double) -> String {
        inrFormatter.string(from: NSNumber(value: amount)) ?? String(format: "₹%.2f", amount)
    }
}

struct ICICIBadgeLogo: View {
    var size: CGFloat = 34

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: size, height: size)
            Circle()
                .stroke(ICICITheme.orange, lineWidth: size * 0.09)
                .frame(width: size * 0.84, height: size * 0.84)
            Text("i")
                .font(.system(size: size * 0.56, weight: .black, design: .serif))
                .italic()
                .foregroundColor(ICICITheme.burgundy)
        }
    }
}
