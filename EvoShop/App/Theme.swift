import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
    static let ink = Color(hex: 0x121212)
    static let evoGreen = Color(hex: 0x50AD47)
    static let evoGreenDark = Color(hex: 0x37851F)
    static let rust = Color(hex: 0xBF5644)
    static let slate = Color(hex: 0x54789E)
    static let sun = Color(hex: 0xFFF04A)
    static let subtle = Color(hex: 0x6B6B6B)
    static let hairline = Color(hex: 0xE4E4E4)
    static let mist = Color(hex: 0xF7F7F7)
    static let ice = Color(hex: 0xEEF3F8)
}

extension Font {
    /// Condensed heavy headline, standing in for the site's Amsi Pro Narrow.
    static func headline(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy).width(.condensed) }
    /// Geometric body face, standing in for the site's Mont.
    static func body(_ size: CGFloat) -> Font { .custom("AvenirNext-Medium", size: size, relativeTo: .body) }
    static func bold(_ size: CGFloat) -> Font { .custom("AvenirNext-Bold", size: size, relativeTo: .body) }
}

struct PillButton: ButtonStyle {
    enum Kind { case dark, light, outline, green }
    var kind: Kind = .dark
    var wide = true
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.bold(16))
            .foregroundStyle(kind == .dark || kind == .green ? .white : Color.ink)
            .padding(.horizontal, 28)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: 52)
            .background(background, in: .capsule)
            .overlay { if kind == .outline { Capsule().stroke(Color.ink, lineWidth: 1.5) } }
            .contentShape(.capsule)
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.35)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
    private var background: Color {
        switch kind {
        case .dark: .ink
        case .light: .white
        case .outline: .clear
        case .green: .evoGreenDark
        }
    }
}

extension Double {
    var money: String { formatted(.currency(code: "USD").locale(Locale(identifier: "en_US"))) }
    var wholeMoney: String { formatted(.currency(code: "USD").precision(.fractionLength(0)).locale(Locale(identifier: "en_US"))) }
    var cents: Double { (self * 100).rounded() / 100 }
}

extension Date {
    static func daysAgo(_ days: Int, hour: Int = 10, minute: Int = 0) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: -days, to: .now) ?? .now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }
    // Always US style, like evo.com, whatever region the phone is set to.
    var medium: String { formatted(.dateTime.month(.abbreviated).day().year().locale(Locale(identifier: "en_US"))) }
    var short: String { formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US"))) }
    var time: String { formatted(.dateTime.hour().minute().locale(Locale(identifier: "en_US"))) }
}
