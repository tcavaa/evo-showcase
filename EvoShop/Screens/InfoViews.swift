import MapKit
import SwiftUI

struct PageHero: View {
    let title: String
    var subtitle = ""
    let image: String
    var body: some View {
        RemoteImage(source: image, width: 1125).frame(height: 300)
            .overlay(LinearGradient(colors: [.black.opacity(0.1), .black.opacity(0.6)], startPoint: .top, endPoint: .bottom))
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).font(.headline(40)).accessibilityAddTraits(.isHeader)
                    if !subtitle.isEmpty { Text(subtitle).font(.body(16)) }
                }
                .foregroundStyle(.white).padding(20)
            }
    }
}

struct TripsView: View {
    var body: some View {
        SitePage {
            PageHero(title: "evoTrip", subtitle: "Small groups, local guides, great snow.", image: "evotrip.jpg?v=1758811139")
            LazyVStack(spacing: 18) {
                ForEach(Trip.all) { trip in
                    NavigationLink(value: Route.trip(trip)) {
                        PhotoCard(title: trip.name, subtitle: "\(trip.dates) · \(trip.spots) spots left · from \(Double(trip.price).wholeMoney)",
                                  image: trip.image, height: 270, alignment: .bottomLeading, size: 30)
                    }
                    .buttonStyle(.plain).accessibilityIdentifier("trip")
                }
            }
            .padding(16)
        }
    }
}

struct TripView: View {
    let trip: Trip
    @State private var travelers = 1
    @State private var requested = false

    var body: some View {
        SitePage {
            PageHero(title: trip.name, subtitle: trip.place, image: trip.image)
            VStack(alignment: .leading, spacing: 24) {
                Text(trip.summary).font(.body(17)).lineSpacing(4)
                VStack(spacing: 12) {
                    AmountRow(label: "Dates", value: trip.dates)
                    AmountRow(label: "Length", value: "\(trip.days) days")
                    AmountRow(label: "Activity", value: trip.sport)
                    AmountRow(label: "Spots left", value: "\(trip.spots)", color: trip.spots < 4 ? .rust : .ink)
                    AmountRow(label: "Per person", value: trip.price.money, strong: true)
                }
                .card()
                VStack(alignment: .leading, spacing: 0) {
                    Accordion(title: "What's included", isOpen: true) {
                        VStack(alignment: .leading, spacing: 10) { ForEach(["Hand-picked lodging", "Experienced local guides", "Lift access and local transfers", "Daily breakfast and a welcome dinner"], id: \.self) { Label($0, systemImage: "checkmark") } }
                    }
                    Accordion(title: "What to bring") { Text("Your own setup, a beacon, shovel and probe for guided days, and an appetite. Rental gear is available on request.") }
                }
                HStack {
                    Text("Travelers").font(.bold(16)); Spacer()
                    Stepper10(quantity: travelers) { travelers = min($0, trip.spots) }
                }
                Button(requested ? "Request Sent" : "Request \(travelers) \(travelers == 1 ? "Spot" : "Spots") · \((trip.price * Double(travelers)).money)") { requested = true }
                    .buttonStyle(PillButton()).disabled(requested)
                if requested { Text("Nice. In the live app, the evoTrip crew would be in touch within a day.").font(.body(15)) }
            }
            .padding(16).padding(.top, 8)
        }
    }
}

struct LocationsView: View {
    var body: some View {
        SitePage {
            PageHero(title: "evo Locations", subtitle: "Gear, service, rentals and events in one place.", image: "Seattle_store2b.jpg?v=1765918163")
            LazyVStack(spacing: 18) {
                ForEach(StoreLocation.all) { location in
                    NavigationLink(value: Route.location(location)) { PhotoCard(title: location.name, subtitle: location.address, image: location.image, height: 230, alignment: .bottomLeading, size: 30) }
                        .buttonStyle(.plain).accessibilityIdentifier("location")
                }
            }
            .padding(16)
        }
    }
}

struct LocationView: View {
    @Environment(\.openURL) private var openURL
    let location: StoreLocation

