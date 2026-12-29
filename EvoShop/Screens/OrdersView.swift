import SwiftUI

struct StatusBadge: View {
    let status: OrderStatus
    var body: some View {
        let color: Color = switch status {
        case .processing, .shipped: .slate
        case .delivered: .evoGreenDark
        case .returnStarted, .refunded, .cancelled: .rust
        }
        Label(status.rawValue, systemImage: status.icon).font(.bold(13)).foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 6).background(color.opacity(0.12), in: .capsule)
    }
}

extension View {
    /// White rounded card on the grey order pages.
    func orderCard() -> some View {
        self.frame(maxWidth: .infinity, alignment: .leading)
            // The shadow belongs to the card shape only, so photos and text inside don't cast their own.
            .background { RoundedRectangle(cornerRadius: 20).fill(.white).shadow(color: .black.opacity(0.05), radius: 6, y: 2) }
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.07)))
    }
}

struct GreenOutlineButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.bold(15)).foregroundStyle(Color.evoGreenDark)
            .padding(.horizontal, 14).frame(minHeight: 44)
            .background(.white, in: .rect(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.hairline, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.6 : 1).contentShape(.rect)
    }
}

struct OrderCard: View {
    @Environment(AppStore.self) private var store
    let order: Order
    var large = false

    var body: some View {
        NavigationLink(value: Route.order(order.id)) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    ForEach(order.lines.prefix(large ? 2 : 3)) { line in
                        RemoteImage(source: line.image, width: large ? 480 : 300, mode: .fit, background: .white)
                            .frame(width: large ? 150 : 84, height: large ? 150 : 84)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(order.headline).font(.bold(large ? 21 : 18))
                    Text("\(order.id) · \(order.total.money) USD").font(.body(14)).foregroundStyle(Color.subtle).lineLimit(1).minimumScaleFactor(0.8)
                }
                .padding(.trailing, 118)
            }
            .padding(16).orderCard().contentShape(.rect).accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain).accessibilityIdentifier("order-card")
        .overlay(alignment: .bottomTrailing) {
            Button("Buy again") { store.reorder(order) }.buttonStyle(GreenOutlineButton()).padding(16)
        }
    }
}

struct OrdersView: View {
    @Environment(AppStore.self) private var store
    @State private var filter = "All"

    private var visible: [Order] {
        switch filter {
        case "Open": store.orders.filter(\.status.isOpen)
        case "Delivered": store.orders.filter { $0.status == .delivered }
        case "Returns": store.orders.filter { [.returnStarted, .refunded, .cancelled].contains($0.status) }
        default: store.orders
        }
    }

