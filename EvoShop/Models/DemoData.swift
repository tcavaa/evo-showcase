import Foundation

/// The hardcoded customer used in the showcase: any email signs in to it with the password below.
/// The person and tracking numbers are invented.
enum DemoData {
    static let password = "12345678"

    static let user = User(
        firstName: "Nora", lastName: "Vale", email: "nora@example.com", phone: "(206) 555-0142",
        memberSince: .daysAgo(1190), points: 1840,
        addresses: [
            Address(label: "Home", name: "Nora Vale", street: "742 Summit Ave E, Apt 3", city: "Seattle, WA 98102"),
            Address(label: "Cabin", name: "Nora Vale", street: "18 Alpental Way", city: "Snoqualmie Pass, WA 98068"),
        ],
        cards: ["Visa ending in 4242", "Mastercard ending in 4444"])

    static let wishlist = ["358216854", "148239510", "382661782"]

    /// The orders from the design, newest first: same products, numbers, dates and totals.
    static let orders: [Order] = [
        order("6134380S", placed: (2026, 12, 11), delivered: (2026, 12, 16), [line("242447510", size: "26.5", price: 311.24)], tracking: "1Z999AA10123456784"),
        order("6064260S", placed: (2026, 12, 2), delivered: (2026, 12, 7), [line("242447510", size: "27.5", price: 311.24)], tracking: "1Z999AA10123456123"),
        order("5836316S", placed: (2026, 9, 12), delivered: (2026, 9, 17), [line("757939862", size: "177 cm", price: 309.99)], tracking: "1Z999AA10123455870"),
        order("5831232S", placed: (2026, 9, 10), delivered: (2026, 9, 15), [line("610549398", price: 36.25), line("297727126", size: "M", price: 24.99)], tracking: "1Z999AA10123451029"),
        order("25338381W", placed: (2026, 3, 14), delivered: (2026, 3, 19), [line("300138134", size: "10", price: 139.99)], tracking: "1Z999AA10123440918"),
        order("23145964W", placed: (2026, 3, 2), delivered: nil, [line("300138134", size: "9.5", price: 173.97)]),
    ]

    private typealias Day = (year: Int, month: Int, day: Int)

    private static func date(_ day: Day, hour: Int, minute: Int) -> Date {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: day.year, month: day.month, day: day.day, hour: hour, minute: minute)) ?? .now
    }

    private static func line(_ id: String, size: String = "", price: Double) -> OrderLine {
        guard let product = Catalog.product(id) else { preconditionFailure("Demo order uses unknown product \(id)") }
        return OrderLine(productID: id, title: product.title, image: product.image, sku: product.sku, color: product.colors[0].name,
                         size: size, quantity: 1, unitPrice: price)
    }

    /// Prices already include tax, so each total matches the design to the cent.
    private static func order(_ id: String, placed: Day, delivered: Day?, _ lines: [OrderLine], tracking: String? = nil) -> Order {
        let placedDate = date(placed, hour: 9, minute: 41)
        return Order(id: id, placed: placedDate, status: delivered == nil ? .processing : .delivered, lines: lines, discount: 0, shipping: 0, tax: 0,
                     payment: user.cards[0], address: user.addresses[0], carrier: "UPS Ground", tracking: tracking,
                     estimate: placedDate.addingTimeInterval(5 * 86400), delivered: delivered.map { date($0, hour: 14, minute: 20) })
    }
}
