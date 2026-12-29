import Foundation

private let cdn = "https://cdn.shopify.com/s/files/1/0679/7882/1782/files/"

struct Trip: Hashable, Identifiable {
    let name, place, image, sport, dates, summary: String
    let price: Double
    let days, spots: Int
    var id: String { name }

    static let all = [
        Trip(name: "Niseko, Japan", place: "Hokkaido", image: cdn + "evotrip-product-image-frost-1520x1520_284cc3f7-043f-4e8a-b448-a71d5647c167.jpg", sport: "Ski & Snowboard",
             dates: "Feb 6 – Feb 14", summary: "Cold smoke by day, onsen and ramen by night. Ride Hokkaido's famous powder with local guides who know where it hides after a storm.", price: 4450, days: 9, spots: 3),
        Trip(name: "Hakuba, Japan", place: "Nagano", image: cdn + "evotrip-product-image-frost-1520x1520.jpg", sport: "Ski & Snowboard",
             dates: "Jan 23 – Jan 31", summary: "Big alpine terrain in the Japanese Alps, a lively village, and more resorts than you can lap in a week.", price: 4450, days: 9, spots: 2),
        Trip(name: "Furano, Japan", place: "Hokkaido", image: cdn + "evotrip-product-image-frost-1520x1520_f857d09f-0466-4eb0-8b2f-266fc9ccec30.jpg", sport: "Ski & Snowboard",
             dates: "Feb 13 – Feb 21", summary: "Quieter lifts, dry snow and birch forests made for tree runs. Hokkaido at an easier pace.", price: 4250, days: 9, spots: 5),
        Trip(name: "Myoko, Japan", place: "Niigata", image: cdn + "evotrip-product-image-frost-1520x1520_6ac94d5f-04d6-4b4c-b306-8fa611336a04.jpg", sport: "Ski & Snowboard",
             dates: "Feb 20 – Feb 28", summary: "Old-school Japanese ski towns, deep snowpack and hot springs at the end of the run.", price: 4250, days: 9, spots: 4),
        Trip(name: "Trois Vallées, France", place: "French Alps", image: cdn + "evotrip-product-image-frost-1520x1520_f17d9695-afd3-409b-943b-f1a06ba40cb2.jpg", sport: "Ski & Snowboard",
             dates: "Mar 6 – Mar 13", summary: "Three valleys, one pass, endless lunches. Cruise one of the largest linked ski areas anywhere.", price: 4700, days: 8, spots: 6),
        Trip(name: "Chamonix, France", place: "French Alps", image: cdn + "evotrip-product-image-frost-1520x1520_0b2d90ef-dc8c-4f01-9013-473bd6c88aa1.jpg", sport: "Ski & Snowboard",
             dates: "Mar 13 – Mar 20", summary: "Glaciers, couloirs and big mountain history. For strong riders ready for guided high-alpine days.", price: 4350, days: 8, spots: 2),
        Trip(name: "Engelberg, Switzerland", place: "Swiss Alps", image: cdn + "evotrip-product-image-frost-1520x1520_7b582e09-d07f-43d8-b53d-1b59f1ba4e1f.jpg", sport: "Freeride & Touring",
             dates: "Mar 20 – Mar 27", summary: "Long freeride descents and accessible touring under Mount Titlis, from a classic monastery town.", price: 3995, days: 8, spots: 4),
    ]
}

struct StoreLocation: Hashable, Identifiable {
    let name, tagline, image, street, city, phone: String
    let hours: [String]
    let offerings: [String]
    let latitude, longitude: Double
    var id: String { name }
    var address: String { "\(street), \(city)" }

