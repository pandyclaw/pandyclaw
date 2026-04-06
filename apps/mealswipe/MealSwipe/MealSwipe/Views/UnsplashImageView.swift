import SwiftUI

final class UnsplashImageCache {
    static let shared = UnsplashImageCache()
    private let cache = NSCache<NSString, UIImage>()

    init() {
        cache.countLimit = 100
    }

    func image(for key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }

    func set(_ image: UIImage, for key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}

struct UnsplashImageView: View {
    let query: String
    let height: CGFloat
    var width: CGFloat? = nil  // if nil, fills available width
    var fallbackGradient: [Color] = [Color(red: 0.1, green: 0.1, blue: 0.1), Color(red: 0.05, green: 0.05, blue: 0.05)]

    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var failed = false

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: height)
                    .clipped()
                    .transition(.opacity.animation(.easeIn(duration: 0.3)))
            } else if failed {
                fallbackView
            } else {
                skeletonView
            }
        }
        .frame(width: width, height: height)
        .clipped()
        .task(id: query) {
            await loadImage()
        }
    }

    private var skeletonView: some View {
        LinearGradient(
            colors: [Color(white: 0.12), Color(white: 0.18), Color(white: 0.12)],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: width, height: height)
        .shimmer()
    }

    private var fallbackView: some View {
        LinearGradient(
            colors: fallbackGradient,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(width: width, height: height)
    }

    private func loadImage() async {
        let cache = UnsplashImageCache.shared
        if let cached = cache.image(for: query) {
            self.image = cached
            self.isLoading = false
            return
        }

        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "\(Config.unsplashBaseURL)/search/photos?query=\(encoded)&per_page=1&orientation=landscape&client_id=\(Config.unsplashAccessKey)"

        guard let url = URL(string: urlString) else {
            failed = true
            isLoading = false
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                failed = true
                isLoading = false
                return
            }

            let result = try JSONDecoder().decode(UnsplashSearchResult.self, from: data)
            guard let firstResult = result.results.first,
                  let imageURL = URL(string: firstResult.urls.regular) else {
                failed = true
                isLoading = false
                return
            }

            let (imageData, _) = try await URLSession.shared.data(from: imageURL)
            guard let uiImage = UIImage(data: imageData) else {
                failed = true
                isLoading = false
                return
            }

            cache.set(uiImage, for: query)
            self.image = uiImage
            self.isLoading = false
        } catch {
            failed = true
            isLoading = false
        }
    }
}

private struct UnsplashSearchResult: Codable {
    let results: [UnsplashPhoto]
}

private struct UnsplashPhoto: Codable {
    let urls: UnsplashURLs
}

private struct UnsplashURLs: Codable {
    let regular: String
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.08), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 0.6)
                    .offset(x: -geo.size.width * 0.3 + phase * geo.size.width * 1.6)
                }
                .clipped()
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}
