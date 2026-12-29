import Foundation

struct Product: Codable, Identifiable, Hashable {
    struct Variant: Codable, Hashable { let name: String; let images: [String] }
    struct Size: Codable, Hashable { let name: String; let inStock: Bool }

    let id, title, brand, category, sku: String
    var price: Double
    let compareAt: Double?
    let colors: [Variant]
    let sizes: [Size]
    let rating: Double
    let reviewCount: Int
    /// Past-season gear: opens from an order, but isn't listed in the shop.
    var archived: Bool?

    var image: String { colors.first?.images.first ?? "" }
    var isOnSale: Bool { compareAt != nil }
    var percentOff: Int { compareAt.map { Int(((1 - price / $0) * 100).rounded()) } ?? 0 }

    static func == (a: Product, b: Product) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct CartLine: Identifiable, Hashable {
    let product: Product
    let color, size: String
    var quantity: Int
    var id: String { "\(product.id)|\(color)|\(size)" }
    var image: String { product.colors.first { $0.name == color }?.images.first ?? product.image }
    var options: String { [color, size].filter { !$0.isEmpty }.joined(separator: " · ") }
}

struct Address: Hashable, Identifiable {
    var label, name, street, city: String
    var id: String { label + street }
    func named(_ name: String) -> Address { Address(label: label, name: name, street: street, city: city) }
}

struct User: Hashable {
    var firstName, lastName, email, phone: String
    var memberSince: Date
    var points: Int
    var addresses: [Address]
    var cards: [String]
    var fullName: String { "\(firstName) \(lastName)" }
    var initials: String { "\(firstName.prefix(1))\(lastName.prefix(1))".uppercased() }
}

struct OrderLine: Hashable, Identifiable {
    let productID, title, image, sku, color, size: String
    let quantity: Int
    let unitPrice: Double
    var id: String { productID + color + size }
    var total: Double { (unitPrice * Double(quantity)).cents }
    /// The product as it was ordered, at the price on the order rather than today's.
    var product: Product? {
        guard var product = Catalog.product(productID) else { return nil }
        product.price = unitPrice
        return product
    }
    var options: String { [color, size].filter { !$0.isEmpty }.joined(separator: " · ") }
}

enum OrderStatus: String, CaseIterable, Hashable {
    case processing = "Processing", shipped = "In transit", delivered = "Delivered"
    case returnStarted = "Return started", refunded = "Refunded", cancelled = "Cancelled"
    var isOpen: Bool { self == .processing || self == .shipped }
    var icon: String {
        switch self {
        case .processing: "shippingbox"
        case .shipped: "truck.box"
        case .delivered: "checkmark.circle"
        case .returnStarted: "arrow.uturn.backward.circle"
        case .refunded: "dollarsign.arrow.circlepath"
        case .cancelled: "xmark.circle"
        }
    }
}

struct Order: Identifiable, Hashable {
    let id: String
    let placed: Date
    var status: OrderStatus
    let lines: [OrderLine]
    let discount, shipping, tax: Double
    let payment: String
    let address: Address
    let carrier: String
    let tracking: String?
    let estimate: Date
    let delivered: Date?
    var discountLabel = "Member reward"

    /// The line that leads every order card, e.g. "Delivered Dec 16".
    var headline: String {
        switch status {
        case .processing: "Confirmed"
        case .shipped: "On its way"
        case .delivered: "Delivered" + (delivered.map { " " + $0.short } ?? "")
        default: status.rawValue
        }
    }
    /// When it should arrive. An order whose estimate has passed only says it was received.
    var arrival: String { estimate > .now ? "Estimated \(estimate.short)" : "We've got your order" }
    var subtotal: Double { lines.reduce(0) { $0 + $1.total }.cents }
    var total: Double { (subtotal - discount + shipping + tax).cents }
    var itemCount: Int { lines.reduce(0) { $0 + $1.quantity } }
    var invoiceNumber: String { "INV-" + id }

    struct Event: Hashable { let title, detail: String; let date: Date?; let done: Bool }

    var timeline: [Event] {
        let shippedDate = Calendar.current.date(byAdding: .day, value: 1, to: placed)
        var events = [Event(title: "Order placed", detail: "We've got your order", date: placed, done: true)]
        if status == .cancelled {
            return events + [Event(title: "Cancelled", detail: "Your card was not charged", date: nil, done: true)]
        }
        events.append(Event(title: "Shipped", detail: tracking == nil ? "Being packed in Seattle" : "Left our Seattle warehouse",
                            date: tracking == nil ? nil : shippedDate, done: tracking != nil))
        events.append(Event(title: "Delivered", detail: delivered != nil ? "Left at the front door" : estimate > .now ? "Estimated \(estimate.medium)" : "Not yet delivered",
                            date: delivered, done: delivered != nil))
        if status == .returnStarted { events.append(Event(title: "Return started", detail: "Your prepaid label is on its way by email", date: nil, done: true)) }
        if status == .refunded { events.append(Event(title: "Refunded", detail: "\(total.money) back to \(payment)", date: delivered.map { $0.addingTimeInterval(9 * 86400) }, done: true)) }
        return events
    }
}

enum DeliveryMethod: String, CaseIterable, Identifiable {
    case standard = "Standard", express = "Express", pickup = "Store pickup"
    var id: Self { self }
    var days: Int { switch self { case .standard: 5; case .express: 2; case .pickup: 1 } }
    var detail: String {
        switch self {
        case .standard: "3–5 business days"
        case .express: "2 business days"
        case .pickup: "Ready tomorrow at evo Seattle"
        }
    }
    /// nil means the cart's own shipping rule applies.
    var price: Double? { switch self { case .standard: nil; case .express: 24.95; case .pickup: 0 } }
    var carrier: String { switch self { case .standard: "FedEx Ground"; case .express: "FedEx 2Day"; case .pickup: "evo Seattle" } }
}
