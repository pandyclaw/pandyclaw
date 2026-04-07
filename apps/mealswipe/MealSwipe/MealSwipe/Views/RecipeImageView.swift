import SwiftUI

/// Cuisine → accent color used as the base of the fallback gradient.
enum CuisineColor {
    static func color(for cuisine: String) -> Color {
        switch cuisine {
        case "Italian":        return Color(red: 0.80, green: 0.22, blue: 0.18)
        case "Japanese":       return Color(red: 0.95, green: 0.36, blue: 0.45)
        case "Mexican":        return Color(red: 0.95, green: 0.55, blue: 0.12)
        case "Chinese":        return Color(red: 0.82, green: 0.12, blue: 0.18)
        case "Indian":         return Color(red: 0.95, green: 0.60, blue: 0.10)
        case "American":       return Color(red: 0.78, green: 0.30, blue: 0.22)
        case "Thai":           return Color(red: 0.36, green: 0.72, blue: 0.40)
        case "Mediterranean":  return Color(red: 0.20, green: 0.55, blue: 0.78)
        case "Korean":         return Color(red: 0.88, green: 0.28, blue: 0.30)
        case "French":         return Color(red: 0.48, green: 0.36, blue: 0.70)
        case "Vietnamese":     return Color(red: 0.30, green: 0.68, blue: 0.55)
        case "Greek":          return Color(red: 0.18, green: 0.50, blue: 0.82)
        case "Spanish":        return Color(red: 0.92, green: 0.42, blue: 0.20)
        case "Middle Eastern": return Color(red: 0.72, green: 0.45, blue: 0.18)
        case "Moroccan":       return Color(red: 0.78, green: 0.32, blue: 0.28)
        case "Turkish":        return Color(red: 0.60, green: 0.20, blue: 0.38)
        case "Indonesian":     return Color(red: 0.82, green: 0.52, blue: 0.18)
        case "Brazilian":      return Color(red: 0.18, green: 0.60, blue: 0.36)
        case "Peruvian":       return Color(red: 0.90, green: 0.48, blue: 0.20)
        case "Ethiopian":      return Color(red: 0.68, green: 0.28, blue: 0.20)
        case "British":        return Color(red: 0.28, green: 0.40, blue: 0.55)
        case "German":         return Color(red: 0.55, green: 0.38, blue: 0.20)
        case "Caribbean":      return Color(red: 0.98, green: 0.62, blue: 0.10)
        default:               return Color(red: 0.50, green: 0.50, blue: 0.50)
        }
    }
}

/// Pick an SF Symbol for a recipe based on its `imageName` hint and common keywords.
enum RecipeSymbol {
    static func symbol(for recipe: Recipe) -> String {
        let hint = (recipe.imageName + " " + recipe.unsplashQuery + " " + recipe.name).lowercased()

        let keywordMap: [(String, String)] = [
            ("salmon", "fish.fill"), ("tuna", "fish.fill"), ("shrimp", "fish.fill"),
            ("fish", "fish.fill"), ("sushi", "fish.fill"),
            ("soup", "mug.fill"), ("ramen", "mug.fill"), ("pho", "mug.fill"),
            ("stew", "mug.fill"), ("curry", "mug.fill"),
            ("pasta", "takeoutbag.and.cup.and.straw.fill"),
            ("noodle", "takeoutbag.and.cup.and.straw.fill"),
            ("pizza", "circle.grid.cross.fill"),
            ("burger", "takeoutbag.and.cup.and.straw.fill"),
            ("taco", "takeoutbag.and.cup.and.straw.fill"),
            ("burrito", "takeoutbag.and.cup.and.straw.fill"),
            ("sandwich", "takeoutbag.and.cup.and.straw.fill"),
            ("wrap", "takeoutbag.and.cup.and.straw.fill"),
            ("salad", "leaf.fill"), ("vegetable", "leaf.fill"),
            ("veggie", "leaf.fill"), ("tofu", "leaf.fill"),
            ("chicken", "flame.fill"), ("beef", "flame.fill"),
            ("steak", "flame.fill"), ("pork", "flame.fill"),
            ("lamb", "flame.fill"), ("grill", "flame.fill"),
            ("bbq", "flame.fill"), ("roast", "flame.fill"),
            ("rice", "fork.knife"), ("bowl", "fork.knife"),
            ("bread", "square.stack.3d.up.fill"),
            ("cake", "birthday.cake.fill"), ("dessert", "birthday.cake.fill"),
            ("pancake", "circle.circle.fill"), ("egg", "oval.fill"),
            ("smoothie", "cup.and.saucer.fill"),
            ("coffee", "cup.and.saucer.fill"), ("tea", "cup.and.saucer.fill"),
        ]

        for (keyword, symbol) in keywordMap where hint.contains(keyword) {
            return symbol
        }

        switch recipe.moodCategory {
        case .healthy:     return "leaf.fill"
        case .quick:       return "bolt.fill"
        case .comforting:  return "flame.fill"
        case .adventurous: return "globe.americas.fill"
        }
    }
}

