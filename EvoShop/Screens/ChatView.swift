import SwiftUI

/// A scripted chat: quick replies and simple keyword matching, nothing leaves the phone.
struct ChatView: View {
    struct Message: Identifiable { let id = UUID(); let text: String; let mine: Bool }
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var messages = [Message(text: "Hey! This is the evo crew. What can we help you with?", mine: false)]
    @State private var draft = ""
    @State private var typing = false
    private let quick = ["Where's my order?", "Start a return", "Help me pick skis", "Store hours"]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 1) { Text("Chat with evo").font(.bold(18)); Text("Demo chat").font(.body(13)) }
                Spacer()
                Button("Close chat", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly).font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44).contentShape(.rect)
            }
            .foregroundStyle(.white).padding(.horizontal, 18).padding(.vertical, 12).background(Color.evoGreenDark)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(messages) { message in
                        Text(message.text).font(.body(16)).foregroundStyle(message.mine ? .white : Color.ink)
                            .padding(.horizontal, 15).padding(.vertical, 11)
                            .background(message.mine ? Color.ink : .mist, in: .rect(cornerRadius: 18))
                            .frame(maxWidth: 290, alignment: message.mine ? .trailing : .leading)
                            .frame(maxWidth: .infinity, alignment: message.mine ? .trailing : .leading)
                    }
                    if typing { Text("Typing…").font(.body(14)).foregroundStyle(Color.subtle).frame(maxWidth: .infinity, alignment: .leading) }
                }
                .padding(16)
            }
            .defaultScrollAnchor(.bottom)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quick, id: \.self) { text in
                        Button { send(text) } label: { Text(text).font(.bold(14)).padding(.horizontal, 15).frame(height: 42).overlay(Capsule().stroke(Color.ink, lineWidth: 1.5)).contentShape(.capsule) }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 2)
            }
            HStack(spacing: 10) {
                TextField("Type a message", text: $draft).font(.body(16)).onSubmit { send(draft) }.padding(.horizontal, 16).frame(height: 48).background(Color.mist, in: .capsule)
                Button("Send", systemImage: "arrow.up.circle.fill") { send(draft) }.labelStyle(.iconOnly).font(.system(size: 34)).disabled(draft.isEmpty)
            }
            .padding(16)
        }
        .buttonStyle(.plain).foregroundStyle(Color.ink).background(Color.white)
        .presentationDetents([.large])
    }

    private func send(_ text: String) {
        let text = text.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !typing else { return }
        draft = ""
        withAnimation(.snappy) { messages.append(Message(text: text, mine: true)); typing = true }
        Task {
            try? await Task.sleep(for: .seconds(0.9))
            withAnimation(.snappy) { typing = false; messages.append(Message(text: reply(to: text.lowercased()), mine: false)) }
        }
    }

    private func reply(to text: String) -> String {
        if text.contains("return") { return "Easy. Open the order in your account and tap Start a Return. You have 366 days, and store returns are free." }
        if text.contains("order") || text.contains("track") {
            if let order = store.orders.first(where: { $0.status == .shipped }) { return "Your order \(order.id) is on the way with \(order.carrier) and should arrive \(order.estimate.medium)." }
            return "Sign in and open Orders to see live status, or use Track Order with your order number."
        }
        if text.contains("hour") || text.contains("store") { return "Our Seattle flagship is open 10am to 8pm, Monday to Saturday, and until 7pm on Sunday. Every shop is listed under Find a Store." }
        if text.contains("ski") || text.contains("board") { return "Happy to! If you ride a bit of everything, something 90 to 100 mm underfoot is a great start. Our How to Choose Skis guide covers length too." }
        return "Good question! In the live app, one of our experts would jump in here. You can also call us any day, 6am to 6pm PT."
    }
}
