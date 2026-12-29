import SwiftUI

struct SiteHeader: View {
    static let height: CGFloat = 172
    @Environment(AppStore.self) private var store
    @FocusState private var searching: Bool

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            Button { store.open(.list(.sale)) } label: {
                Text("Winter Clearance Sale - Up to 55% Off").underline().font(.bold(14)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 34).contentShape(.rect)
            }
            .background(Color.rust)
            HStack(spacing: 4) {
                icon(store.overlay == .menu ? "xmark" : "line.3.horizontal", store.overlay == .menu ? "Close menu" : "Menu") { store.toggle(.menu) }
                Color.clear.frame(width: 44, height: 44)
                Spacer()
                Button { store.goHome() } label: {
                    Image("Logo").resizable().scaledToFit().frame(height: 42).foregroundStyle(Color.evoGreen).padding(.horizontal, 12).contentShape(.rect)
                }
                .accessibilityLabel("evo home")
                Spacer()
                if let user = store.user {
                    Button { store.open(.account) } label: {
                        Text(user.firstName.prefix(1).uppercased()).font(.body(16)).frame(width: 34, height: 34)
                            .background(Color.mist, in: .circle).overlay(Circle().stroke(Color.hairline)).frame(width: 44, height: 44).contentShape(.rect)
                    }
                    .accessibilityLabel("Account")
                } else {
                    icon("person", "Account") { store.open(.account) }
                }
                icon("cart", "Cart, \(store.cartCount) items") { store.toggle(.cart) }
                    .overlay(alignment: .topTrailing) {
                        if store.cartCount > 0 {
                            Text("\(store.cartCount)").font(.bold(11)).foregroundStyle(.white)
                                .frame(minWidth: 18, minHeight: 18).background(Color.evoGreenDark, in: .capsule)
                                .offset(x: -1, y: 3).allowsHitTesting(false).accessibilityHidden(true)
                        }
                    }
            }
            .padding(.horizontal, 10).frame(height: 72)
            .background { snow }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .medium))
                TextField("Search evo.com", text: $store.query)
                    .font(.body(17)).focused($searching).submitLabel(.search).autocorrectionDisabled()
                    .accessibilityIdentifier("search")
                    .onSubmit(submit)
                if store.overlay == .search {
                    Button("Cancel", systemImage: "xmark") { store.query = ""; store.toggle(.search) }
                        .labelStyle(.iconOnly).frame(width: 36, height: 44).contentShape(.rect)
                }
            }
            .padding(.leading, 16).padding(.trailing, 8).frame(height: 50)
            .background(.white, in: .capsule)
            .overlay(Capsule().stroke(Color.hairline, lineWidth: 1.5))
            .padding(.horizontal, 16).padding(.top, 4).padding(.bottom, 12)
        }
        .frame(height: Self.height)
        .background(Color.white)
        .buttonStyle(.plain)
        .foregroundStyle(Color.ink)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .onChange(of: searching) { if searching, store.overlay != .search { withAnimation(.snappy) { store.overlay = .search } } }
        .onChange(of: store.overlay) { if store.overlay != .search { searching = false } }
    }

    private var snow: some View {
        LinearGradient(colors: [.ice, .white], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .topLeading) { corner("left.png?v=1763652325") }
            .overlay(alignment: .topTrailing) { corner("right.png?v=1763652325") }
    }
    private func corner(_ name: String) -> some View {
        RemoteImage(source: name, width: 162, mode: .fit, background: .clear).frame(width: 54, height: 50)
    }

    private func submit() {
        let query = store.query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return }
        store.query = ""
        store.open(.search(query))
    }

    private func icon(_ name: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: name).font(.system(size: 22, weight: .regular)).frame(width: 44, height: 44).contentShape(.rect) }
            .accessibilityLabel(label)
    }
}

struct ChatButton: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        Button { store.overlay = .chat } label: {
            Image(systemName: "text.bubble.fill").font(.system(size: 24)).foregroundStyle(.white)
                .frame(width: 54, height: 54).background(Color.evoGreenDark, in: .rect(cornerRadius: 5)).shadow(color: .black.opacity(0.15), radius: 8)
        }
        .buttonStyle(.plain).accessibilityLabel("Chat with us")
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .ignoresSafeArea(.keyboard)
    }
}

/// Scroll container for every page: header space on top, breadcrumb, footer at the bottom.
struct SitePage<Content: View>: View {
    @Environment(AppStore.self) private var store
    var breadcrumb = true
    var footer = true
    var background = Color.white
    @ViewBuilder let content: Content
    @State private var anchor: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if breadcrumb { Breadcrumb() }
                content.frame(maxWidth: .infinity)
                if footer { SiteFooter().padding(.top, 56) }
            }
            .padding(.top, SiteHeader.height)
        }
        .background(background)
        .foregroundStyle(Color.ink)
        .scrollDismissesKeyboard(.interactively)
        .toolbar(.hidden, for: .navigationBar)
        .ignoresSafeArea(edges: .bottom)
        .onScrollGeometryChange(for: CGFloat.self) { $0.contentOffset.y + $0.contentInsets.top } action: { _, offset in
            // Hide on the way down, bring back on the way up.
            if offset < 60 { anchor = offset; setHidden(false) }
            else if offset - anchor > 24 { anchor = offset; setHidden(true) }
            else if anchor - offset > 24 { anchor = offset; setHidden(false) }
        }
    }
    private func setHidden(_ hidden: Bool) { if store.headerHidden != hidden { store.headerHidden = hidden } }
}

struct Breadcrumb: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    /// Captured once, so the trail stays put while a page is animating away.
    @State private var trail: (parent: String, current: String)?

    var body: some View {
        HStack(spacing: 8) {
            Button { dismiss() } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 11, weight: .bold))
                    Text(trail?.parent ?? "Home").underline()
                }
                .frame(minHeight: 44).contentShape(.rect)
            }
            .buttonStyle(.plain).accessibilityLabel("Back to \(trail?.parent ?? "Home")").accessibilityIdentifier("back")
            Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
            Text(trail?.current ?? "")
            Spacer(minLength: 0)
        }
        .font(.body(13)).foregroundStyle(Color.subtle).lineLimit(1)
        .padding(.horizontal, 16)
        .onAppear {
            guard trail == nil, let current = store.path.last else { return }
            trail = (store.path.dropLast().last?.title ?? "Home", current.title)
        }
    }
}