    static let all = [
        StoreLocation(name: "evo Seattle", tagline: "Flagship store with rentals, service and indoor skatepark", image: "evoseattle.webp?v=1758828351",
                      street: "3500 Stone Way N", city: "Seattle, WA 98103", phone: "+1 (206) 973-4470", hours: ["Mon – Sat: 10am – 8pm", "Sunday: 10am – 7pm"],
                      offerings: ["Ski", "Snowboard", "Bike", "Skate", "Rentals", "Service", "Boot Fit", "Skatepark"], latitude: 47.6492, longitude: -122.3425),
        StoreLocation(name: "evo Portland", tagline: "Ski, snowboard, mountain bike and surf shop", image: "evoportland.webp?v=1758828350",
                      street: "200 SE MLK Jr Blvd", city: "Portland, OR 97214", phone: "+1 (503) 972-5850", hours: ["Every day: 10am – 7pm"],
                      offerings: ["Ski", "Snowboard", "Bike", "Rentals", "Service", "Boot Fit"], latitude: 45.5210, longitude: -122.6613),
        StoreLocation(name: "evo Denver", tagline: "Ski, snowboard, mountain bike, skate and surf shop", image: "evodenver.webp?v=1758828350",
                      street: "860 Broadway", city: "Denver, CO 80203", phone: "+1 (303) 831-7228", hours: ["Mon – Fri: 10am – 7pm", "Sat – Sun: 10am – 6pm"],
                      offerings: ["Ski", "Snowboard", "Bike", "Skate", "Rentals", "Service", "Boot Fit"], latitude: 39.7300, longitude: -104.9871),
        StoreLocation(name: "evo Salt Lake City", tagline: "Shop, hotel and skatepark at Campus Salt Lake", image: "2025_locations_salt-lake_hero.jpg?v=1765904399",
                      street: "660 S 400 W, Suite 300", city: "Salt Lake City, UT 84101", phone: "+1 (385) 379-3172", hours: ["Mon – Fri: 10am – 8pm", "Sat – Sun: 10am – 7pm"],
                      offerings: ["Ski", "Snowboard", "Bike", "Skate", "Rentals", "Service", "Boot Fit", "Skatepark"], latitude: 40.7552, longitude: -111.9030),
        StoreLocation(name: "evo Tahoe City", tagline: "Mountain bike, ski and snowboard shop", image: "sunset-dsk-opt.webp?v=1761850437",
                      street: "425 N Lake Blvd", city: "Tahoe City, CA 96145", phone: "+1 (530) 213-0021", hours: ["Every day: 8am – 6pm"],
                      offerings: ["Ski", "Snowboard", "Bike", "Paddle", "Rentals", "Service", "Boot Fit"], latitude: 39.1706, longitude: -120.1412),
    ]
}

struct HelpTopic: Hashable, Identifiable {
    let title, icon, intro: String
    let points: [Point]
    var id: String { title }
    struct Point: Hashable { let question, answer: String }

    static let all = [
        HelpTopic(title: "Shipping Info", icon: "truck.box", intro: "Free standard shipping on orders over $50. Most in-stock orders leave our warehouse within one business day.", points: [
            .init(question: "How long will my order take?", answer: "Standard delivery usually takes 3 to 5 business days. Express arrives in 2 business days."),
            .init(question: "Do bikes ship differently?", answer: "Bikes and other oversized items ship by freight. We'll reach out to schedule a delivery window."),
            .init(question: "Can I pick up in store?", answer: "Yes. Choose Store pickup at checkout and we'll let you know as soon as it's ready."),
        ]),
        HelpTopic(title: "Returns", icon: "arrow.uturn.backward", intro: "Changed your mind? Most items can come back within 366 days, in original condition with tags and packaging.", points: [
            .init(question: "How do I start a return?", answer: "Open the order in your account and tap Start a Return. You'll get a shipping label by email."),
            .init(question: "Is return shipping free?", answer: "Return shipping is deducted from the refund. Returns to an evo store are free."),
            .init(question: "When will I get my refund?", answer: "Refunds go back to your original payment method once your return is checked in."),
        ]),
        HelpTopic(title: "Warranty", icon: "checkmark.shield", intro: "Gear should last. If something fails because of a defect, we'll help you sort it out with the brand.", points: [
            .init(question: "What do I need for a claim?", answer: "Your order number, a few clear photos and a short description of what happened."),
            .init(question: "What isn't covered?", answer: "Normal wear, accidents and rock strikes are part of riding. Our service shops can often repair them."),
        ]),
        HelpTopic(title: "Lowest Price Guarantee", icon: "tag", intro: "Find it for less at an authorized U.S. retailer and we'll beat that price by 5%.", points: [
            .init(question: "What qualifies?", answer: "The same model year, color, size and condition, in stock and ready to ship from an authorized U.S. retailer."),
            .init(question: "What's excluded?", answer: "Final sale and oversized items, evoTrips, pro deals, member pricing and marketplace sellers."),
            .init(question: "How do I ask for a match?", answer: "Send us the link through Contact Us or start a chat, and our crew will take it from there."),
        ]),
    ]
}

