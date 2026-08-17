import Foundation
import UIKit

final class CachedImageLoader: ImageLoading, @unchecked Sendable {
    private let memoryCache = NSCache<NSURL, UIImage>()
    private let session: URLSession
    private let lock = NSLock()

    init(session: URLSession = URLSessionHTTPClient.makeSession()) {
        self.session = session
        memoryCache.countLimit = 40
        memoryCache.totalCostLimit = 64 * 1024 * 1024
    }

    func image(from url: URL) async throws -> UIImage {
        let key = url as NSURL
        if let cached = cachedImage(for: key) {
            return cached
        }

        let (data, _) = try await session.data(from: url)
        guard let image = UIImage(data: data) else {
            throw ImageLoadingError.invalidImageData
        }
        store(image, for: key, cost: data.count)
        return image
    }

    func prefetch(_ urls: [URL]) {
        for url in urls {
            Task {
                _ = try? await image(from: url)
            }
        }
    }

    private func cachedImage(for key: NSURL) -> UIImage? {
        lock.lock()
        defer { lock.unlock() }
        return memoryCache.object(forKey: key)
    }

    private func store(_ image: UIImage, for key: NSURL, cost: Int) {
        lock.lock()
        defer { lock.unlock() }
        memoryCache.setObject(image, forKey: key, cost: cost)
    }
}
