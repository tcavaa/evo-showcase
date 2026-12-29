import SwiftUI

struct ProductView: View {
    @Environment(AppStore.self) private var store
    let product: Product
    /// Set when opened from an order, so the page starts on the color and size that were bought.
    var ordered: OrderLine?
    @State private var colorIndex = 0
    @State private var imageIndex = 0
    @State private var size: String?
    @State private var quantity = 1
    @State private var needsSize = false
    @State private var sheet: Sheet?

    enum Sheet: String, Identifiable { case sizeGuide, stores; var id: Self { self } }

    private var color: Product.Variant { product.colors[colorIndex] }
    private var copy: (summary: String, features: [String]) { Catalog.copy(for: product) }

    var body: some View {
        ScrollViewReader { proxy in
            SitePage {
                VStack(alignment: .leading, spacing: 20) {
                    gallery
                    heading
                    if product.colors.count > 1 || !color.name.isEmpty { Divider(); colors }
                    if !product.sizes.isEmpty { Divider(); sizes.id("sizes") }
                    addOns
                    HStack(spacing: 14) {
                        Stepper10(quantity: quantity) { quantity = $0 }
                        Button("Add to Cart") {
                            if !product.sizes.isEmpty && size == nil {
                                needsSize = true
                                withAnimation { proxy.scrollTo("sizes", anchor: .center) }
                                return
                            }
                            store.add(product, color: color.name, size: size ?? "", quantity: quantity)
                            store.toggle(.cart)
                        }
                        .buttonStyle(PillButton()).accessibilityIdentifier("add-to-cart")
                        .sensoryFeedback(.success, trigger: store.cartCount)
                    }
                    Button { sheet = .stores } label: { RowLabel(icon: "storefront", title: "Find in Store", detail: "See availability near you") }.buttonStyle(.plain)
                    promises
                    details
                }
                .padding(.horizontal, 16)
                VStack(spacing: 20) {
                    SectionTitle(text: "You May Also Like")
                    ProductRail(products: Catalog.related(to: product))
                }
                .padding(.top, 48)
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .sizeGuide: SizeGuideView(category: product.category)
            case .stores: StoreAvailabilityView(product: product)
            }
        }
        .onAppear {
            guard size == nil else { return }
            if product.sizes.count == 1 { size = product.sizes[0].name }
            if let ordered {
                colorIndex = product.colors.firstIndex { $0.name == ordered.color } ?? 0
                size = product.sizes.first { $0.name == ordered.size }?.name
            }
        }
    }

