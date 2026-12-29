import Foundation

/// The hardcoded accounts used in the showcase. Every person, order and tracking number here is invented.
enum DemoData {
    static let password = "powder2027"

    static let user = User(
        firstName: "Jamie", lastName: "Rivers", email: "jamie@example.com", phone: "(206) 555-0142",
        memberSince: .daysAgo(1190), points: 1840,
        addresses: [
            Address(label: "Home", name: "Jamie Rivers", street: "742 Summit Ave E, Apt 3", city: "Seattle, WA 98102"),
            Address(label: "Cabin", name: "Jamie Rivers", street: "18 Alpental Way", city: "Snoqualmie Pass, WA 98068"),
        ],
        cards: ["Visa ending in 4242", "Mastercard ending in 4444"])

    static let wishlist = ["358216854", "148239510", "382661782"]

    struct Account { let user: User; let orders: [Order]; let wishlist: [String] }
    static let accounts = [Account(user: user, orders: orders, wishlist: wishlist), Account(user: casey, orders: caseyOrders, wishlist: [])]
    static func account(_ email: String) -> Account? {
        accounts.first { $0.user.email == email.trimmingCharacters(in: .whitespaces).lowercased() }
    }

    static let casey = User(
        firstName: "Casey", lastName: "Brooks", email: "casey@example.com", phone: "(503) 555-0118",
        memberSince: .daysAgo(640), points: 965,
        addresses: [Address(label: "Home", name: "Casey Brooks", street: "100 Example Street", city: "Portland, OR 97205")],
        cards: ["Visa ending in 1111"])

    static let caseyOrders: [Order] = [
        order("EVO-20487350", daysAgo: 1, .processing, [line("673403542")], address: casey.addresses[0], estimate: -5),
        order("EVO-20472816", daysAgo: 16, .delivered, [line("182161046", size: "27.5")], discount: 75.24, discountLabel: "Winter Sale (25% off)",
              address: casey.addresses[0], tracking: "1Z999AA10123458801", estimate: 10, delivered: 11),
        order("EVO-20470094", daysAgo: 27, .delivered, [line("220198038", size: "180 cm")],
              address: casey.addresses[0], tracking: "1Z999AA10123458644", estimate: 20, delivered: 21),
        order("EVO-20431277", daysAgo: 96, .delivered, [line("708165270", size: "176")],
              address: casey.addresses[0], tracking: "1Z999AA10123457212", estimate: 89, delivered: 90),
        order("EVO-20430655", daysAgo: 99, .delivered, [line("357987478"), line("89879702", size: "L")],
              address: casey.addresses[0], tracking: "1Z999AA10123457190", estimate: 93, delivered: 94),
        order("EVO-20327781", daysAgo: 290, .delivered, [line("182095510", size: "10.5")],
              address: casey.addresses[0], tracking: "1Z999AA10123441356", estimate: 284, delivered: 285),
    ]

    static let orders: [Order] = [
        order("EVO-20484113", daysAgo: 1, .processing, [line("273399446", size: "M"), line("746064022")], estimate: -4),
        order("EVO-20481907", daysAgo: 3, .shipped, [line("220198038", size: "172 cm"), line("793643158", size: "100 mm"), line("97449110", quantity: 2)],
              shipping: 24.95, carrier: "UPS 2nd Day Air", tracking: "1Z999AA10123456784", estimate: -2),
        order("EVO-20466218", daysAgo: 34, .delivered, [line("32011414", size: "L"), line("942311574", size: "9")],
              discount: 40, tracking: "1Z999AA10123456123", estimate: 29, delivered: 30),
        order("EVO-20451877", daysAgo: 71, .refunded, [line("182095510", size: "10")], tracking: "1Z999AA10123455870", estimate: 66, delivered: 67),
        order("EVO-20398642", daysAgo: 178, .delivered, [line("973913750", size: "M"), line("785464982")],
              address: user.addresses[1], tracking: "1Z999AA10123451029", estimate: 172, delivered: 173),
        order("EVO-20311509", daysAgo: 322, .delivered, [line("148239510", size: "157 cm"), line("151024790", size: "M"), line("184880790", size: "10")],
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
                     tax: ((subtotal - discount) * 0.1025).cents, payment: (address.name == casey.fullName ? casey : user).cards[0], address: address, carrier: carrier, tracking: tracking,
                     estimate: .daysAgo(estimate), delivered: delivered.map { .daysAgo($0, hour: 14, minute: 20) }, discountLabel: discountLabel)
    }
}