struct Guide: Hashable, Identifiable {
    let title, sport, image, intro: String
    let sections: [Section]
    let shop: String
    var id: String { title }
    struct Section: Hashable { let heading, body: String }

    static let all = [
        Guide(title: "How to Choose Skis", sport: "Ski", image: "articles/how-to-choose-skis-hero-2.jpg?v=1797445916",
              intro: "Start with where you ski most, not where you dream of skiing. The right length and width make every day easier.", sections: [
                .init(heading: "Length", body: "Stand the ski next to you. Newer skiers do well with a tip near the chin. Confident skiers can size up toward the forehead."),
                .init(heading: "Waist width", body: "Under 88 mm feels quick on firm snow. 88 to 102 mm covers most of the mountain. Go wider if you chase storms."),
                .init(heading: "Rocker and camber", body: "Camber adds grip and energy. Rocker makes turns easier and floats in soft snow. Most all-mountain skis blend the two."),
              ], shop: "skis"),
        Guide(title: "How to Choose Snowboard Boots", sport: "Snowboard", image: "articles/snowboardbootshowtochoose_1ab991cf-5e26-4c1d-a7bc-679355c9eb2b.jpg?v=1778000617",
              intro: "Boots matter more than any other piece of gear. Aim for snug, not painful.", sections: [
                .init(heading: "Fit", body: "Toes should brush the front when you stand tall and pull back when you bend your knees. Your heel should stay put."),
                .init(heading: "Flex", body: "Soft boots forgive and suit park and learning. Stiffer boots respond faster at speed and in steep terrain."),
                .init(heading: "Lacing", body: "Dial systems are quick with gloves on. Traditional laces let you tune each zone. Both work well."),
              ], shop: "snowboard-boots"),
        Guide(title: "How to Choose a Mountain Bike", sport: "Bike", image: "articles/mountainbikehowtochoose_e5c29017-4450-49a2-9596-6f0314acb808.jpg?v=1777994976",
              intro: "Match the bike to your local trails and you'll ride it more.", sections: [
                .init(heading: "Travel", body: "Around 120 mm climbs fast and stays lively. 130 to 150 mm is the do-it-all range. More is for steep, rough terrain."),
                .init(heading: "Wheel size", body: "29-inch wheels roll over everything. Smaller rear wheels make the bike quicker to turn."),
                .init(heading: "Frame", body: "Aluminum gives great value. Carbon saves weight and sharpens the ride feel."),
              ], shop: "bikes"),
        Guide(title: "Electric Mountain Bikes", sport: "Bike", image: "articles/guides-electric-mountain-bikes-tile_5f377173-c80f-4866-bba7-9eff2d9e7b2b.jpg?v=1777995040",
              intro: "More laps, bigger loops, same grin. Here is what to look at before you plug in.", sections: [
                .init(heading: "Motor", body: "Full-power motors flatten climbs. Lightweight systems feel closer to a regular bike."),
                .init(heading: "Battery", body: "Range depends on elevation, rider and mode. Think in vertical feet instead of miles."),
                .init(heading: "Access", body: "Rules differ from trail to trail, so check locally before you ride."),
              ], shop: "bikes"),
    ]
}