    var body: some View {
        let coordinate = CLLocationCoordinate2D(latitude: location.latitude, longitude: location.longitude)
        SitePage {
            PageHero(title: location.name, subtitle: location.tagline, image: location.image)
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Store Hours").font(.headline(24))
                    ForEach(location.hours, id: \.self) { Text($0).font(.body(16)) }
                    Text("Holiday hours may vary").font(.body(14)).foregroundStyle(Color.subtle)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("Location").font(.headline(24))
                    Text("\(location.street)\n\(location.city)").font(.body(16))
                    Map(initialPosition: .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 1500, longitudinalMeters: 1500)), interactionModes: []) {
                        Marker(location.name, coordinate: coordinate).tint(Color.evoGreen)
                    }
                    .frame(height: 200).clipShape(.rect(cornerRadius: 20))
                }
                Button("Get Directions") {
                    let item = MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
                    item.name = location.name
                    item.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault])
                }
                .buttonStyle(PillButton())
                Button(location.phone) { if let url = URL(string: "tel:" + location.phone.filter { $0.isNumber || $0 == "+" }) { openURL(url) } }.buttonStyle(PillButton(kind: .outline)).accessibilityLabel("Call \(location.phone)")
                VStack(alignment: .leading, spacing: 12) {
                    Text("Offerings").font(.headline(24))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                        ForEach(location.offerings, id: \.self) { Text($0).font(.bold(14)).frame(maxWidth: .infinity, minHeight: 42).background(Color.mist, in: .capsule) }
                    }
                }
            }
            .padding(16).padding(.top, 8)
        }
    }
}

struct RentalsView: View {
    @State private var gear = "Skis"
    @State private var place = StoreLocation.all[0]
    @State private var start = Date.now
    @State private var days = 2
    @State private var booked = false
    private let rates = ["Skis": 49.0, "Snowboard": 49.0, "Bike": 89.0]

    var body: some View {
        SitePage {
            PageHero(title: "Rent. Ride. Repeat.", subtitle: "Premium gear, properly fit and ready to go.", image: "evo_Service_Rentals_Hub_Whistler-12.jpg?v=1790294461")
            VStack(alignment: .leading, spacing: 20) {
                Text("Reserve a Rental").font(.headline(30))
                Picker("Gear", selection: $gear) { ForEach(["Skis", "Snowboard", "Bike"], id: \.self) { Text($0) } }.pickerStyle(.segmented)
                VStack(spacing: 4) {
                    HStack { Text("Pick up at"); Spacer(); Picker("Pick up at", selection: $place) { ForEach(StoreLocation.all) { Text($0.name).tag($0) } } }
                    Divider()
                    DatePicker("Start date", selection: $start, in: Date.now..., displayedComponents: .date).frame(minHeight: 48)
                    Divider()
                    HStack { Text("Days"); Spacer(); Stepper10(quantity: days) { days = $0 } }.padding(.top, 6)
                }
                .font(.bold(16)).card()
                AmountRow(label: "Estimated total", value: (rates[gear, default: 49] * Double(days)).money, strong: true)
                Button(booked ? "Reserved" : "Book Now") { withAnimation { booked = true } }.buttonStyle(PillButton()).disabled(booked).accessibilityIdentifier("book-rental")
                if booked { Text("You're on the list for \(place.name) from \(start.medium). Sample booking and rates for this demo.").font(.body(15)) }
            }
            .padding(16).padding(.top, 8)
            .onChange(of: [gear, place.id, start.description, "\(days)"]) { booked = false }
        }
    }
}

struct ServicesView: View {
    private let services: [(String, String, String)] = [
        ("Tune Up, Roll Out", "Waxes, edges, base repair and mounts for skis and boards. Full tunes and builds for bikes.", "repair-tune-shop.jpg?v=1759515167"),
        ("evo Boot Fit", "Sit down with a fitter, get measured, and leave with boots shaped around your feet.", "evo-fit.jpg?v=1759515250"),
        ("Seasonal Rentals", "Growing kids or a one-time trip? Rent the right setup and swap it when you need to.", "kids-season-rentals.jpg?v=1759512613"),
    ]
    var body: some View {
        SitePage {
            PageHero(title: "Service & Repair", subtitle: "Keep your setup dialed all year.", image: "about_us_village_sports.webp?v=1764360199")
            VStack(alignment: .leading, spacing: 32) {
                ForEach(services, id: \.0) { title, text, image in
                    VStack(alignment: .leading, spacing: 10) {
                        RemoteImage(source: image, width: 900).frame(height: 210).clipShape(.rect(cornerRadius: 24))
                        Text(title).font(.headline(28)); Text(text).font(.body(16)).lineSpacing(3)
                    }
                }
                NavigationLink("Find a Shop", value: Route.locations).buttonStyle(PillButton())
            }
            .padding(16).padding(.top, 8)
        }
    }
}

