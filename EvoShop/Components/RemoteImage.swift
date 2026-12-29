import SwiftUI

/// Loads images from evo's CDN at the size needed, with memory and disk caching.
actor ImageLoader {
    static let shared = ImageLoader()
    private let memory = NSCache<NSURL, UIImage>()
    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(memoryCapacity: 50 << 20, diskCapacity: 500 << 20)
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.timeoutIntervalForRequest = 20
        return URLSession(configuration: config)
    }()

    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    /// Shares one download per URL and lets it finish even if the view scrolls away, so it is cached for next time.
    func image(for url: URL) async throws -> UIImage {
        if let hit = memory.object(forKey: url as NSURL) { return hit }
        if let task = inFlight[url] { return try await task.value }
        let task = Task { [session] in
            let (data, _) = try await session.data(from: url)
            guard let raw = UIImage(data: data) else { throw URLError(.cannotDecodeContentData) }
            return await raw.byPreparingForDisplay() ?? raw
        }
        inFlight[url] = task
        defer { inFlight[url] = nil }
        let image = try await task.value
        memory.setObject(image, forKey: url as NSURL)
        return image
    }
}

/// Fills whatever frame it is given. Never affects layout or steals touches outside it.
struct RemoteImage: View {
    let source: String
    var width = 600
    var mode: ContentMode = .fill
    /// Product shots have white backgrounds; multiplying blends them into the grey tile as on the site.
    var blend = false
    var background: Color = .mist
    @State private var image: UIImage?
    @State private var failed = false

    private var url: URL? {
        let base = source.hasPrefix("http") ? source
            : source.hasPrefix("articles/") ? "https://www.evo.com/cdn/shop/" + source
            : "https://cdn.shopify.com/s/files/1/0679/7882/1782/files/" + source
        return URL(string: base + (base.contains("?") ? "&" : "?") + "width=\(width)")
    }

    var body: some View {
        background
            .overlay {
                if let image {
                    Image(uiImage: image).resizable().aspectRatio(contentMode: mode)
                        .blendMode(blend ? .multiply : .normal)
                        .transition(.opacity)
                } else if failed {
                    Image(systemName: "mountain.2").font(.title2).foregroundStyle(Color.hairline)
                }
            }
            .compositingGroup()
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task(id: url) {
                guard let url else { failed = true; return }
                failed = false
                do {
                    let loaded = try await ImageLoader.shared.image(for: url)
                    withAnimation(.easeOut(duration: 0.2)) { image = loaded }
                } catch { if !Task.isCancelled { failed = true } }
            }
    }
}
