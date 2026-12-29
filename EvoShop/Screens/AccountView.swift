import SwiftUI

struct AccountView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        SitePage {
            if let user = store.user { dashboard(user) } else { signedOut }
        }
    }

    private var signedOut: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sign In").font(.headline(40))
            Text("Track orders, find invoices and earn 10% back in rewards.").font(.body(16)).foregroundStyle(Color.subtle)
            LoginForm {}.padding(.top, 16)
            Divider().padding(.vertical, 24)
            Text("New to evo?").font(.headline(26))
            Text("Membership is free and starts earning with your first order.").font(.body(16)).foregroundStyle(Color.subtle)
            NavigationLink("Create Account", value: Route.createAccount).buttonStyle(PillButton(kind: .outline)).padding(.top, 12)
        }
        .padding(.horizontal, 16)
    }

    private func dashboard(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: 28) {
            HStack(spacing: 14) {
                Text(user.initials).font(.bold(20)).foregroundStyle(.white).frame(width: 58, height: 58).background(Color.ink, in: .circle).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hi, \(user.firstName)").font(.headline(34)).accessibilityIdentifier("greeting")
                    Text(user.email).font(.body(14)).foregroundStyle(Color.subtle)
                }
            }
            .padding(.horizontal, 16)
            NavigationLink(value: Route.membership) { MemberCard(points: user.points) }.buttonStyle(.plain).padding(.horizontal, 16)
            if let latest = store.orders.first(where: { $0.status == .shipped }) ?? store.orders.first {
                VStack(spacing: 14) {
                    SectionTitle(text: "Latest Order", action: ("All orders", .orders))
                    OrderCard(order: latest).padding(.horizontal, 16)
                }
            }
            LinkList(rows: [
                ("shippingbox", "Orders", "\(store.orders.count) \(store.orders.count == 1 ? "order" : "orders")", .orders),
                ("doc.text", "Invoices", "View, share or save as PDF", .invoices),
                ("heart", "Wishlist", "\(store.wishlist.count) saved", .wishlist),
                ("house", "Addresses", user.addresses.map(\.label).joined(separator: ", "), .addresses),
                ("creditcard", "Payment", user.cards[0], .payment),
                ("questionmark.circle", "Help Center", "Shipping, returns and warranty", .help),
            ])
            Button("Sign Out") { store.signOut() }.buttonStyle(PillButton(kind: .outline)).padding(.horizontal, 16).accessibilityIdentifier("sign-out")
        }
    }
}

struct MemberCard: View {
    let points: Int
    var body: some View {
        let toNext = 500 - points % 500
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("evo Member", systemImage: "crown.fill").font(.bold(15))
                Spacer()
                Image("Logo").resizable().scaledToFit().frame(height: 30)
            }
            Text("\(points.formatted(.number.locale(Locale(identifier: "en_US")))) points").font(.headline(36))
            ProgressView(value: Double(points % 500), total: 500).tint(.white)
            Text("\(toNext) points to your next reward").font(.body(14))
        }
        .foregroundStyle(.white).padding(20)
        .background(LinearGradient(colors: [.evoGreenDark, Color(hex: 0x1F4F14)], startPoint: .topLeading, endPoint: .bottomTrailing), in: .rect(cornerRadius: 24))
        .contentShape(.rect)
    }
}

struct LoginForm: View {
    @Environment(AppStore.self) private var store
    let onSuccess: () -> Void
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    @State private var busy = false
    @State private var resetSent = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            FormField(label: "Email", text: $email, keyboard: .emailAddress, content: .emailAddress)
            FormField(label: "Password", text: $password, content: .oneTimeCode, secure: true)
            if let error { Label(error, systemImage: "exclamationmark.circle").font(.bold(14)).foregroundStyle(Color.rust).accessibilityIdentifier("login-error") }
            Button { resetSent = true } label: { Text("Forgot your password?").underline().font(.body(14)).frame(minHeight: 32) }.buttonStyle(.plain)
            Button(action: submit) { if busy { ProgressView().tint(.white) } else { Text("Sign In") } }
                .buttonStyle(PillButton()).disabled(email.isEmpty || password.isEmpty || busy).accessibilityIdentifier("sign-in")
        }
        .alert("Check your inbox", isPresented: $resetSent) {} message: { Text("In the live app, a reset link would be on its way. This demo doesn't send email.") }
    }

    private func submit() {
        error = nil
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        guard email.trimmingCharacters(in: .whitespaces).isEmail else { error = "Please enter a valid email address."; return }
        busy = true
        // Emptying the field before this page closes keeps iOS from offering to save the demo password.
        let entered = password
        let correct = entered == DemoData.password
        if correct { password = "" }
        Task {
            try? await Task.sleep(for: .seconds(0.6))
            busy = false
            if store.signIn(email: email, password: entered) { onSuccess() } else { error = "Incorrect password. Please try again." }
        }
    }
}

struct CreateAccountView: View {
    @Environment(AppStore.self) private var store
    @State private var first = ""
    @State private var last = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        SitePage {
            PageTitle(text: "Create Account")
            VStack(spacing: 16) {
                FormField(label: "First name", text: $first, content: .givenName)
                FormField(label: "Last name", text: $last, content: .familyName)
                FormField(label: "Email", text: $email, keyboard: .emailAddress, content: .emailAddress)
                FormField(label: "Password (6 or more characters)", text: $password, secure: true)
                Button("Join Free") {
                    store.createAccount(firstName: first, lastName: last, email: email)
                    store.path = [.account]
                }
                .buttonStyle(PillButton()).disabled(first.isEmpty || last.isEmpty || !email.isEmail || password.count < 6).padding(.top, 8)
                Text("Demo only. Your name and email are kept on this phone until you sign out, and never sent.").font(.body(13)).foregroundStyle(Color.subtle)
            }
            .padding(.horizontal, 16)
        }
    }
}

struct AddressesView: View {
    @Environment(AppStore.self) private var store
    var body: some View {
        SitePage {
            PageTitle(text: "Addresses")
            VStack(spacing: 14) {
                ForEach(store.user?.addresses ?? []) { address in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(address.label).font(.bold(17))
                        Text("\(address.name)\n\(address.street)\n\(address.city)").font(.body(15))
                    }
                    .card()
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct PaymentView: View {
    @Environment(AppStore.self) private var store
    var body: some View {
        SitePage {
            PageTitle(text: "Payment")
            VStack(spacing: 14) {
                ForEach(store.user?.cards ?? [], id: \.self) { card in Label(card, systemImage: "creditcard").font(.bold(16)).card() }
                Text("Sample cards for this demo. No payment is ever taken.").font(.body(13)).foregroundStyle(Color.subtle)
            }
            .padding(.horizontal, 16)
        }
    }
}