// MARK: - Pexels image loader

/// Loads food photos from the Pexels API with in-memory + on-disk caching.
actor PexelsImageLoader {
    static let shared = PexelsImageLoader()

    private let cache: NSCache<NSString, UIImage> = {
        let c = NSCache<NSString, UIImage>()
        c.countLimit = 200
        return c
    }()

    // Track queries that returned no results so we skip them on next load
    private var knownMisses: Set<String> = []

    private let diskDir: URL = {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("pexels", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    private var inflight: [String: Task<UIImage?, Never>] = [:]

    func image(for query: String) async -> UIImage? {
        let key = query as NSString
        if let cached = cache.object(forKey: key) { return cached }
        if knownMisses.contains(query) { return nil }

        let diskURL = diskPath(for: query)
        if let data = try? Data(contentsOf: diskURL), let img = UIImage(data: data) {
            cache.setObject(img, forKey: key)
            return img
        }

        if let task = inflight[query] {
            return await task.value
        }

        let task = Task<UIImage?, Never> { [diskURL] in
            await Self.fetch(query: query, diskURL: diskURL)
        }
        inflight[query] = task
        let img = await task.value
        inflight[query] = nil
        if let img {
            cache.setObject(img, forKey: key)
        } else {
            knownMisses.insert(query)
        }
        return img
    }

    private func diskPath(for query: String) -> URL {
        let safe = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "q"
        return diskDir.appendingPathComponent(safe + ".jpg")
    }

    private static func fetch(query: String, diskURL: URL) async -> UIImage? {
        var comps = URLComponents(string: "https://api.pexels.com/v1/search")!
        comps.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "per_page", value: "1"),
            URLQueryItem(name: "orientation", value: "landscape"),
        ]
        guard let url = comps.url else { return nil }
        var req = URLRequest(url: url)
        req.setValue(Config.pexelsAPIKey, forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 6

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, http.statusCode == 200 else { return nil }
            let decoded = try JSONDecoder().decode(PexelsResponse.self, from: data)
            guard let srcURLString = decoded.photos.first?.src.large2x,
                  let srcURL = URL(string: srcURLString) else { return nil }
            let (imgData, imgResp) = try await URLSession.shared.data(from: srcURL)
            guard let imgHttp = imgResp as? HTTPURLResponse, imgHttp.statusCode == 200,
                  let img = UIImage(data: imgData) else { return nil }
            try? imgData.write(to: diskURL, options: .atomic)
            return img
        } catch {
            return nil
        }
    }

    private struct PexelsResponse: Decodable {
        let photos: [Photo]
        struct Photo: Decodable { let src: Src }
        // large2x is 1880×1300 — enough resolution to look sharp on the
        // full-bleed Discover card even on @3x displays. `large` was too
        // small and produced visibly blurry images.
        struct Src: Decodable { let large2x: String }
    }
}

// MARK: - Unsplash source loader (no API key, redirect-based)