    var body: some View {
        SitePage(background: Color(hex: 0xF7F7F7)) {
            VStack(spacing: 16) {
                if let user = store.user {
                    HStack {
                        Text("Welcome, \(user.firstName)! You have \(user.points.formatted(.number.locale(Locale(identifier: "en_US")))) points").font(.bold(17))
                        Spacer(minLength: 16)
                        NavigationLink("View Rewards", value: Route.membership).buttonStyle(GreenOutlineButton())
                    }
                    .padding(16).orderCard()
                }
                HStack {
                    Text(filter == "All" ? "Orders" : filter).font(.headline(30))
                    Spacer()
                    Menu {
                        Picker("Show", selection: $filter) { ForEach(["All", "Open", "Delivered", "Returns"], id: \.self) { Text($0) } }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease").font(.system(size: 18, weight: .semibold)).foregroundStyle(Color.evoGreenDark)
                            .frame(width: 48, height: 44).background(.white, in: .rect(cornerRadius: 13))
                            .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.hairline, lineWidth: 1.5))
                    }
                    .accessibilityLabel("Filter orders").accessibilityIdentifier("filter-orders")
                }
                if visible.isEmpty {
                    EmptyState(icon: "shippingbox", title: "No orders here", message: "When you place an order, you can follow it from this page.", button: "Start shopping") { store.goHome() }
                } else {
                    ForEach(visible) { order in OrderCard(order: order, large: order.id == visible.first?.id) }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct OrderDetailView: View {
    @Environment(AppStore.self) private var store
    let orderID: String
    @State private var showProgress = false
    @State private var confirmReturn = false
    @State private var confirmCancel = false

    var body: some View {
        SitePage(background: Color(hex: 0xF7F7F7)) {
            if let order = store.order(orderID) { detail(order) }
            else { EmptyState(icon: "shippingbox", title: "Order not found", message: "Sign in to see your orders.", button: "Sign in") { store.open(.account) } }
        }
    }

    private func detail(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Order \(order.id)").font(.bold(20)).minimumScaleFactor(0.8).lineLimit(1).accessibilityIdentifier("order-title")
                    Text("Confirmed \(order.placed.short)").font(.body(15)).foregroundStyle(Color.subtle)
                }
                Spacer(minLength: 12)
                Button("Buy again") { store.reorder(order) }.buttonStyle(GreenOutlineButton())
            }
            delivery(order)
            VStack(alignment: .leading, spacing: 20) {
                ForEach(order.lines) { line in
                    Button { if let product = Catalog.product(line.productID) { store.open(.product(product)) } } label: { OrderLineRow(line: line) }.buttonStyle(.plain)
                }
                VStack(spacing: 10) { OrderTotals(order: order) }
            }
            .padding(16).orderCard()
            VStack(alignment: .leading, spacing: 0) {
                info("Contact", store.user?.email ?? "")
                Divider()
                info("Ship to", "\(order.address.name)\n\(order.address.street)\n\(order.address.city)\nUnited States")
                Divider()
                info("Method", order.carrier)
                Divider()
                info("Payment", order.payment)
            }
            .orderCard()
            VStack(spacing: 12) {
                NavigationLink("View Invoice", value: Route.invoice(order.id)).buttonStyle(PillButton()).accessibilityIdentifier("view-invoice")
                if order.status == .delivered { Button("Start a Return") { confirmReturn = true }.buttonStyle(PillButton(kind: .outline)) }
                if order.status == .processing { Button("Cancel Order") { confirmCancel = true }.buttonStyle(PillButton(kind: .outline)) }
                NavigationLink("Get Help With This Order", value: Route.contact).font(.bold(15)).frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 16)
        .alert("Start a return?", isPresented: $confirmReturn) {
            Button("Start Return") { store.requestReturn(order.id); store.show("Return started") }
            Button("Not Now", role: .cancel) {}
        } message: { Text("We'll email a shipping label for order \(order.id).") }
        .alert("Cancel this order?", isPresented: $confirmCancel) {
            Button("Cancel Order", role: .destructive) { store.cancel(order.id); store.show("Order cancelled") }
            Button("Keep Order", role: .cancel) {}
        } message: { Text("It hasn't shipped yet, so you won't be charged.") }
    }

    private func delivery(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Button { withAnimation(.snappy) { showProgress.toggle() } } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(order.headline).font(.bold(21))
                        Text(order.delivered.map { "\($0.short) at \($0.time)" } ?? (order.status == .cancelled ? "Your card was not charged" : order.arrival))
                            .font(.body(14)).foregroundStyle(Color.subtle)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 15, weight: .semibold)).rotationEffect(.degrees(showProgress ? 90 : 0))
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityIdentifier("order-progress")
            if showProgress { timeline(order) }
            if let tracking = order.tracking {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 10) {
                        Image("FedEx").resizable().scaledToFit().frame(width: 38).frame(width: 44, height: 44)
                            .background(Color(hex: 0x491883), in: .rect(cornerRadius: 11)).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(order.carrier)
                            Button { UIPasteboard.general.string = tracking; store.show("Tracking number copied") } label: { Text(tracking).underline() }
                                .buttonStyle(.plain).accessibilityHint("Copies the tracking number")
                        }
                        .font(.body(14)).foregroundStyle(Color.subtle).lineLimit(1)
                    }
                    if order.status == .delivered {
                        Button { store.show("Reviews open in the live app") } label: {
                            HStack(spacing: 4) {
                                Text("Leave review with").font(.body(14))
                                Image("ShopLogo").resizable().scaledToFit().frame(height: 18).offset(y: 1)
                            }
                            .foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 44)
                            .background(Color(hex: 0x5135E3), in: .rect(cornerRadius: 8)).contentShape(.rect)
                        }
                        .buttonStyle(.plain).accessibilityLabel("Leave review with Shop")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14).background(Color(hex: 0xF6F6F6), in: .rect(cornerRadius: 16))
            }
        }
        .padding(16).orderCard()
    }

    private func info(_ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title).foregroundStyle(Color.subtle).frame(width: 84, alignment: .leading)
            Text(text)
            Spacer(minLength: 0)
        }
        .font(.body(15)).padding(16)
    }

    private func timeline(_ order: Order) -> some View {
        let events = order.timeline
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(events.indices, id: \.self) { index in
                let event = events[index]
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 0) {
                        Image(systemName: event.done ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(event.done ? Color.evoGreenDark : .hairline)
                        if index < events.count - 1 { Rectangle().fill(events[index + 1].done ? Color.evoGreenDark : .hairline).frame(width: 2).frame(minHeight: 34) }
                    }
                    VStack(alignment: .leading, spacing: 2) { Text(event.title).font(.bold(16)); Text(event.detail).font(.body(14)).foregroundStyle(Color.subtle) }
                    Spacer()
                    if let date = event.date { Text(date.short).font(.body(14)) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
        }
    }
}

