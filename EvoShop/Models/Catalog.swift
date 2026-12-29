import Foundation

struct Category: Hashable, Identifiable {
    let id, name: String
}

struct Department: Hashable, Identifiable {
    let id, name, image: String
    let categories: [String]
}

/// Anything that can be shown as a product grid.
enum ProductList: Hashable {
    case department(Department), category(String), brand(String), mens, womens, sale, onlyAtEvo

    var title: String {
        switch self {
        case .department(let department): department.name
        case .category(let id): Catalog.categoryName(id)
        case .brand(let name): name
        case .mens: "Mens"
        case .womens: "Womens"
        case .sale: "Sale"
        case .onlyAtEvo: "Only at evo"
        }
    }

    var products: [Product] {
        switch self {
        case .department(let department): department.categories.flatMap(Catalog.products(in:))
        case .category(let id): Catalog.products(in: id)
        case .brand(let name): Catalog.products.filter { $0.brand == name }
        case .mens: Catalog.products.filter { $0.title.contains(" Men's") }
        case .womens: Catalog.products.filter { $0.title.contains("Women's") }
        case .sale: Catalog.products.filter(\.isOnSale).sorted { $0.percentOff > $1.percentOff }
        case .onlyAtEvo: Catalog.products.filter { ["evo", "Oyuki", "Season"].contains($0.brand) }
        }
    }

    /// Breadcrumb parent, as on the site ("Ski Shop > Skis").
    var parent: ProductList? {
        guard case .category(let id) = self else { return nil }
        return Catalog.departments.first { $0.categories.contains(id) }.map(ProductList.department)
    }
}

