import SwiftUI

struct InvoicesView: View {
    @Environment(AppStore.self) private var store
    var body: some View {
        SitePage {
            PageTitle(text: "Invoices")
            if store.orders.isEmpty {
                EmptyState(icon: "doc.text", title: "No invoices yet", message: "You'll find an invoice here for every order you place.")
            } else {
                VStack(spacing: 0) {
                    ForEach(store.orders) { order in
                        NavigationLink(value: Route.invoice(order.id)) {
                            HStack(spacing: 14) {
                                Image(systemName: "doc.text").font(.system(size: 20)).frame(width: 26)
                                VStack(alignment: .leading, spacing: 3) { Text(order.invoiceNumber).font(.bold(16)); Text(order.placed.medium).font(.body(14)).foregroundStyle(Color.subtle) }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 3) { Text(order.total.money).font(.bold(16)); Text(order.paymentLabel).font(.body(14)).foregroundStyle(order.paymentColor) }
                            }
                            .padding(.vertical, 16).contentShape(.rect)
                        }
                        .buttonStyle(.plain).accessibilityIdentifier("invoice-row")
                        Divider()
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
}

extension Order {
    var paymentLabel: String {
        switch status {
        case .refunded: "Refunded"
        case .cancelled: "Void"
        default: "Paid"
        }
    }
    var paymentColor: Color { paymentLabel == "Paid" ? .evoGreenDark : .rust }
}

struct InvoiceView: View {
    @Environment(AppStore.self) private var store
    let orderID: String
    @State private var pdf: URL?

    var body: some View {
        SitePage {
            if let order = store.order(orderID) {
                VStack(spacing: 20) {
                    InvoicePaper(order: order)
                        .background(.white, in: .rect(cornerRadius: 6)).shadow(color: .black.opacity(0.14), radius: 14, y: 4)
                    if let pdf {
                        ShareLink(item: pdf) { Label("Share or Save PDF", systemImage: "square.and.arrow.up") }.buttonStyle(PillButton()).accessibilityIdentifier("share-pdf")
                    }
                }
                .padding(.horizontal, 16).padding(.top, 6)
                .task { pdf = InvoicePaper.pdf(for: order) }
            }
        }
    }
}

struct InvoicePaper: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top) {
                Image("Logo").resizable().scaledToFit().frame(height: 46).foregroundStyle(Color.evoGreen)
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("SAMPLE INVOICE").font(.headline(26))
                    Text(order.paymentLabel.uppercased()).font(.bold(12)).foregroundStyle(order.paymentColor)
                        .padding(.horizontal, 9).padding(.vertical, 3).overlay(Capsule().stroke(order.paymentColor, lineWidth: 1.5))
                }
            }
            HStack(alignment: .top) {
                block("Invoice no.", order.invoiceNumber); Spacer(); block("Date", order.placed.medium)
            }
            HStack(alignment: .top) {
                block("Billed to", "\(order.address.name)\n\(order.address.street)\n\(order.address.city)")
                Spacer(minLength: 12)
                block("From", "evo\n3500 Stone Way N\nSeattle, WA 98103")
            }
            VStack(spacing: 0) {
                HStack { Text("Item"); Spacer(); Text("Qty").frame(width: 34); Text("Amount").frame(width: 84, alignment: .trailing) }.font(.bold(12)).padding(.bottom, 8)
                Rectangle().frame(height: 1.5)
                ForEach(order.lines) { line in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(line.title).font(.bold(13))
                            Text([line.options, line.sku, "\(line.unitPrice.money) each"].filter { !$0.isEmpty }.joined(separator: "\n")).font(.body(11)).foregroundStyle(Color.subtle)
                        }
                        Spacer(minLength: 8)
                        Text("\(line.quantity)").frame(width: 34)
                        Text(line.total.money).frame(width: 84, alignment: .trailing)
                    }
                    .font(.body(13)).padding(.vertical, 11)
                    Rectangle().fill(Color.hairline).frame(height: 1)
                }
            }
            VStack(spacing: 8) { OrderTotals(order: order) }
            block("Payment method", order.payment)
            Text("Sample invoice from an app demo. Not a real purchase or proof of payment.").font(.bold(12))
        }
        .padding(20).foregroundStyle(Color.ink).dynamicTypeSize(.large)
        .overlay {
            Text("SAMPLE").font(.headline(92)).foregroundStyle(Color.ink.opacity(0.07)).rotationEffect(.degrees(-32)).fixedSize()
                .allowsHitTesting(false).accessibilityHidden(true)
        }
        .clipped()
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) { Text(title).font(.body(11)).foregroundStyle(Color.subtle); Text(text).font(.bold(13)) }
    }

    /// Renders the invoice as a one-page vector PDF.
    @MainActor static func pdf(for order: Order) -> URL? {
        let url = URL.temporaryDirectory.appending(path: "\(order.invoiceNumber).pdf")
        let renderer = ImageRenderer(content: InvoicePaper(order: order).frame(width: 460).padding(30).background(.white))
        var written = false
        renderer.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let context = CGContext(url as CFURL, mediaBox: &box, nil) else { return }
            context.beginPDFPage(nil)
            draw(context)
            context.endPDFPage()
            context.closePDF()
            written = true
        }
        return written ? url : nil
    }
}