struct MembershipView: View {
    @Environment(AppStore.self) private var store
    var body: some View {
        SitePage {
            PageHero(title: "Every Adventure Has Its Rewards", image: "Rivo-Membership-Hero-Banner.webp?v=1781168611")
            VStack(alignment: .leading, spacing: 26) {
                if let user = store.user { MemberCard(points: user.points) }
                else { Button("Join Now") { store.open(.createAccount) }.buttonStyle(PillButton()) }
                Text("How it Works").font(.headline(32))
                step("Join for free", "Create an account and you're a member. No fees, no fine print to chew through.", "Rivo-Membership-Step-1.webp?v=1781169062")
                step("Earn on everything", "Collect a point for every dollar on gear, plus 15% off service and rentals.", "Rivo-Membership-Step-2.webp?v=1781169061")
                step("Redeem your rewards", "Turn points into savings on gear, service, rentals or your next evoTrip.", "Rivo-Membership-Step-3.webp?v=1781169057")
                VStack(spacing: 0) {
                    Accordion(title: "Do my points expire?") { Text("Yes, 365 days after you earn them.") }
                    Accordion(title: "Do sale items earn points?") { Text("They do. Full price or clearance, every purchase counts.") }
                    Accordion(title: "Can I use it in Canada?") { Text("Yes. Membership works online and in evo stores in the U.S. and Whistler.") }
                }
            }
            .padding(16).padding(.top, 8)
        }
    }
    private func step(_ title: String, _ text: String, _ image: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            RemoteImage(source: image, width: 900).frame(height: 200).clipShape(.rect(cornerRadius: 24))
            Text(title).font(.bold(20)).padding(.top, 4); Text(text).font(.body(16))
        }
    }
}

struct AboutView: View {
    var body: some View {
        SitePage {
            PageHero(title: "This is evo", subtitle: "Bringing people together outside since 2001.", image: "hero-mob2.jpg?v=1763661000")
            VStack(alignment: .leading, spacing: 20) {
                Text("From a garage to a global crew").font(.headline(32))
                Text("evo started in 2001 as an online gear shop run out of a garage. Today it brings together stores, rentals, service, trips, hotels and skateparks, all built around the same idea: life is better when more people get outside together.").lineSpacing(4)
                RemoteImage(source: "about_us_evogear_launch.jpg?v=1764359496", width: 900).frame(height: 230).clipShape(.rect(cornerRadius: 24))
                Text("Giving back").font(.headline(32)).padding(.top, 12)
                Text("evo supports youth organizations that open the door to the outdoors.").lineSpacing(4)
                HStack(spacing: 12) {
                    PhotoCard(title: "SOS Outreach", image: "SOS_Outreach_1.jpg?v=1769111561", height: 170, size: 19)
                    PhotoCard(title: "Zero Ceiling", image: "Zero_Ceiling.jpg?v=1769111653", height: 170, size: 19)
                }
                NavigationLink("Visit a Store", value: Route.locations).buttonStyle(PillButton()).padding(.top, 8)
            }
            .font(.body(17)).padding(16).padding(.top, 8)
        }
    }
}

