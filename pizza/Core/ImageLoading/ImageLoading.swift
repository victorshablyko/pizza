import Foundation
import UIKit

enum ImageLoadingError: Error {
    case invalidImageData
}

protocol ImageLoading: Sendable {
    func image(from url: URL) async throws -> UIImage
    func prefetch(_ urls: [URL])
}