    private var gallery: some View {
        VStack(spacing: 10) {
            TabView(selection: $imageIndex) {
                ForEach(color.images.indices, id: \.self) { index in
                    RemoteImage(source: color.images[index], width: 1200, mode: .fit, blend: true).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .aspectRatio(1, contentMode: .fit).background(Color.mist).clipShape(.rect(cornerRadius: 16))
            .overlay(alignment: .topTrailing) { SaveButton(product: product).padding(4) }
            .accessibilityElement(children: .contain).accessibilityLabel("Product photos")
            if color.images.count > 1 {
                HStack(spacing: 10) {
                    ForEach(color.images.indices, id: \.self) { index in
                        Button { withAnimation { imageIndex = index } } label: { thumbnail(color.images[index], selected: imageIndex == index) }
                            .buttonStyle(.plain).accessibilityLabel("Photo \(index + 1)")
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 9) {
            NavigationLink(value: Route.list(.brand(product.brand))) { Text(product.brand).font(.body(16)) }.buttonStyle(.plain)
            Text(product.title).font(.headline(28)).accessibilityAddTraits(.isHeader).accessibilityIdentifier("product-title")
            Text("SKU# \(product.sku)").font(.body(13)).foregroundStyle(Color.subtle)
            HStack(spacing: 10) {
                Stars(rating: product.rating, size: 17)
                Text("\(product.reviewCount) Reviews").font(.body(15)).foregroundStyle(Color.subtle)
            }
            PriceView(product: product, size: 22).padding(.top, 4)
            Button { store.open(.membership) } label: {
                HStack(spacing: 8) {
                    Image(systemName: "crown")
                    Text("Earn 10% back in rewards. ").font(.bold(14)) + Text(store.user == nil ? "Join Free" : "Learn more").font(.body(14)).underline()
                }
                .frame(minHeight: 32).contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }

    private var colors: some View {
        VStack(alignment: .leading, spacing: 12) {
            (Text("Color: ").font(.bold(16)) + Text(color.name).font(.body(16)))
            HStack(spacing: 10) {
                ForEach(product.colors.indices, id: \.self) { index in
                    Button { colorIndex = index; imageIndex = 0 } label: { thumbnail(product.colors[index].images[0], selected: colorIndex == index) }
                        .buttonStyle(.plain).accessibilityLabel(product.colors[index].name).accessibilityAddTraits(colorIndex == index ? .isSelected : [])
                }
            }
        }
    }

    private var sizes: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                (Text("Size: ").font(.bold(16)) + Text(size ?? "").font(.body(16)))
                Spacer()
                if SizeGuideView.table(for: product.category) != nil {
                    Button { sheet = .sizeGuide } label: { Text("Size Guide").underline().font(.body(14)).frame(minHeight: 32) }.buttonStyle(.plain)
                }
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: product.sizes.contains { $0.name.count > 12 } ? 150 : 76), spacing: 10)], spacing: 10) {
                ForEach(product.sizes, id: \.name) { item in
                    Button { size = item.name; needsSize = false } label: {
                        Text(item.name).font(.body(15)).strikethrough(!item.inStock).lineLimit(2).minimumScaleFactor(0.7).padding(.horizontal, 6)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .foregroundStyle(size == item.name ? .white : item.inStock ? Color.ink : Color(hex: 0xA3A3A3))
                            .background(size == item.name ? Color.ink : .white, in: .rect(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(needsSize ? Color.rust : .hairline, lineWidth: 1.5))
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain).disabled(!item.inStock)
                    .accessibilityIdentifier(item.inStock ? "size" : "size-unavailable")
                    .accessibilityAddTraits(size == item.name ? .isSelected : [])
                }
            }
            if needsSize { Text("Please choose a size").font(.bold(14)).foregroundStyle(Color.rust).accessibilityIdentifier("size-error") }
        }
    }

    @ViewBuilder private var addOns: some View {
        let items = Catalog.addOns(for: product)
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Add a Compatible Binding:").font(.bold(16))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(items) { item in
                            NavigationLink(value: Route.product(item)) {
                                HStack(alignment: .top, spacing: 12) {
                                    RemoteImage(source: item.image, width: 300, mode: .fit, blend: true).frame(width: 84, height: 84).clipShape(.rect(cornerRadius: 10))
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(item.title).font(.bold(14)).lineLimit(3).multilineTextAlignment(.leading)
                                        PriceView(product: item, size: 14)
                                    }
                                    Spacer(minLength: 0)
                                    Image(systemName: "plus.circle").font(.system(size: 22, weight: .light))
                                }
                                .padding(12).frame(width: 310)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hairline, lineWidth: 1.5))
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(2)
                }
            }
        }
    }

    private var promises: some View {
        VStack(spacing: 0) {
            ForEach([("shippingbox", "Free shipping on orders over $50", 0), ("tag", "Lowest price guarantee", 3), ("arrow.uturn.backward", "366 Day Return Policy", 1)], id: \.1) { icon, text, topic in
                NavigationLink(value: Route.helpTopic(HelpTopic.all[topic])) {
                    HStack(spacing: 12) {
                        Image(systemName: icon).frame(width: 24)
                        Text(text).font(.bold(14))
                        Spacer()
                        Text("Details").underline().font(.body(14))
                    }
                    .padding(.vertical, 13).contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16).background(Color.mist, in: .rect(cornerRadius: 16))
    }

    private var details: some View {
        VStack(spacing: 0) {
            Accordion(title: "Description", isOpen: true) { Text(copy.summary).lineSpacing(3) }
            Accordion(title: "Features") {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(copy.features, id: \.self) { Label($0, systemImage: "checkmark") }
                }
            }
            Accordion(title: "Specs") {
                VStack(spacing: 10) {
                    AmountRow(label: "Brand", value: product.brand)
                    AmountRow(label: "Category", value: Catalog.categoryName(product.category))
                    if !product.sizes.isEmpty { AmountRow(label: "Sizes", value: "\(product.sizes.first!.name) – \(product.sizes.last!.name)") }
                    AmountRow(label: "SKU", value: product.sku)
                }
            }
            Accordion(title: "Reviews (sample)") {
                VStack(alignment: .leading, spacing: 18) {
                    review(5, "Exactly what I hoped for", "Showed up fast, looks great, and has already seen a few very good days out.")
                    review(4, "Solid choice", "Good quality and true to size. The crew on chat helped me pick between two options.")
                }
            }
        }
    }
    private func review(_ rating: Double, _ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 5) { Stars(rating: rating); Text(title).font(.bold(15)); Text(text) }
    }

    private func thumbnail(_ source: String, selected: Bool) -> some View {
        RemoteImage(source: source, width: 200, mode: .fit, background: .white).padding(4).frame(width: 58, height: 58)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? Color.ink : .hairline, lineWidth: 2))
            .contentShape(.rect)
    }
}