struct OrderLineRow: View {
    let line: OrderLine
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            RemoteImage(source: line.image, width: 300, mode: .fit, background: .white).frame(width: 64, height: 64).clipShape(.rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hairline))
                .overlay(alignment: .topTrailing) {
                    Text("\(line.quantity)").font(.bold(12)).foregroundStyle(.white).frame(width: 22, height: 22)
                        .background(Color.ink, in: .rect(cornerRadius: 7)).offset(x: 6, y: -6).accessibilityLabel("Quantity \(line.quantity)")
                }
            VStack(alignment: .leading, spacing: 3) {
                Text(line.title).font(.body(15))
                if !line.options.isEmpty { Text(line.options.replacingOccurrences(of: " · ", with: " / ")).font(.body(13)).foregroundStyle(Color.subtle).lineLimit(3) }
            }
            Spacer(minLength: 8)
            Text(line.total.money).font(.body(15))
        }
        .multilineTextAlignment(.leading).contentShape(.rect)
    }
}

struct OrderTotals: View {
    let order: Order
    var body: some View {
        AmountRow(label: "Subtotal", value: order.subtotal.money)
        if order.discount > 0 { AmountRow(label: order.discountLabel, value: "- \(order.discount.money)") }
        // Past orders have shipping and tax in their prices, so there is nothing to list.
        if order.shipping > 0 || order.tax > 0 {
            AmountRow(label: "Shipping", value: order.shipping == 0 ? "Free" : order.shipping.money)
            AmountRow(label: "Tax", value: order.tax.money)
        }
        HStack(alignment: .firstTextBaseline) {
            Text("Total").font(.bold(19)); Spacer()
            Text("USD").font(.body(13)).foregroundStyle(Color.subtle)
            Text(order.total.money).font(.bold(19))
        }
    }
}

struct TrackOrderView: View {
    @Environment(AppStore.self) private var store
    @State private var number = ""
    @State private var email = ""
    @State private var result: Order?
    @State private var failed = false

    var body: some View {
        SitePage {
            PageTitle(text: "Track Order")
            VStack(alignment: .leading, spacing: 16) {
                FormField(label: "Order number", text: $number)
                FormField(label: "Email", text: $email, keyboard: .emailAddress, content: .emailAddress)
                Button("Track") {
                    let wanted = number.trimmingCharacters(in: .whitespaces).uppercased()
                    let owner = email.trimmingCharacters(in: .whitespaces).lowercased()
                    let known = owner == store.user?.email.lowercased() ? store.orders
                        : store.user == nil || owner == DemoData.user.email ? DemoData.orders : []
                    result = known.first { $0.id == wanted || $0.id == wanted + "S" }
                    failed = result == nil
                }
                .buttonStyle(PillButton()).disabled(number.isEmpty || !email.isEmail).accessibilityIdentifier("track")
                Button("Try a sample order") { 
                    let own = store.orders.first { $0.tracking != nil }
                    number = (own ?? DemoData.orders[1]).id
                    email = own == nil ? DemoData.user.email : store.user?.email ?? ""
                 }.font(.bold(15)).frame(minHeight: 44).accessibilityIdentifier("sample-order")
                if failed { Text("We couldn't find that order. Check the number and email.").font(.bold(14)).foregroundStyle(Color.rust) }
                if let result {
                    VStack(alignment: .leading, spacing: 10) {
                        StatusBadge(status: result.status)
                        Text(result.id).font(.headline(26)).accessibilityIdentifier("track-result")
                        Text(result.delivered.map { "Delivered \($0.medium)" } ?? result.arrival).font(.body(15))
                        if let tracking = result.tracking { Text("\(result.carrier) · \(tracking)").font(.body(14)).foregroundStyle(Color.subtle) }
                    }
                    .card()
                }
            }
            .padding(.horizontal, 16)
        }
    }
}