struct ContactView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var topic = "Order question"
    @State private var sent = false

    var body: some View {
        SitePage {
            PageTitle(text: "Contact Us")
            VStack(alignment: .leading, spacing: 34) {
                LinkList(rows: [("shippingbox", "Track Order", "", .trackOrder), ("arrow.uturn.backward", "Return an Item", "", .helpTopic(HelpTopic.all[1])),
                                ("tag", "Price Match Request", "", .helpTopic(HelpTopic.all[3])), ("checkmark.shield", "Warranty Claim", "", .helpTopic(HelpTopic.all[2]))])
                    .padding(.horizontal, -16)
                VStack(alignment: .leading, spacing: 8) {
                    heading("clock", "Hours of Operation")
                    (Text("Daily: ").font(.bold(16)) + Text("6:00 AM - 6:00 PM PT").font(.body(16)))
                }
                VStack(alignment: .leading, spacing: 12) {
                    heading("bubble.left.and.bubble.right", "How to Connect")
                    way("text.bubble", "Chat", "Average response: under 3 minutes") { store.overlay = .chat }
                    way("phone", "Call 1.866.386.1590", "Average response: under 2 minutes") { link("tel:18663861590") }
                    way("message", "Text 206.632.7598", "Average response: under 2 hours") { link("sms:12066327598") }
                }
                VStack(alignment: .leading, spacing: 16) {
                    heading("envelope", "Send a Message")
                    if sent {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Message received", systemImage: "checkmark.circle.fill").font(.bold(17)).foregroundStyle(Color.evoGreenDark).accessibilityIdentifier("message-sent")
                            Text("Thanks, \(name). In the live app our crew would reply within 12 hours.").font(.body(15))
                            Button("Send another") { sent = false; message = "" }.font(.bold(15)).frame(minHeight: 44)
                        }
                        .card()
                    } else {
                        FormField(label: "Name", text: $name, content: .name)
                        FormField(label: "Email", text: $email, keyboard: .emailAddress, content: .emailAddress)
                        HStack {
                            Text("Topic").font(.bold(14)); Spacer()
                            Picker("Topic", selection: $topic) { ForEach(["Order question", "Product advice", "Returns", "Something else"], id: \.self) { Text($0) } }
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Message").font(.bold(14))
                            TextField("", text: $message, axis: .vertical).lineLimit(4...8).font(.body(16)).padding(14).accessibilityLabel("Message")
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(hex: 0xB9B9B9)))
                        }
                        Button("Send Message") { withAnimation { sent = true } }.buttonStyle(PillButton())
                            .disabled(name.isEmpty || !email.isEmail || message.isEmpty).accessibilityIdentifier("send-message")
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .onAppear { if let user = store.user, name.isEmpty { name = user.firstName; email = user.email } }
    }

    private func heading(_ icon: String, _ text: String) -> some View { Label(text, systemImage: icon).font(.headline(26)) }
    private func link(_ string: String) { if let url = URL(string: string) { openURL(url) } }
    private func way(_ icon: String, _ title: String, _ detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { RowLabel(icon: icon, title: title, detail: detail).padding(.horizontal, 16).overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.hairline, lineWidth: 1.5)) }.buttonStyle(.plain)
    }
}

struct HelpView: View {
    var body: some View {
        SitePage {
            PageTitle(text: "Help Center")
            LinkList(rows: [("magnifyingglass", "Track Order", "See where your gear is", .trackOrder)] + HelpTopic.all.map { ($0.icon, $0.title, "", .helpTopic($0)) } + [("bubble.left", "Contact Us", "Chat, call, text or email", .contact)])
        }
    }
}

struct HelpTopicView: View {
    let topic: HelpTopic
    var body: some View {
        SitePage {
            PageTitle(text: topic.title)
            VStack(alignment: .leading, spacing: 22) {
                Text(topic.intro).font(.body(17)).lineSpacing(4)
                VStack(spacing: 0) { ForEach(topic.points, id: \.self) { point in Accordion(title: point.question) { Text(point.answer).lineSpacing(3) } } }
                NavigationLink("Contact Us", value: Route.contact).buttonStyle(PillButton(kind: .outline))
            }
            .padding(.horizontal, 16)
        }
    }
}

struct GuidesView: View {
    var body: some View {
        SitePage {
            PageTitle(text: "Guides & Reviews")
            LazyVStack(spacing: 18) {
                ForEach(Guide.all) { guide in
                    NavigationLink(value: Route.guide(guide)) { PhotoCard(title: guide.title, subtitle: guide.sport, image: guide.image, height: 230, alignment: .bottomLeading, size: 28) }.buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct GuideView: View {
    let guide: Guide
    var body: some View {
        SitePage {
            PageHero(title: guide.title, subtitle: guide.sport, image: guide.image)
            VStack(alignment: .leading, spacing: 24) {
                Text(guide.intro).font(.bold(18)).lineSpacing(3)
                ForEach(guide.sections, id: \.self) { section in
                    VStack(alignment: .leading, spacing: 8) { Text(section.heading).font(.headline(26)); Text(section.body).font(.body(17)).lineSpacing(4) }
                }
                NavigationLink("Shop \(Catalog.categoryName(guide.shop))", value: Route.list(.category(guide.shop))).buttonStyle(PillButton())
            }
            .padding(16).padding(.top, 8)
            ProductRail(products: Catalog.products(in: guide.shop)).padding(.top, 28)
        }
    }
}
