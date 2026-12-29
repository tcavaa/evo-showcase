import SwiftUI

struct SiteFooter: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var open: String?
    @State private var email = ""

    private var sections: [(String, [(String, Route)])] {
        [("Help", [("Track Order", .trackOrder)] + HelpTopic.all.map { ($0.title, .helpTopic($0)) } + [("Help Center", .help), ("Contact Us", .contact), ("Guides & Reviews", .guides)]),
         ("About", [("Our Story", .about), ("evo Membership", .membership)]),
         ("evo Family", [("Store Locations", .locations), ("evoTrip", .trips), ("Rentals", .rentals), ("Service", .services), ("Oyuki", .list(.brand("Oyuki"))), ("Season", .list(.brand("Season")))])]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(sections, id: \.0) { title, links in
                Button { withAnimation(.snappy) { open = open == title ? nil : title } } label: {
                    HStack {
                        Text(title).font(.bold(18)).foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "chevron.down").rotationEffect(.degrees(open == title ? 180 : 0))
                    }
                    .frame(height: 54).contentShape(.rect)
                }
                if open == title {
                    ForEach(links, id: \.0) { name, route in
                        Button { store.open(route) } label: { Text(name).font(.body(16)).frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(.rect) }
                    }
                    .padding(.leading, 4)
                }
            }
            Text("Join the Fam").font(.bold(19)).foregroundStyle(.white).padding(.top, 24)
            Text("Get fresh tracks on the latest evo deals, tips, and news!").font(.body(15)).padding(.top, 6)
            HStack {
                TextField("", text: $email, prompt: Text("Email address").foregroundStyle(Color(hex: 0xA3A3A3)))
                    .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
                    .foregroundStyle(.white).tint(.white).onSubmit(subscribe).accessibilityLabel("Email address for newsletter")
                Button(action: subscribe) { Image(systemName: "chevron.right").frame(width: 44, height: 44).contentShape(.rect) }.accessibilityLabel("Subscribe")
            }
            .font(.body(15)).padding(.leading, 16).frame(height: 50)
            .background(Color(hex: 0x3A3A3A), in: .rect(cornerRadius: 9)).padding(.top, 14)
            HStack(spacing: 28) {
                social("camera", "Instagram", "https://www.instagram.com/evo")
                social("hand.thumbsup", "Facebook", "https://www.facebook.com/evo")
                social("play.rectangle", "YouTube", "https://www.youtube.com/evo")
            }
            .padding(.vertical, 12)
            RemoteImage(source: "we-are-evo-footer_800x800_2_1_1_1.png?v=1763657199", width: 1000, background: .clear)
                .aspectRatio(1, contentMode: .fit).clipShape(.rect(cornerRadius: 12))
            Text("© 2001–2026 evo. Showcase concept app with sample data.").font(.body(12)).padding(.top, 24)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color(hex: 0xA3A3A3))
        .padding(.horizontal, 16).padding(.top, 28).padding(.bottom, 110)
        .background(Color.ink)
        // Black under the overscroll bounce as well.
        .background(alignment: .bottom) { Color.ink.frame(height: 800).offset(y: 780) }
    }

    private func social(_ icon: String, _ name: String, _ url: String) -> some View {
        Button { if let url = URL(string: url) { openURL(url) } } label: {
            Image(systemName: icon).font(.system(size: 20)).foregroundStyle(Color.evoGreen).frame(width: 32, height: 44).contentShape(.rect)
        }
        .accessibilityLabel(name)
    }
    private func subscribe() {
        guard email.isEmail else { store.show("Please enter a valid email"); return }
        email = ""
        store.show("You're in. Welcome to the fam!")
    }
}

extension String {
    var isEmail: Bool { wholeMatch(of: /[^\s@]+@[^\s@]+\.[^\s@]{2,}/) != nil }
}