struct SizeGuideView: View {
    let category: String

    static func table(for category: String) -> [(String, String)]? {
        switch category {
        case "skis": [("Your height", "Ski length"), ("5'0\" – 5'3\"", "148 – 160 cm"), ("5'4\" – 5'7\"", "156 – 170 cm"), ("5'8\" – 5'11\"", "166 – 180 cm"), ("6'0\" and up", "176 – 190 cm")]
        case "snowboards": [("Your weight", "Board length"), ("Under 130 lb", "138 – 149 cm"), ("130 – 160 lb", "148 – 156 cm"), ("160 – 190 lb", "154 – 160 cm"), ("Over 190 lb", "159 cm and up")]
        case "jackets", "pants": [("Chest / waist", "Size"), ("34 – 36\" / 28 – 29\"", "S"), ("37 – 39\" / 30 – 32\"", "M"), ("40 – 42\" / 33 – 35\"", "L"), ("43 – 46\" / 36 – 39\"", "XL")]
        case "helmets", "bike-helmets": [("Head", "Size"), ("51 – 55 cm", "S"), ("55 – 59 cm", "M"), ("59 – 63 cm", "L"), ("63 – 67 cm", "XL")]
        default: nil
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Size Guide").font(.headline(30)).padding(.bottom, 16)
            ForEach(Array((Self.table(for: category) ?? []).enumerated()), id: \.offset) { index, row in
                HStack { Text(row.0); Spacer(); Text(row.1) }.font(index == 0 ? .bold(15) : .body(15)).padding(.vertical, 13)
                Divider()
            }
            Text("A general starting point. Fit varies by brand, so ask our crew if you're between sizes.").font(.body(13)).foregroundStyle(Color.subtle).padding(.top, 16)
        }
        .padding(24).foregroundStyle(Color.ink).frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.medium, .large]).presentationDragIndicator(.visible).presentationBackground(.white)
    }
}

struct StoreAvailabilityView: View {
    let product: Product
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Find in Store").font(.headline(30)).padding(.bottom, 16)
            ForEach(Array(StoreLocation.all.enumerated()), id: \.element) { index, location in
                let stock = (Int(product.id) ?? 0) / (index + 3) % 4
                HStack {
                    VStack(alignment: .leading, spacing: 3) { Text(location.name).font(.bold(16)); Text(location.city).font(.body(14)).foregroundStyle(Color.subtle) }
                    Spacer()
                    Text(stock == 0 ? "Out of stock" : stock < 3 ? "\(stock) left" : "In stock").font(.bold(14)).foregroundStyle(stock == 0 ? Color.subtle : .evoGreenDark)
                }
                .padding(.vertical, 12)
                Divider()
            }
        }
        .padding(24).foregroundStyle(Color.ink).frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.medium, .large]).presentationDragIndicator(.visible).presentationBackground(.white)
    }
}
