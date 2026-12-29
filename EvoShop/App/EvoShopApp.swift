import SwiftUI

@main
struct EvoShopApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(\.locale, Locale(identifier: "en_US"))
                .tint(.ink)
                .preferredColorScheme(.light)
        }
    }
}

/// Laid out like evo.com on a phone: one page stack under a site header,
/// with the menu, search, cart and chat sliding over it.
struct RootView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store
        ZStack(alignment: .top) {
            NavigationStack(path: $store.path) {
                HomeView().navigationDestination(for: Route.self) { $0.destination }
            }
            if store.overlay == .menu { MenuView().transition(.opacity) }
            if store.overlay == .search { SearchOverlay().transition(.opacity) }
            SiteHeader()
                .offset(y: store.headerHidden && store.overlay == nil ? -SiteHeader.height : 0)
                .animation(.easeInOut(duration: 0.25), value: store.headerHidden)
            Color.rust.ignoresSafeArea(edges: .top).frame(height: 0)
            if store.overlay != .cart { ChatButton() }
            if store.overlay == .cart { CartView().transition(.move(edge: .trailing)).zIndex(1) }
            ToastView().zIndex(2)
        }
        .sheet(isPresented: overlay(.chat)) { ChatView() }
        .fullScreenCover(isPresented: overlay(.checkout)) { CheckoutView() }
    }

    private func overlay(_ target: AppStore.Overlay) -> Binding<Bool> {
        Binding { store.overlay == target } set: { if !$0, store.overlay == target { store.overlay = nil } }
    }
}

enum Route: Hashable {
    case list(ProductList), brands, product(Product), ordered(OrderLine), search(String), wishlist
    case account, createAccount, orders, order(String), invoices, invoice(String), trackOrder, addresses, payment
    case trips, trip(Trip), locations, location(StoreLocation)
    case rentals, services, membership, about, contact, help, helpTopic(HelpTopic)
    case guides, guide(Guide)

    var title: String {
        switch self {
        case .list(let list): list.title
        case .brands: "Brands"
        case .product(let product): product.title
        case .ordered(let line): line.title
        case .search: "Search"
        case .wishlist: "Wishlist"
        case .account: "Account"
        case .createAccount: "Create Account"
        case .orders: "Orders"
        case .order(let id): id
        case .invoices: "Invoices"
        case .invoice: "Invoice"
        case .trackOrder: "Track Order"
        case .addresses: "Addresses"
        case .payment: "Payment"
        case .trips: "evoTrip"
        case .trip(let trip): trip.name
        case .locations: "evo Locations"
        case .location(let location): location.name
        case .rentals: "Rentals"
        case .services: "Service"
        case .membership: "Membership"
        case .about: "Our Story"
        case .contact: "Contact Us"
        case .help: "Help Center"
        case .helpTopic(let topic): topic.title
        case .guides: "Guides & Reviews"
        case .guide(let guide): guide.title
        }
    }

    @MainActor @ViewBuilder var destination: some View {
        switch self {
        case .list(let list): ProductListView(list: list)
        case .brands: BrandsView()
        case .product(let product): ProductView(product: product)
        case .ordered(let line): if let product = line.product { ProductView(product: product, ordered: line) }
        case .search(let query): SearchResultsView(query: query)
        case .wishlist: WishlistView()
        case .account: AccountView()
        case .createAccount: CreateAccountView()
        case .orders: OrdersView()
        case .order(let id): OrderDetailView(orderID: id)
        case .invoices: InvoicesView()
        case .invoice(let id): InvoiceView(orderID: id)
        case .trackOrder: TrackOrderView()
        case .addresses: AddressesView()
        case .payment: PaymentView()
        case .trips: TripsView()
        case .trip(let trip): TripView(trip: trip)
        case .locations: LocationsView()
        case .location(let location): LocationView(location: location)
        case .rentals: RentalsView()
        case .services: ServicesView()
        case .membership: MembershipView()
        case .about: AboutView()
        case .contact: ContactView()
        case .help: HelpView()
        case .helpTopic(let topic): HelpTopicView(topic: topic)
        case .guides: GuidesView()
        case .guide(let guide): GuideView(guide: guide)
        }
    }
}

/// Keeps the edge-swipe back gesture working with the system navigation bar hidden.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { viewControllers.count > 1 }
}
