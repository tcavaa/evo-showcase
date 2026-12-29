import SwiftUI

struct SectionTitle: View {
    var accent = ""
    let text: String
    var action: (title: String, route: Route)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            (Text(accent.isEmpty ? "" : accent + " ").foregroundStyle(Color.slate) + Text(text))
                .font(.headline(30))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            if let action {
                NavigationLink(value: action.route) { Text(action.title).underline() }.font(.bold(14))
            }
        }
        .padding(.horizontal, 16)
    }
}

/// The site's rounded photo card with a headline over it.
struct PhotoCard: View {
    let title: String
    var subtitle = ""
    let image: String
    var height: CGFloat = 200
    var alignment: Alignment = .center
    var size: CGFloat = 23

    var body: some View {
        RemoteImage(source: image, width: 800)
            .overlay(LinearGradient(colors: [.black.opacity(0.12), .black.opacity(alignment == .center ? 0.3 : 0.65)], startPoint: .top, endPoint: .bottom))
            .overlay(alignment: alignment) {
                VStack(alignment: alignment == .center ? .center : .leading, spacing: 4) {
                    Text(title).font(.headline(size))
                    if !subtitle.isEmpty { Text(subtitle).font(.body(14)) }
                }
                .foregroundStyle(.white)
                .multilineTextAlignment(alignment == .center ? .center : .leading)
                .padding(18)
            }
            .frame(height: height)
            .clipShape(.rect(cornerRadius: 24))
            .contentShape(.rect(cornerRadius: 24))
            .accessibilityElement(children: .combine)
    }
}

/// Full-bleed photo with headline and call to action.
struct HeroBanner: View {
    var eyebrow = ""
    let title: String
    let image: String
    var color: Color = .white
    var button = "Shop Now"
    var height: CGFloat = 420
    let route: Route

    var body: some View {
        NavigationLink(value: route) {
            RemoteImage(source: image, width: 1125)
                .frame(height: height)
                .overlay(LinearGradient(colors: [.black.opacity(0.05), .black.opacity(0.5)], startPoint: .top, endPoint: .bottom))
                .overlay(alignment: .bottom) {
                    VStack(spacing: 10) {
                        if !eyebrow.isEmpty { Text(eyebrow.uppercased()).font(.bold(15)).kerning(0.8).foregroundStyle(.white) }
                        Text(title).font(.headline(42)).foregroundStyle(color).multilineTextAlignment(.center).minimumScaleFactor(0.7)
                        Text(button).font(.bold(16)).foregroundStyle(Color.ink)
                            .padding(.horizontal, 30).frame(height: 48).background(.white, in: .capsule)
                    }
                    .padding(.horizontal, 20).padding(.bottom, 32)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

struct PriceView: View {
    let product: Product
    var size: CGFloat = 15

    var body: some View {
        HStack(spacing: 6) {
            Text(product.price.money).foregroundStyle(product.isOnSale ? Color.rust : .ink)
            if let was = product.compareAt { Text(was.money).strikethrough().foregroundStyle(Color.subtle) }
        }
        .font(size > 18 ? .bold(size) : .body(size))
        .lineLimit(1).minimumScaleFactor(0.75)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(product.compareAt.map { "\(product.price.money), was \($0.money)" } ?? product.price.money)
    }
}

struct Stars: View {
    let rating: Double
    var count: Int?
    var size: CGFloat = 12

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: rating >= Double(star) ? "star.fill" : rating >= Double(star) - 0.5 ? "star.leadinghalf.filled" : "star")
                    .font(.system(size: size)).foregroundStyle(Color.evoGreenDark)
            }
            if let count { Text("(\(count))").font(.body(size + 1)).padding(.leading, 3) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rating.formatted()) out of 5 stars")
    }
}

struct ProductCard: View {
    @Environment(AppStore.self) private var store
    let product: Product

    var body: some View {
        NavigationLink(value: Route.product(product)) {
            VStack(alignment: .leading, spacing: 6) {
                RemoteImage(source: product.image, width: 500, mode: .fit, blend: true)
                    .aspectRatio(1, contentMode: .fit)
                    .clipShape(.rect(cornerRadius: 16))
                    .overlay(alignment: .topLeading) {
                        if product.percentOff >= 5 {
                            Text("\(product.percentOff)% off").font(.bold(11)).foregroundStyle(.white)
                                .padding(.horizontal, 8).padding(.vertical, 4).background(Color.rust, in: .capsule).padding(8)
                        }
                    }
                if product.colors.count > 1 {
                    HStack(spacing: 4) {
                        ForEach(product.colors.prefix(3), id: \.name) { color in
                            RemoteImage(source: color.images[0], width: 80, mode: .fit)
                                .frame(width: 28, height: 28).clipShape(.rect(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.hairline))
                        }
                        if product.colors.count > 3 { Text("+\(product.colors.count - 3)").font(.body(12)).foregroundStyle(Color.subtle) }
                    }
                }
                Text(product.title).font(.bold(14)).lineLimit(3).multilineTextAlignment(.leading).padding(.top, 2)
                PriceView(product: product, size: 14)
                Stars(rating: product.rating, count: product.reviewCount)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("product-card")
        .overlay(alignment: .topTrailing) { SaveButton(product: product) }
    }
}

struct SaveButton: View {
    @Environment(AppStore.self) private var store
    let product: Product

    var body: some View {
        Button {
            store.toggleSaved(product)
            store.show(store.isSaved(product) ? "Saved to your wishlist" : "Removed from your wishlist")
        } label: {
            Image(systemName: store.isSaved(product) ? "heart.fill" : "heart")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(store.isSaved(product) ? Color.rust : .ink)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: store.isSaved(product))
        .accessibilityLabel(store.isSaved(product) ? "Remove from wishlist" : "Save to wishlist")
    }
}

struct ProductRail: View {
    let products: [Product]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(products) { ProductCard(product: $0).frame(width: 164) }
            }
            .scrollTargetLayout()
            .padding(.horizontal, 16)
        }
        .scrollTargetBehavior(.viewAligned)
        .frame(height: 344)
    }
}

