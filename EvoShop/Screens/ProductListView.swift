import SwiftUI

enum SortOrder: String, CaseIterable, Identifiable {
    case featured = "Featured", priceLow = "Price (low to high)", priceHigh = "Price (high to low)", percentOff = "Percent Off", rated = "Best Rated"
    var id: Self { self }
}

struct ProductFilter: Equatable {
    var sort = SortOrder.featured
    var categories: Set<String> = []
    var brands: Set<String> = []
    var maxPrice: Double?
    var saleOnly = false
    var count: Int { categories.count + brands.count + (maxPrice == nil ? 0 : 1) + (saleOnly ? 1 : 0) }

    func apply(to products: [Product]) -> [Product] {
        let matches = products.filter {
            (categories.isEmpty || categories.contains($0.category)) && (brands.isEmpty || brands.contains($0.brand))
                && $0.price <= maxPrice ?? .infinity && (!saleOnly || $0.isOnSale)
        }
        return switch sort {
        case .featured: matches
        case .priceLow: matches.sorted { $0.price < $1.price }
        case .priceHigh: matches.sorted { $0.price > $1.price }
        case .percentOff: matches.sorted { $0.percentOff > $1.percentOff }
        case .rated: matches.sorted { ($0.rating, $0.reviewCount) > ($1.rating, $1.reviewCount) }
        }
    }
}

struct ProductListView: View {
    let list: ProductList
    var body: some View {
        SitePage {
            if case .department(let department) = list { subcategories(department) }
            FilterableGrid(title: list.title, products: list.products)
        }
    }

    private func subcategories(_ department: Department) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(department.categories, id: \.self) { id in
                    NavigationLink(value: Route.list(.category(id))) {
                        VStack(spacing: 8) {
                            RemoteImage(source: Catalog.products(in: id).first?.image ?? "", width: 240, mode: .fit, blend: true)
                                .frame(width: 92, height: 92).clipShape(.rect(cornerRadius: 18))
                            Text(Catalog.categoryName(id)).font(.bold(13)).multilineTextAlignment(.center).lineLimit(2).frame(width: 92)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 10)
    }
}

struct FilterableGrid: View {
    let title: String
    let products: [Product]
    @State private var filter = ProductFilter()
    @State private var showingFilter = false

    var body: some View {
        let visible = filter.apply(to: products)
        VStack(spacing: 14) {
            Text(title).font(.headline(32)).multilineTextAlignment(.center).padding(.horizontal, 16).accessibilityAddTraits(.isHeader)
            Button { showingFilter = true } label: {
                Label(filter.count == 0 ? "Filter & Sort" : "Filter & Sort (\(filter.count))", systemImage: "slider.horizontal.3")
            }
            .buttonStyle(PillButton(kind: .outline)).padding(.horizontal, 16).accessibilityIdentifier("filter")
            Text("\(visible.count) \(visible.count == 1 ? "Item" : "Items")").font(.body(15)).accessibilityIdentifier("count")
            if visible.isEmpty {
                EmptyState(icon: "slider.horizontal.3", title: "Nothing matches", message: "Try removing a filter or two.", button: "Clear filters") { filter = ProductFilter() }
            } else {
                ProductGrid(products: visible).padding(.top, 20)
            }
        }
        .fullScreenCover(isPresented: $showingFilter) { FilterView(products: products, filter: $filter) }
    }
}

struct FilterView: View {
    @Environment(\.dismiss) private var dismiss
    let products: [Product]
    @Binding var filter: ProductFilter
    private let prices: [Double] = [50, 100, 250, 500, 1000]

    var body: some View {
        let categories = counts(\.category), brands = counts(\.brand)
        VStack(spacing: 0) {
            HStack {
                Text("Filter & Sort").font(.bold(20))
                Spacer()
                Button("Close", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly).font(.system(size: 20)).frame(width: 44, height: 44)
            }
            .padding(.horizontal, 16).frame(height: 64)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    heading("SORT")
                    ForEach(SortOrder.allCases) { order in option(order.rawValue, selected: filter.sort == order, radio: true) { filter.sort = order } }
                    heading("FILTERS")
                    option("On sale", count: products.count(where: \.isOnSale), selected: filter.saleOnly) { filter.saleOnly.toggle() }
                    if categories.count > 1 {
                        heading("Categories")
                        ForEach(categories, id: \.0) { id, count in
                            option(Catalog.categoryName(id), count: count, selected: filter.categories.contains(id)) { filter.categories.formSymmetricDifference([id]) }
                        }
                    }
                    if brands.count > 1 {
                        heading("Brand")
                        ForEach(brands, id: \.0) { name, count in
                            option(name, count: count, selected: filter.brands.contains(name)) { filter.brands.formSymmetricDifference([name]) }
                        }
                    }
                    heading("Price")
                    ForEach(prices, id: \.self) { price in
                        option("Under $\(Int(price))", count: products.count { $0.price <= price }, selected: filter.maxPrice == price) { filter.maxPrice = filter.maxPrice == price ? nil : price }
                    }
                }
                .padding(.horizontal, 16).padding(.bottom, 24)
            }
            Divider()
            HStack(spacing: 12) {
                Button("Clear") { filter = ProductFilter() }.buttonStyle(PillButton(kind: .outline))
                Button("Show \(filter.apply(to: products).count) items") { dismiss() }.buttonStyle(PillButton()).accessibilityIdentifier("apply-filter")
            }
            .padding(16)
        }
        .foregroundStyle(Color.ink).background(Color.white).buttonStyle(.plain)
    }

    private func counts(_ key: KeyPath<Product, String>) -> [(String, Int)] {
        Dictionary(grouping: products, by: { $0[keyPath: key] }).map { ($0.key, $0.value.count) }.sorted { $0.0.localizedCaseInsensitiveCompare($1.0) == .orderedAscending }
    }
    private func heading(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 14) { Text(text).font(.bold(16)); Divider() }.padding(.top, 26).padding(.bottom, 8)
    }
    private func option(_ title: String, count: Int? = nil, selected: Bool, radio: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: radio ? (selected ? "largecircle.fill.circle" : "circle") : (selected ? "checkmark.square.fill" : "square")).font(.system(size: 20))
                Text(title).font(.body(16))
                Spacer()
                if let count { Text("(\(count))").font(.body(15)).foregroundStyle(Color.subtle) }
            }
            .frame(minHeight: 44).contentShape(.rect)
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct SearchResultsView: View {
    let query: String
    var body: some View {
        let results = Catalog.search(query)
        SitePage {
            if results.isEmpty {
                EmptyState(icon: "magnifyingglass", title: "No results for “\(query)”", message: "Try a brand, a sport or a type of gear.")
            } else {
                FilterableGrid(title: "Results for “\(query)”", products: results)
            }
        }
    }
}

struct BrandsView: View {
    var body: some View {
        SitePage {
            PageTitle(text: "Brands")
            LinkList(rows: Catalog.brands.map { brand in ("mountain.2", brand, "\(ProductList.brand(brand).products.count) products", .list(.brand(brand))) })
        }
    }
}

struct WishlistView: View {
    @Environment(AppStore.self) private var store
    var body: some View {
        SitePage {
            PageTitle(text: "Wishlist")
            if store.wishlist.isEmpty {
                EmptyState(icon: "heart", title: "Nothing saved yet", message: "Tap the heart on anything you like and it will wait for you here.", button: "Shop sale") { store.open(.list(.sale)) }
            } else {
                ProductGrid(products: store.wishlist.compactMap(Catalog.product))
            }
        }
    }
}
