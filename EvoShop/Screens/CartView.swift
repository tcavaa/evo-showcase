import SwiftUI

struct CartView: View {
    @Environment(AppStore.self) private var store
    @State private var code = ""
    @State private var codeFailed = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if !store.cart.isEmpty { Text("Shopping Cart").font(.headline(28)) + Text("  (\(store.cartCount))").font(.body(17)) }
                Spacer()
                Button("Close cart", systemImage: "xmark") { store.toggle(.cart) }.labelStyle(.iconOnly).font(.system(size: 20)).frame(width: 44, height: 44).contentShape(.rect)
            }
            .padding(.horizontal, 16).frame(height: 60)
            if store.cart.isEmpty { empty } else { items; summary }
        }
        .buttonStyle(.plain).foregroundStyle(Color.ink)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(alignment: .bottom) {
            if store.cart.isEmpty {
                RemoteImage(source: "Sidecart-bg.jpg?v=1758729613", width: 1100, background: .white).frame(height: 340)
                    .mask(LinearGradient(colors: [.clear, .black, .black], startPoint: .top, endPoint: .bottom))
                    .ignoresSafeArea()
            }
        }
        .background(Color.white.ignoresSafeArea())
    }

    private var empty: some View {
        VStack(spacing: 10) {
            Text("Shopping Cart").font(.headline(36))
            Text("Your cart is empty.").font(.body(17))
            Button("Continue Shopping") { store.toggle(.cart) }.buttonStyle(PillButton(wide: false)).padding(.top, 20)
            Spacer()
        }
        .padding(.top, 130)
    }

    private var items: some View {
        ScrollView {
            VStack(spacing: 0) {
                freeShipping
                ForEach(store.cart) { line in
                    HStack(alignment: .top, spacing: 14) {
                        Button { store.open(.product(line.product)) } label: {
                            RemoteImage(source: line.image, width: 300, mode: .fit, blend: true).frame(width: 96, height: 96).clipShape(.rect(cornerRadius: 12)).contentShape(.rect)
                        }
                        .accessibilityLabel("View \(line.product.title)")
                        VStack(alignment: .leading, spacing: 5) {
                            Text(line.product.title).font(.bold(15))
                            if !line.options.isEmpty { Text(line.options).font(.body(13)).foregroundStyle(Color.subtle).lineLimit(2) }
                            HStack {
                                Stepper10(quantity: line.quantity, onChange: { quantity in withAnimation(.snappy) { store.setQuantity(quantity, for: line) } }, allowsRemove: true)
                                Spacer()
                                Text((line.product.price * Double(line.quantity)).money).font(.bold(15))
                            }
                            .padding(.top, 6)
                        }
                    }
                    .padding(.vertical, 18)
                    .accessibilityElement(children: .contain).accessibilityIdentifier("cart-line")
                    Divider()
                }
                promo.padding(.vertical, 18)
            }
            .padding(.horizontal, 16)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var freeShipping: some View {
        let remaining = AppStore.freeShippingMinimum - store.subtotal + store.discount
        return VStack(alignment: .leading, spacing: 8) {
            Text(remaining > 0 ? "You're \(remaining.money) away from free shipping" : "You've got free shipping").font(.bold(14))
            ProgressView(value: min(max(1 - remaining / AppStore.freeShippingMinimum, 0), 1)).tint(.evoGreenDark)
        }
        .padding(14).background(Color.mist, in: .rect(cornerRadius: 12))
    }

    @ViewBuilder private var promo: some View {
        if let applied = store.promo {
            HStack {
                Label(applied, systemImage: "tag.fill").font(.bold(15)).foregroundStyle(Color.evoGreenDark)
                Spacer()
                Button { store.removePromo() } label: { Text("Remove").underline().font(.body(14)).frame(minHeight: 44) }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    TextField("Promo code", text: $code).font(.body(16)).textInputAutocapitalization(.characters).autocorrectionDisabled()
                        .padding(.horizontal, 14).frame(height: 48).overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xB9B9B9)))
                        .onSubmit(apply)
                    Button("Apply", action: apply).font(.bold(15)).frame(width: 80, height: 48).overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.ink, lineWidth: 1.5)).contentShape(.rect)
                }
                Text(codeFailed ? "That code isn't valid" : "Try \(AppStore.promoCode) for 10% off").font(.body(13)).foregroundStyle(codeFailed ? Color.rust : .subtle)
            }
        }
    }
    private func apply() { codeFailed = !store.applyPromo(code); if !codeFailed { code = "" } }

    private var summary: some View {
        VStack(spacing: 9) {
            AmountRow(label: "Subtotal", value: store.subtotal.money)
            if store.discount > 0 { AmountRow(label: "Discount", value: "-\(store.discount.money)", color: .evoGreenDark) }
            AmountRow(label: "Shipping", value: store.shipping == 0 ? "Free" : store.shipping.money)
            Button("Checkout") { store.overlay = .checkout }.buttonStyle(PillButton()).padding(.top, 8).accessibilityIdentifier("checkout")
        }
        .padding(16).background(Color.white.shadow(color: .black.opacity(0.08), radius: 10, y: -4).ignoresSafeArea())
    }
}

