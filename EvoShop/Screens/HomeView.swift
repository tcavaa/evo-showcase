import SwiftUI

struct HomeView: View {
    private let stories: [(title: String, image: String, route: Route)] = [
        ("Best Ski Boots of 2027", "BestSkiBoots.jpg?v=1796928021", .list(.category("ski-boots"))),
        ("GORE-TEX: Built for the Elements", "Screenshot_2026-12-03_154136.png?v=1796337717", .list(.category("jackets"))),
        ("One Ski. Every Run.", "OneSkiQuiver.jpg?v=1796928021", .list(.category("skis"))),
        ("FASE: The Future of Fast Entry", "FASE.jpg?v=1796928022", .list(.category("snowboard-bindings"))),
    ]
    private let crew: [(title: String, button: String, image: String, route: Route)] = [
        ("The evo Boot Fit Experience", "Learn about Boot Fit", "evo-fit.jpg?v=1759515250", .services),
        ("Tune Up, Roll Out", "Learn about Service", "repair-tune-shop.jpg?v=1759515167", .services),
        ("Rent or Demo the Latest Gear", "Book Now", "kids-season-rentals.jpg?v=1759512613", .rentals),
    ]
    private let layers = Catalog.products(in: "jackets") + Catalog.products(in: "pants")

    var body: some View {
        SitePage(breadcrumb: false) {
            LazyVStack(spacing: 56) {
                HeroBanner(eyebrow: "Dial in your setup", title: "2027 SKI GEAR", image: "26-SkiHardgoods-mble-hero_b9fe0940-3642-4ac2-9258-2ad9ca6747b6.jpg?v=1798045417",
                           color: .sun, height: 400, route: .list(.department(Catalog.department("ski"))))
                VStack(spacing: 24) {
                    SectionTitle(accent: "Gear Up", text: "for the Season")
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16) {
                        ForEach(Catalog.departments.prefix(6)) { item in
                            NavigationLink(value: Route.list(.department(item))) { PhotoCard(title: item.name, image: item.image, height: 212) }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                CardCarousel(items: stories.map { .init(title: $0.title, image: $0.image, route: $0.route) }, height: 330, alignment: .bottomLeading)
                VStack(spacing: 24) {
                    SectionTitle(text: "Featured Brands", action: ("View all", .brands))
                    CardCarousel(items: Catalog.featuredBrands.map { .init(title: $0.name, image: $0.image, route: .list(.brand($0.name))) }, height: 330, alignment: .center, size: 40)
                }
                HeroBanner(eyebrow: "Dial in your setup", title: "The Latest Layers for Winter", image: "26-evergreenouterwear-mble-hero.jpg?v=1798060106",
                           height: 380, route: .list(.department(Catalog.department("outerwear"))))
                VStack(spacing: 24) {
                    SectionTitle(accent: "Build Your Kit", text: "Shop Jackets & Pants", action: ("Shop all", .list(.department(Catalog.department("outerwear")))))
                    ProductRail(products: layers)
                }
                HeroBanner(eyebrow: "Designed to be different", title: "Unique Styles.\nOnly at evo.", image: "26-onlyatevo-hero-mobile.jpg?v=1796247787",
                           button: "Shop the Collection", height: 400, route: .list(.onlyAtEvo))
                VStack(spacing: 24) {
                    SectionTitle(accent: "Winter Clearance", text: "Up to 55% Off", action: ("Shop sale", .list(.sale)))
                    ProductRail(products: Array(ProductList.sale.products.prefix(12)))
                }
                VStack(spacing: 24) {
                    SectionTitle(accent: "Fresh Snow.", text: "Final evoTrip Spots.", action: ("View all", .trips))
                    CardCarousel(items: Trip.all.prefix(5).map { .init(title: $0.name, subtitle: "\($0.dates) · from \(Double($0.price).wholeMoney)", image: $0.image, route: .trip($0)) },
                                 height: 340, alignment: .bottomLeading)
                }
                VStack(spacing: 24) {
                    SectionTitle(accent: "Connect", text: "with Our Crew")
                    CardCarousel(items: crew.map { .init(title: $0.title, subtitle: $0.button, image: $0.image, route: $0.route) }, height: 320, alignment: .bottomLeading)
                }
                VStack(spacing: 24) {
                    SectionTitle(text: "Featured Guides & Reviews", action: ("View all", .guides))
                    CardCarousel(items: Guide.all.map { .init(title: $0.title, subtitle: $0.sport, image: $0.image, route: .guide($0)) }, height: 300, alignment: .bottomLeading)
                }
                HeroBanner(title: "This is evo", image: "this-is-evo.jpg?v=1758812086", button: "See How We Roll", height: 340, route: .about)
            }
        }
    }
}

/// Swipeable photo cards with the thin progress bar used across the site.
struct CardCarousel: View {
    struct Item: Hashable { let title: String; var subtitle = ""; let image: String; let route: Route }
    let items: [Item]
    var height: CGFloat = 320
    var alignment: Alignment = .center
    var size: CGFloat = 28
    @State private var progress: CGFloat = 0

    var body: some View {
        VStack(spacing: 28) {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(items, id: \.self) { item in
                        NavigationLink(value: item.route) {
                            PhotoCard(title: item.title, subtitle: item.subtitle, image: item.image, height: height, alignment: alignment, size: size)
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal) { width, _ in width * 0.8 }
                    }
                }
                .scrollTargetLayout()
            }
            .frame(height: height)
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                let range = geometry.contentSize.width + geometry.contentInsets.leading + geometry.contentInsets.trailing - geometry.containerSize.width
                return range > 0 ? min(max((geometry.contentOffset.x + geometry.contentInsets.leading) / range, 0), 1) : 0
            } action: { _, value in progress = value }
            GeometryReader { proxy in
                let bar = proxy.size.width / CGFloat(max(items.count, 1))
                Capsule().fill(Color.hairline)
                    .overlay(alignment: .leading) { Capsule().fill(Color.ink).frame(width: bar).offset(x: progress * (proxy.size.width - bar)) }
            }
            .frame(height: 4).padding(.horizontal, 16).accessibilityHidden(true)
        }
    }
}