enum Catalog {
    private static let all: [Product] = {
        guard let url = Bundle.main.url(forResource: "catalog", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Product].self, from: data) else {
            assertionFailure("catalog.json is missing or malformed")
            return []
        }
        return decoded
    }()
    static let products = all.filter { $0.archived != true }
    private static let byID = Dictionary(all.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })

    static func product(_ id: String) -> Product? { byID[id] }
    static func products(in category: String) -> [Product] { products.filter { $0.category == category } }
    static func categoryName(_ id: String) -> String { categories.first { $0.id == id }?.name ?? id.capitalized }
    static func department(_ id: String) -> Department { departments.first { $0.id == id } ?? departments[0] }

    static func related(to product: Product) -> [Product] {
        // Beanies aren't a shop category, so they borrow from the closest one.
        let same = products(in: product.category == "beanies" ? "oyuki" : product.category).filter { $0.id != product.id }
        return Array(same.sorted { abs($0.price - product.price) < abs($1.price - product.price) }.prefix(8))
    }

    /// Ski and snowboard pages offer matching bindings, as on the site.
    static func addOns(for product: Product) -> [Product] {
        switch product.category {
        case "skis": Array(products(in: "ski-bindings").prefix(5))
        case "snowboards": Array(products(in: "snowboard-bindings").prefix(5))
        default: []
        }
    }

    static func search(_ query: String) -> [Product] {
        let words = query.lowercased().split(separator: " ")
        guard !words.isEmpty else { return [] }
        return products.filter { product in
            let text = "\(product.title) \(product.brand) \(categoryName(product.category))".lowercased()
            return words.allSatisfy { text.contains($0) }
        }
    }

    static let categories = [
        Category(id: "skis", name: "Skis"), Category(id: "ski-boots", name: "Ski Boots"),
        Category(id: "ski-bindings", name: "Ski Bindings"),
        Category(id: "snowboards", name: "Snowboards"), Category(id: "snowboard-boots", name: "Snowboard Boots"),
        Category(id: "snowboard-bindings", name: "Snowboard Bindings"),
        Category(id: "jackets", name: "Jackets"), Category(id: "pants", name: "Pants & Bibs"),
        Category(id: "goggles", name: "Goggles"), Category(id: "helmets", name: "Snow Helmets"), Category(id: "gloves", name: "Gloves"),
        Category(id: "bikes", name: "Bikes"), Category(id: "bike-helmets", name: "Bike Helmets"),
        Category(id: "wakeboards", name: "Wakeboards"), Category(id: "skateboards", name: "Skateboards"),
        Category(id: "luggage", name: "Bags & Luggage"), Category(id: "oyuki", name: "Neckwear & Accessories"),
    ]

    static let departments = [
        Department(id: "snowboard", name: "Snowboard", image: "26-snowboard-wnl-Category.jpg?v=1790629337",
                   categories: ["snowboards", "snowboard-boots", "snowboard-bindings", "helmets", "goggles"]),
        Department(id: "ski", name: "Ski", image: "26-ski-wnl-Category.jpg?v=1790629361",
                   categories: ["skis", "ski-bindings", "ski-boots", "helmets", "goggles"]),
        Department(id: "outerwear", name: "Outerwear", image: "catagory-card-outerwear-Category_778211de-2ec2-442b-91fa-8ff2d5d5c998.jpg?v=1797793422",
                   categories: ["jackets", "pants", "gloves"]),
        Department(id: "accessories", name: "Snow Accessories", image: "26-accessories-wnl-Category.jpg?v=1797793381",
                   categories: ["goggles", "helmets", "gloves", "oyuki"]),
        Department(id: "bike", name: "Bike", image: "26-mtb-ebikes-homepage-category-tile_91f78750-7b69-404c-a2b4-bcf3e4524b54.jpg?v=1797793482",
                   categories: ["bikes", "bike-helmets"]),
        Department(id: "wake", name: "Wake & Surf", image: "2025_homepage_cta_wake.jpg?v=1768257155", categories: ["wakeboards"]),
        Department(id: "skate", name: "Skate", image: "impact-ats-mob.jpg?v=1763746469", categories: ["skateboards"]),
        Department(id: "travel", name: "Travel", image: "26-Evo-Evo_Trip_Bag_Collection-CTA-1-753x909.png?v=1793293588", categories: ["luggage"]),
    ]

    static let brands = Set(products.map(\.brand)).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }

    static let featuredBrands: [(name: String, image: String)] = [
        ("Arc'teryx", "27-arcteryx-BrandCard_8df0ff15-d612-41c5-9bef-f0c7b6eed0f1.jpg?v=1793664190"),
        ("Burton", "27-burton-web_BrandCard_1a1cf087-2126-405d-941e-c72f9f491029.jpg?v=1797793798"),
        ("Oyuki", "26-oyuki-limited_outerwear-CTA.jpg?v=1798488735"),
        ("Santa Cruz", "25off40off-SantaCruz-homepage-cta_5c09edf3-1501-472a-b2c9-96d5014983a6.jpg?v=1798488367"),
    ]

    /// Short copy written for this showcase, by category.
    static func copy(for product: Product) -> (summary: String, features: [String]) {
        let name = product.title
        return switch product.category {
        case "skis": ("\(name) is built for days that start on groomers and end wherever the snow is still good. Predictable edge hold, an easy release, and enough backbone to stay calm when the pace picks up.",
                      ["Wood core for a lively, damp feel", "Rocker in the tip, camber underfoot", "Full-length steel edges", "Sold flat: add bindings and we'll mount them free"])
        case "snowboards": ("\(name) keeps things simple: strap in, point it, have fun. It is forgiving at slow speeds, locked in on edge, and happy to leave the ground.",
                            ["Responsive wood core", "Fast, low-maintenance base", "Works with all major binding systems", "Free mounting with bindings"])
        case "ski-boots", "snowboard-boots": ("Good days start with happy feet. \(name) pairs a heat-moldable liner with a secure, even wrap, so you can spend your energy on the riding.",
                                              ["Heat-moldable liner", "Even closure with no hot spots", "Grippy outsole for icy parking lots", "Pair with an in-store evo Boot Fit"])
        case "ski-bindings", "snowboard-bindings": ("\(name) delivers a direct connection and dependable performance lap after lap, whatever board or ski you put under it.",
                                                    ["Strong power transfer", "Quick entry and exit", "Tool-friendly adjustments", "Free mounting when bought with a setup"])
        case "jackets", "pants": ("Storm-ready without the bulk. \(name) blocks wind and wet, breathes on the bootpack, and has room for layers when it gets properly cold.",
                                  ["Waterproof, breathable shell", "Sealed seams where it counts", "Vents to dump heat fast", "Pockets for pass, phone and snacks"])
        case "goggles": ("See the line before you ride it. \(name) offers a wide field of view, contrast-boosting optics and a comfortable seal that plays nicely with your helmet.",
                         ["Contrast-enhancing lens", "Anti-fog inner treatment", "Triple-layer face foam", "Helmet compatible"])
        case "helmets", "bike-helmets": ("\(name) is light, well vented and comfortable enough to forget about, which is exactly what a helmet should be.",
                                         ["In-mold construction", "Adjustable fit system", "Steady airflow on the climb", "Removable, washable liner"])
        case "bikes": ("Point it uphill, point it downhill, repeat. \(name) balances efficient pedaling with the composure you want when the trail turns rough.",
                       ["Modern trail geometry", "Confident hydraulic disc brakes", "Dropper-ready frame", "Built and tuned by evo mechanics"])
        case "wakeboards": ("\(name) edges hard, lands soft and helps you link more tricks per set, from first wake jumps to dialed doubles.",
                            ["Smooth continuous rocker", "Durable base", "Removable fins", "Fits standard 6-inch bindings"])
        case "skateboards": ("Set up and ready to roll. \(name) comes fully assembled, so the only thing between you and the park is the front door.",
                             ["Maple deck", "Smooth-rolling bearings", "Pre-gripped and assembled", "Made for street and park"])
        case "luggage": ("\(name) is made for early flights, long shuttles and trailhead mornings. Tough where it gets dragged, organized where it counts.",
                         ["Hard-wearing fabric", "Smart internal organization", "Comfortable carry options", "Lockable main zippers"])
        case "beanies": ("\(name) is soft, warm and low-key enough to live on your head from first chair to last call.",
                         ["Warm, stretchy knit", "Fold-up ribbed cuff", "One size fits most", "Backed by our 366-day returns"])
        case "gloves": ("\(name) is the kind of small upgrade you notice every single lap. Comfortable, tough and ready for a full season.",
                                     ["Built for daily use", "Secure, comfortable grip", "Easy to use with cold hands", "Backed by our 366-day returns"])
        default: ("Designed by the people who ride with it. \(name) comes from evo's own family of brands and gets tested by our crew all season long.",
                  ["Only at evo", "Crew tested", "Made to last more than one season", "Backed by our 366-day returns"])
        }
    }
}