struct CheckoutView: View {
    @Environment(AppStore.self) private var store
    @State private var delivery = DeliveryMethod.standard
    @State private var addressIndex = 0
    @State private var cardIndex = 0
    @State private var placing = false
    @State private var placed: Order?

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Image("Logo").resizable().scaledToFit().frame(height: 38).foregroundStyle(Color.evoGreen)
                if placed == nil {
                    HStack {
                        Button { store.overlay = .cart } label: { Label("Cart", systemImage: "chevron.left").font(.bold(15)).frame(height: 44).contentShape(.rect) }
                        Spacer()
                    }
                }
            }
            .padding(.horizontal, 16).frame(height: 60)
            Divider()
            if let placed { confirmation(placed) } else if let user = store.user { form(user) } else { signIn }
        }
        .buttonStyle(.plain).foregroundStyle(Color.ink).background(Color.white)
        .interactiveDismissDisabled(placing)
    }

    private var signIn: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Sign in to check out").font(.headline(34))
                Text("Your saved address and card will be ready to go.").font(.body(16)).foregroundStyle(Color.subtle)
                LoginForm {}.padding(.top, 16)
            }
            .padding(20)
        }
    }

    private func form(_ user: User) -> some View {
        let shipping = delivery.price ?? store.shipping
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("Checkout").font(.headline(36))
                    section("Ship to") {
                        ForEach(user.addresses.indices, id: \.self) { index in
                            let address = user.addresses[index]
                            choice(address.label, "\(address.street)\n\(address.city)", selected: addressIndex == index) { addressIndex = index }
                        }
                    }
                    section("Delivery") {
                        ForEach(DeliveryMethod.allCases) { method in
                            let price = method.price ?? store.shipping
                            choice(method.rawValue, method.detail, trailing: price == 0 ? "Free" : price.money, selected: delivery == method) { delivery = method }
                        }
                    }
                    section("Payment") {
                        ForEach(user.cards.indices, id: \.self) { index in choice(user.cards[index], "Demo card, nothing is charged", selected: cardIndex == index) { cardIndex = index } }
                    }
                    section("Order summary") {
                        VStack(spacing: 10) {
                            ForEach(store.cart) { line in AmountRow(label: "\(line.quantity) × \(line.product.title)", value: (line.product.price * Double(line.quantity)).money) }
                            Divider()
                            AmountRow(label: "Subtotal", value: store.subtotal.money)
                            if store.discount > 0 { AmountRow(label: "Discount", value: "-\(store.discount.money)", color: .evoGreenDark) }
                            AmountRow(label: "Shipping", value: shipping == 0 ? "Free" : shipping.money)
                            AmountRow(label: "Tax", value: store.tax.money)
                            AmountRow(label: "Total", value: (store.subtotal - store.discount + shipping + store.tax).money, strong: true)
                        }
                        .card()
                    }
                }
                .padding(20)
            }
            Divider()
            Button {
                placing = true
                Task {
                    try? await Task.sleep(for: .seconds(0.9))
                    withAnimation { placed = store.placeOrder(address: user.addresses[addressIndex], delivery: delivery, card: user.cards[cardIndex]) }
                    placing = false
                }
            } label: { if placing { ProgressView().tint(.white) } else { Text("Place Order") } }
            .buttonStyle(PillButton()).disabled(placing || store.cart.isEmpty).padding(16).accessibilityIdentifier("place-order")
        }
    }

    private func confirmation(_ order: Order) -> some View {
        ScrollView {
            VStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 60)).foregroundStyle(Color.evoGreen).padding(.top, 50)
                Text("You're all set").font(.headline(40))
                Text("Order \(order.id) is in. We'll have it on the move soon.").font(.body(17)).multilineTextAlignment(.center)
                VStack(spacing: 10) {
                    AmountRow(label: "Total", value: order.total.money, strong: true)
                    AmountRow(label: "Estimated arrival", value: order.estimate.medium)
                    AmountRow(label: "Points earned", value: "+\(Int(order.subtotal - order.discount))", color: .evoGreenDark)
                }
                .card().padding(.vertical, 16)
                Button("View Order") { store.path = [.account, .orders, .order(order.id)]; store.overlay = nil }.buttonStyle(PillButton()).accessibilityIdentifier("view-order")
                Button("Keep Shopping") { store.goHome() }.buttonStyle(PillButton(kind: .outline))
            }
            .padding(24)
        }
        .sensoryFeedback(.success, trigger: order.id)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) { Text(title).font(.bold(18)); content() }
    }
    private func choice(_ title: String, _ detail: String, trailing: String = "", selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle").font(.system(size: 20))
                VStack(alignment: .leading, spacing: 3) { Text(title).font(.bold(15)); Text(detail).font(.body(14)).foregroundStyle(Color.subtle) }
                Spacer()
                Text(trailing).font(.bold(15))
            }
            .padding(15).multilineTextAlignment(.leading)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected ? Color.ink : .hairline, lineWidth: 1.5)).contentShape(.rect)
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
