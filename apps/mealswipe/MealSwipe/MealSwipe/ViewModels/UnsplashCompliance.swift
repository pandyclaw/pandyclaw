import Foundation

struct UnsplashPhotoMeta {
    let imageURL: String
    let photographerName: String
    let photographerURL: String
    let downloadLocation: String
}

actor UnsplashMetaCache {
    static let shared = UnsplashMetaCache()
    private var store: [String: UnsplashPhotoMeta] = [:]

    func get(_ query: String) -> UnsplashPhotoMeta? { store[query] }
    func set(_ query: String, _ meta: UnsplashPhotoMeta) { store[query] = meta }
}

struct UnsplashCompliance {
    static let clientID = Config.unsplashAccessKey

    static func triggerDownload(url: String) async {
        guard var components = URLComponents(string: url) else { return }
        var items = components.queryItems ?? []
        items.append(URLQueryItem(name: "client_id", value: clientID))
        components.queryItems = items
        guard let finalURL = components.url else { return }
        var req = URLRequest(url: finalURL)
        req.timeoutInterval = 8
        _ = try? await URLSession.shared.data(for: req)
    }

    /// Search Unsplash for a query and return the first photo's metadata.
    static func search(query: String) async -> UnsplashPhotoMeta? {
        if let cached = await UnsplashMetaCache.shared.get(query) { return cached }
        var comps = URLComponents(string: "https://api.unsplash.com/search/photos")!
        comps.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "per_page", value: "1"),
            URLQueryItem(name: "orientation", value: "landscape"),
            URLQueryItem(name: "client_id", value: clientID),
        ]
        guard let url = comps.url else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 6
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            let decoded = try JSONDecoder().decode(SearchResponse.self, from: data)
            guard let first = decoded.results.first else { return nil }
            let photogURL = first.user.links.html + "?utm_source=mealswipe&utm_medium=referral"
            let meta = UnsplashPhotoMeta(
                imageURL: first.urls.regular,
                photographerName: first.user.name,
                photographerURL: photogURL,
                downloadLocation: first.links.download_location
            )
            await UnsplashMetaCache.shared.set(query, meta)
            return meta
        } catch {
            return nil
        }
    }

    private struct SearchResponse: Decodable {
        let results: [Result]
        struct Result: Decodable {
            let urls: Urls
            let user: User
            let links: Links
        }
        struct Urls: Decodable { let regular: String }
        struct User: Decodable {
            let name: String
            let links: UserLinks
        }
        struct UserLinks: Decodable { let html: String }
        struct Links: Decodable { let download_location: String }
    }
}