actor UnsplashSourceLoader {
    static let shared = UnsplashSourceLoader()

    private let cache: NSCache<NSString, UIImage> = {
        let c = NSCache<NSString, UIImage>()
        c.countLimit = 200
        return c
    }()
    private var knownMisses: Set<String> = []
    private var inflight: [String: Task<UIImage?, Never>] = [:]

    private let diskDir: URL = {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("unsplash", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    func image(for query: String) async -> UIImage? {
        let key = query as NSString
        if let cached = cache.object(forKey: key) { return cached }
        if knownMisses.contains(query) { return nil }

        let diskURL = diskPath(for: query)
        if let data = try? Data(contentsOf: diskURL), let img = UIImage(data: data) {
            cache.setObject(img, forKey: key)
            return img
        }

        if let task = inflight[query] { return await task.value }
        let task = Task<UIImage?, Never> { [diskURL] in
            await Self.fetch(query: query, diskURL: diskURL)
        }
        inflight[query] = task
        let img = await task.value
        inflight[query] = nil
        if let img {
            cache.setObject(img, forKey: key)
        } else {
            knownMisses.insert(query)
        }
        return img
    }

    private func diskPath(for query: String) -> URL {
        let safe = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "q"
        return diskDir.appendingPathComponent(safe + ".jpg")
    }

    private static func fetch(query: String, diskURL: URL) async -> UIImage? {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = URL(string: "https://source.unsplash.com/400x300/?\(encoded)") else { return nil }
        var req = URLRequest(url: url)
        req.timeoutInterval = 6
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse, http.statusCode == 200,
                  let img = UIImage(data: data) else { return nil }
            try? data.write(to: diskURL, options: .atomic)
            return img
        } catch {
            return nil
        }
    }
}

// MARK: - RecipeImageView

/// Food photo from Pexels with gradient+symbol fallback.
///
/// `height` is optional: pass nil to make the view fill whatever height its
/// parent gives it. This is essential for the Discover card, which sizes
/// itself to the available vertical space rather than a hardcoded value.
/// When height is explicit, the view also reserves that exact height.
struct RecipeImageView: View {
    let recipe: Recipe
    var height: CGFloat? = nil
    var width: CGFloat? = nil
    var cornerRadius: CGFloat = 0

    @State private var image: UIImage? = nil
    @State private var didFail: Bool = false
    @State private var loading: Bool = true
    @State private var shimmerPhase: CGFloat = -1
    @State private var attribution: UnsplashPhotoMeta? = nil

    var body: some View {
        ZStack {
            if let image {
                // Color.clear.overlay pattern guarantees the Image fills the
                // container no matter what the parent proposes. `.scaledToFill`
                // applied inside the overlay lets the image extend past the
                // frame; the outer `.clipped()` cuts it cleanly.
                Color.clear
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    }
            } else if loading && !didFail {
                shimmer
            } else {
                fallback
            }

            if let attr = attribution {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        if let url = URL(string: attr.photographerURL) {
                            Link(destination: url) {
                                Text("📷 \(attr.photographerName) on Unsplash")
                                    .font(.system(size: 9))
                                    .foregroundStyle(.white.opacity(0.7))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(.black.opacity(0.4))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 6)
                    .padding(.bottom, 4)
                }
            }
        }
        .frame(width: width, height: height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .task(id: recipe.unsplashQuery) {
            await load()
        }
    }

    private func load() async {
        loading = true
        didFail = false
        image = nil
        attribution = nil

        // 1. Pre-baked URL from JSON — instant, no API discovery needed.
        //    Skip source.unsplash.com URLs: the Unsplash Source API was shut
        //    down in June 2024 and those URLs are all dead (~46% of recipes).
        //    Falling through to the Pexels branch is far faster than eating
        //    an 8-second timeout per card.
        if let urlStr = recipe.resolvedImageURL, !urlStr.isEmpty,
           !urlStr.contains("source.unsplash.com"),
           let url = URL(string: urlStr) {
            if let img = await Self.fetchDirectImage(url: url) {
                let isUnsplash = urlStr.contains("images.unsplash.com")
                await MainActor.run {
                    self.image = img
                    self.loading = false
                    if isUnsplash {
                        if let name = recipe.photographerName, let purl = recipe.photographerURL {
                            self.attribution = UnsplashPhotoMeta(
                                imageURL: urlStr,
                                photographerName: name,
                                photographerURL: purl,
                                downloadLocation: recipe.unsplashDownloadLocation ?? ""
                            )
                        } else {
                            self.attribution = UnsplashPhotoMeta(
                                imageURL: urlStr,
                                photographerName: "Photo",
                                photographerURL: "https://unsplash.com/?utm_source=mealswipe&utm_medium=referral",
                                downloadLocation: ""
                            )
                        }
                    }
                }
                return
            }
        }

        // 2. Pexels API — tightened queries. Appending "recipe dish" biases
        //    results toward plated food instead of live animals, raw
        //    ingredients, or unrelated matches (e.g. "chicken" alone returns
        //    live chickens on Pexels). We do NOT fall back to a generic
        //    "<cuisine> food dish" query — that was producing duplicate and
        //    wrong photos across unrelated recipes. A clean gradient is
        //    better than a confidently-wrong photo for a food app.
        let specificQueries: [String] = [
            "\(recipe.name) recipe",
            "\(recipe.unsplashQuery) dish",
            recipe.unsplashQuery
        ].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }

        for query in specificQueries {
            if let img = await PexelsImageLoader.shared.image(for: query) {
                await MainActor.run { self.image = img; self.loading = false }
                return
            }
        }

        // 3. Unsplash Search API — only with specific queries, no generic fallback.
        for q in [recipe.unsplashQuery, "\(recipe.name) dish"].filter({ !$0.isEmpty }) {
            if let meta = await UnsplashCompliance.search(query: q),
               let url = URL(string: meta.imageURL),
               let img = await Self.fetchDirectImage(url: url) {
                await MainActor.run {
                    self.image = img
                    self.loading = false
                    self.attribution = meta
                }
                return
            }
        }

        await MainActor.run { self.didFail = true; self.loading = false }
    }

    private static func fetchDirectImage(url: URL) async -> UIImage? {
        do {
            var req = URLRequest(url: url)
            req.timeoutInterval = 8
            let (data, resp) = try await URLSession.shared.data(for: req)
            guard let http = resp as? HTTPURLResponse,
                  (200...299).contains(http.statusCode),
                  let img = UIImage(data: data) else { return nil }
            return img
        } catch { return nil }
    }


    private var shimmer: some View {
        let base = Color.white.opacity(0.06)
        let highlight = Color.white.opacity(0.18)
        return ZStack {
            Color.black.opacity(0.25)
            base
            LinearGradient(
                colors: [Color.clear, highlight, Color.clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .offset(x: shimmerPhase * (width ?? (height ?? 200) * 2))
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                shimmerPhase = 1
            }
        }
    }

    private var fallback: some View {
        let cuisine = CuisineColor.color(for: recipe.cuisine)
        let mood = recipe.moodCategory.color
        let symbol = RecipeSymbol.symbol(for: recipe)
        // Reference dimension used for the radial gradient + symbol sizing
        // when the view is flexing (height: nil). 280 is a reasonable average
        // card height; the actual visual scales with the frame regardless.
        let h = height ?? 280

        return ZStack {
            LinearGradient(
                colors: [
                    cuisine.opacity(0.95),
                    Color.blend(cuisine, mood, t: 0.5).opacity(0.85),
                    mood.opacity(0.75),
                    Color.black.opacity(0.55)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Color.white.opacity(0.22), Color.clear],
                center: .topLeading,
                startRadius: 5,
                endRadius: max(h, width ?? h) * 0.9
            )
            .blendMode(.plusLighter)

            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.35)],
                startPoint: .center,
                endPoint: .bottom
            )

            Image(systemName: symbol)
                .font(.system(size: max(h * 0.32, 18), weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.92))
                .shadow(color: Color.black.opacity(0.4), radius: 6, x: 0, y: 3)
        }
    }
}

private extension Color {
    static func blend(_ a: Color, _ b: Color, t: Double) -> Color {
        let ua = UIColor(a)
        let ub = UIColor(b)
        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        ua.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        ub.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
        let tt = CGFloat(t)
        return Color(
            red:   Double(r1 + (r2 - r1) * tt),
            green: Double(g1 + (g2 - g1) * tt),
            blue:  Double(b1 + (b2 - b1) * tt)
        )
    }
}
