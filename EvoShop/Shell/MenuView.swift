import SwiftUI

struct MenuView: View {
    @Environment(AppStore.self) private var store
    @State private var department: Department?

    private let experiences: [(String, String, Route)] = [
        ("Book a Trip", "pexels-vome-3800412.jpg?v=1764072681", .trips),
        ("Reserve a Rental", "rhythm-fist-bump-mob.webp?v=1763748512", .rentals),
        ("Service Your Gear", "about_us_village_sports.webp?v=1764360199", .services),
        ("Join Membership", "desktopSkiers.webp?v=1766079948", .membership),
        ("Explore evo", "about_us_travel6b.webp?v=1764367329", .about),
        ("Ask an Expert", "rhythm-fist-bump-mob.webp?v=1763748512", .contact),
        ("Find a Store", "store_connect_with_us.webp?v=1764072681", .locations),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let department { submenu(department) } else { main }
            }
            .padding(.horizontal, 16).padding(.top, SiteHeader.height).padding(.bottom, 100)
        }
        .background(Color.white)
        .foregroundStyle(Color.ink)
        .buttonStyle(.plain)
    }

    @ViewBuilder private var main: some View {
        ForEach(["ski", "snowboard", "bike", "wake", "skate", "travel", "outerwear"].map(Catalog.department)) { item in
            row(item.name, chevron: "chevron.right") { withAnimation(.snappy) { department = item } }
        }
        row("Mens") { store.open(.list(.mens)) }
        row("Womens") { store.open(.list(.womens)) }
        row("Only at evo") { store.open(.list(.onlyAtEvo)) }
        row("Brands") { store.open(.brands) }
        row("Sale", color: .rust) { store.open(.list(.sale)) }
        Divider().padding(.vertical, 12)
        ForEach(experiences, id: \.0) { title, image, route in
            Button { store.open(route) } label: {
                HStack(spacing: 14) {
                    RemoteImage(source: image, width: 200).frame(width: 60, height: 60).clipShape(.rect(cornerRadius: 12))
                    Text(title).font(.bold(16))
                    Spacer()
                }
                .padding(.vertical, 7).contentShape(.rect)
            }
        }
        Divider().padding(.vertical, 12)
        row(store.user.map { "Hi, \($0.firstName)" } ?? "Sign In For Rewards") { store.open(.account) }
        row("Wishlist") { store.open(.wishlist) }
        row("Track Order") { store.open(.trackOrder) }
    }

    @ViewBuilder private func submenu(_ item: Department) -> some View {
        HStack {
            Button { withAnimation(.snappy) { department = nil } } label: {
                HStack(spacing: 12) { Image(systemName: "chevron.left").font(.system(size: 13, weight: .bold)); Text(item.name).font(.bold(17)) }
                    .frame(height: 50).contentShape(.rect)
            }
            .accessibilityLabel("Back to main menu")
            Spacer()
            Button { store.open(.list(.department(item))) } label: {
                Text("Shop All").font(.bold(14)).padding(.bottom, 3).overlay(alignment: .bottom) { Rectangle().frame(height: 2) }.frame(height: 50).contentShape(.rect)
            }
        }
        ForEach(item.categories, id: \.self) { id in row(Catalog.categoryName(id)) { store.open(.list(.category(id))) } }
        RemoteCard(department: item).padding(.top, 20)
    }

    private struct RemoteCard: View {
        @Environment(AppStore.self) private var store
        let department: Department
        var body: some View {
            Button { store.open(.list(.department(department))) } label: {
                PhotoCard(title: "Explore \(department.name)", image: department.image, height: 220, alignment: .bottomLeading, size: 28)
            }
        }
    }

    private func row(_ title: String, chevron: String? = nil, color: Color = .ink, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title).font(.bold(17)).foregroundStyle(color)
                Spacer()
                if let chevron { Image(systemName: chevron).font(.system(size: 13, weight: .bold)) }
            }
            .frame(minHeight: 52).contentShape(.rect)
        }
    }
}

struct SearchOverlay: View {
    @Environment(AppStore.self) private var store
    private let popular = ["Skis", "Snowboard boots", "Goggles", "Burton", "Jacket", "Santa Cruz", "Duffel"]

    var body: some View {
        let results = Catalog.search(store.query)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if store.query.trimmingCharacters(in: .whitespaces).isEmpty {
                    Text("Popular searches").font(.headline(22)).padding(.vertical, 12)
                    ForEach(popular, id: \.self) { term in
                        Button { store.open(.search(term)) } label: {
                            Label(term, systemImage: "magnifyingglass").font(.body(16)).frame(maxWidth: .infinity, minHeight: 46, alignment: .leading).contentShape(.rect)
                        }
                    }
                } else if results.isEmpty {
                    EmptyState(icon: "magnifyingglass", title: "No matches", message: "Try a brand, a sport or a type of gear.")
                } else {
                    ForEach(results.prefix(8)) { product in
                        Button { store.query = ""; store.open(.product(product)) } label: {
                            HStack(spacing: 14) {
                                RemoteImage(source: product.image, width: 200, mode: .fit, blend: true).frame(width: 60, height: 60).clipShape(.rect(cornerRadius: 10))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(product.title).font(.bold(14)).lineLimit(2).multilineTextAlignment(.leading)
                                    PriceView(product: product, size: 13)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 7).contentShape(.rect)
                        }
                        .accessibilityIdentifier("suggestion")
                    }
                    Button("See all \(results.count) results") { let query = store.query; store.query = ""; store.open(.search(query)) }
                        .buttonStyle(PillButton(kind: .outline)).padding(.top, 16)
                }
            }
            .padding(.horizontal, 16).padding(.top, SiteHeader.height).padding(.bottom, 120)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color.white).foregroundStyle(Color.ink).buttonStyle(.plain)
    }
}
