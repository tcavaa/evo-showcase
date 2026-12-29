import SwiftUI

/// All app state. It lives in memory only, so every launch starts a fresh demo.
@MainActor @Observable
final class AppStore {
    enum Overlay { case menu, search, cart, chat, checkout }

    var path: [Route] = [] { didSet { headerHidden = false } }
    var overlay: Overlay?
    var headerHidden = false
    var query = ""
    var toast: String?

    private(set) var user: User?
    private(set) var orders: [Order] = []
    private(set) var cart: [CartLine] = []
    private(set) var wishlist: [String] = []
    private(set) var promo: String?

    static let promoCode = "POWDER10"
    static let freeShippingMinimum = 50.0

    // MARK: Navigation

    func open(_ route: Route) {
        withAnimation(.snappy) { overlay = nil }
        if path.last != route { path.append(route) }
    }

    func goHome() {
        withAnimation(.snappy) { overlay = nil }
        path = []
    }

    func toggle(_ target: Overlay) {
        withAnimation(.snappy) { overlay = overlay == target ? nil : target }
    }

    // MARK: Session

    func signIn(email: String, password: String) -> Bool {
        guard let account = DemoData.account(email), password == DemoData.password else { return false }
        user = account.user
        orders = account.orders + orders
        wishlist += account.wishlist.filter { !wishlist.contains($0) }
        show("Welcome back, \(account.user.firstName)")
        return true
    }

    func createAccount(firstName: String, lastName: String, email: String) {
        user = User(firstName: firstName, lastName: lastName, email: email, phone: "", memberSince: .now, points: 0,
                    addresses: [DemoData.user.addresses[0].named("\(firstName) \(lastName)")], cards: DemoData.user.cards)
        show("Welcome to evo, \(firstName)")
    }

    func signOut() {
        user = nil
        orders = []
        wishlist = []
        path = []
        show("You're signed out")
    }

    // MARK: Cart

    var cartCount: Int { cart.reduce(0) { $0 + $1.quantity } }
    var subtotal: Double { cart.reduce(0) { $0 + $1.product.price * Double($1.quantity) }.cents }
    var discount: Double { promo == nil ? 0 : (subtotal * 0.1).cents }
    var shipping: Double { cart.isEmpty || subtotal - discount >= Self.freeShippingMinimum ? 0 : 7.95 }
    var tax: Double { ((subtotal - discount) * 0.1025).cents }

    func add(_ product: Product, color: String, size: String, quantity: Int = 1) {
        if let index = cart.firstIndex(where: { $0.product.id == product.id && $0.color == color && $0.size == size }) {
            cart[index].quantity = min(cart[index].quantity + quantity, 10)
        } else {
            cart.append(CartLine(product: product, color: color, size: size, quantity: quantity))
        }
    }

    func setQuantity(_ quantity: Int, for line: CartLine) {
        guard let index = cart.firstIndex(where: { $0.id == line.id }) else { return }
        if quantity < 1 { cart.remove(at: index) } else { cart[index].quantity = min(quantity, 10) }
        if cart.isEmpty { promo = nil }
    }

    func applyPromo(_ code: String) -> Bool {
        guard code.trimmingCharacters(in: .whitespaces).uppercased() == Self.promoCode else { return false }
        promo = Self.promoCode
        return true
    }

    func removePromo() { promo = nil }

    func placeOrder(address: Address, delivery: DeliveryMethod, card: String) -> Order {
        let order = Order(
            id: "EVO-\(20_491_000 + orders.count)", placed: .now, status: .processing,
            lines: cart.map { OrderLine(productID: $0.product.id, title: $0.product.title, image: $0.image, sku: $0.product.sku,
                                        color: $0.color, size: $0.size, quantity: $0.quantity, unitPrice: $0.product.price) },
            discount: discount, shipping: delivery.price ?? shipping, tax: tax, payment: card, address: address,
            carrier: delivery.carrier, tracking: nil, estimate: .daysAgo(-delivery.days), delivered: nil,
            discountLabel: "Promo \(promo ?? "")")
        orders.insert(order, at: 0)
        user?.points += Int(order.subtotal - order.discount)
        cart = []
        promo = nil
        return order
    }

    func reorder(_ order: Order) {
        for line in order.lines {
            if let product = Catalog.product(line.productID) { add(product, color: line.color, size: line.size, quantity: line.quantity) }
        }
        withAnimation(.snappy) { overlay = .cart }
    }

    func order(_ id: String) -> Order? { orders.first { $0.id == id } }

    func requestReturn(_ id: String) {
        guard let index = orders.firstIndex(where: { $0.id == id }) else { return }
        orders[index].status = .returnStarted
    }

    func cancel(_ id: String) {
        guard let index = orders.firstIndex(where: { $0.id == id }) else { return }
        orders[index].status = .cancelled
    }

    // MARK: Wishlist

    func isSaved(_ product: Product) -> Bool { wishlist.contains(product.id) }
    func toggleSaved(_ product: Product) {
        if let index = wishlist.firstIndex(of: product.id) { wishlist.remove(at: index) } else { wishlist.insert(product.id, at: 0) }
    }

    // MARK: Toast

    func show(_ message: String) {
        withAnimation(.snappy) { toast = message }
        Task {
            try? await Task.sleep(for: .seconds(2))
            if toast == message { withAnimation(.snappy) { toast = nil } }
        }
    }
}
