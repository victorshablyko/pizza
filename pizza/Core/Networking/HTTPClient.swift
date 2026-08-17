import Foundation

enum HTTPError: Error, Equatable {
    case invalidResponse
    case statusCode(Int)
}

protocol HTTPClient: Sendable {
    func data(from url: URL) async throws -> Data
}
