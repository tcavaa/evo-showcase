import Foundation

/// The hardcoded customer used in the showcase: any email signs in to it with the password below.
/// The person, orders and tracking numbers are all invented.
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

    static let orders: [Order] = [
        order("7284193S", daysAgo: 1, .processing, [line("182161046", size: "27.5")], discount: 75.24, discountLabel: "Winter Sale (25% off)", estimate: -4),
        order("7281907S", daysAgo: 3, .shipped, [line("220198038", size: "172 cm"), line("793643158", size: "100 mm"), line("97449110", quantity: 2)],
              shipping: 24.95, carrier: "UPS 2nd Day Air", tracking: "1Z999AA10123456784", estimate: -2),
        order("7266218S", daysAgo: 34, .delivered, [line("32011414", size: "L"), line("942311574", size: "9")],
              discount: 40, tracking: "1Z999AA10123456123", estimate: 29, delivered: 30),
        order("7251877S", daysAgo: 71, .refunded, [line("182095510", size: "10")], tracking: "1Z999AA10123455870", estimate: 66, delivered: 67),
        order("7198642S", daysAgo: 178, .delivered, [line("973913750", size: "M"), line("785464982")],
              address: user.addresses[1], tracking: "1Z999AA10123451029", estimate: 172, delivered: 173),
        order("7111509S", daysAgo: 322, .delivered, [line("148239510", size: "157 cm"), line("151024790", size: "M"), line("184880790", size: "10")],
              discount: 75, tracking: "1Z999AA10123440918", estimate: 316, delivered: 317),
    ]

    private static func line(_ id: String, size: String = "", quantity: Int = 1) -> OrderLine {
        guard let product = Catalog.product(id) else { preconditionFailure("Demo order uses unknown product \(id)") }
        return OrderLine(productID: id, title: product.title, image: product.image, sku: product.sku, color: product.colors[0].name,
                         size: size, quantity: quantity, unitPrice: product.price)
    }

    private static func order(_ id: String, daysAgo: Int, _ status: OrderStatus, _ lines: [OrderLine], discount: Double = 0, discountLabel: String = "Member reward", shipping: Double = 0,
                              address: Address = user.addresses[0], carrier: String = "UPS Ground", tracking: String? = nil,
                              estimate: Int, delivered: Int? = nil) -> Order {
        let subtotal = lines.reduce(0) { $0 + $1.total }
        return Order(id: id, placed: .daysAgo(daysAgo, hour: 9, minute: 41), status: status, lines: lines, discount: discount, shipping: shipping,
                     tax: ((subtotal - discount) * 0.1025).cents, payment: user.cards[0], address: address, carrier: carrier, tracking: tracking,
                     estimate: .daysAgo(estimate), delivered: delivered.map { .daysAgo($0, hour: 14, minute: 20) }, discountLabel: discountLabel)
    }
}