struct ProductGrid: View {
    let products: [Product]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 14, alignment: .top), GridItem(.flexible(), alignment: .top)], spacing: 28) {
            ForEach(products) { ProductCard(product: $0) }
        }
        .padding(.horizontal, 16)
    }
}

struct Stepper10: View {
    let quantity: Int
    let onChange: (Int) -> Void
    var allowsRemove = false

    var body: some View {
        HStack(spacing: 0) {
            button(quantity == 1 && allowsRemove ? "trash" : "minus", "Decrease quantity") { onChange(quantity - 1) }
                .disabled(quantity == 1 && !allowsRemove)
            Text("\(quantity)").font(.bold(16)).frame(minWidth: 26).accessibilityIdentifier("quantity")
            button("plus", "Increase quantity") { onChange(quantity + 1) }.disabled(quantity >= 10)
        }
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hairline, lineWidth: 1.5))
    }
    private func button(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).font(.system(size: 14, weight: .semibold)).frame(width: 44, height: 44).contentShape(.rect) }
            .buttonStyle(.plain).accessibilityLabel(label)
    }
}

struct EmptyState: View {
    let icon, title, message: String
    var button = ""
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 42, weight: .light)).foregroundStyle(Color.slate)
            Text(title).font(.headline(28))
            Text(message).font(.body(16)).foregroundStyle(Color.subtle).multilineTextAlignment(.center)
            if !button.isEmpty { Button(button, action: action).buttonStyle(PillButton(wide: false)).padding(.top, 10) }
        }
        .padding(32).frame(maxWidth: .infinity)
    }
}

struct RowLabel: View {
    let icon, title: String
    var detail = ""

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 18)).frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.bold(16))
                if !detail.isEmpty { Text(detail).font(.body(13)).foregroundStyle(Color.subtle) }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.subtle)
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 14).contentShape(.rect)
    }
}

/// Rows separated by hairlines, each pushing a route.
struct LinkList: View {
    let rows: [(icon: String, title: String, detail: String, route: Route)]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(rows.indices, id: \.self) { index in
                NavigationLink(value: rows[index].route) { RowLabel(icon: rows[index].icon, title: rows[index].title, detail: rows[index].detail) }
                    .buttonStyle(.plain)
                if index < rows.count - 1 { Divider() }
            }
        }
        .padding(.horizontal, 16)
    }
}

struct Accordion<Content: View>: View {
    let title: String
    @State var isOpen = false
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.snappy) { isOpen.toggle() } } label: {
                HStack {
                    Text(title).font(.bold(16)).multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "plus").rotationEffect(.degrees(isOpen ? 45 : 0)).font(.system(size: 15, weight: .semibold))
                }
                .padding(.vertical, 16).contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
            if isOpen { content.font(.body(15)).padding(.bottom, 16) }
            Divider()
        }
    }
}

struct FormField: View {
    let label: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var content: UITextContentType?
    var secure = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.bold(14)).accessibilityHidden(true)
            Group {
                if secure { SecureField("", text: $text) } else { TextField("", text: $text) }
            }
            .font(.body(16))
            .keyboardType(keyboard)
            .textContentType(content)
            .textInputAutocapitalization(keyboard == .emailAddress || secure ? .never : .words)
            .autocorrectionDisabled()
            .accessibilityLabel(label)
            .padding(.horizontal, 14).frame(height: 50)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xB9B9B9)))
        }
    }
}

struct AmountRow: View {
    let label, value: String
    var strong = false
    var color: Color = .ink

    var body: some View {
        HStack { Text(label); Spacer(); Text(value) }
            .font(strong ? .bold(18) : .body(15)).foregroundStyle(color)
            .accessibilityElement(children: .combine)
    }
}

struct ToastView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        if let toast = store.toast {
            Text(toast).font(.bold(14)).foregroundStyle(.white)
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(Color.ink, in: .capsule)
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
        }
    }
}

struct PageTitle: View {
    let text: String
    var body: some View {
        Text(text).font(.headline(40)).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 16)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    func card() -> some View {
        self.padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.hairline, lineWidth: 1.5))
    }
}
