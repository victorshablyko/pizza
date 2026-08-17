import Foundation

enum PizzaRepositoryError: Error, Equatable {
    case invalidData
    case empty
    case network
}

protocol PizzaRepository: Sendable {
    func fetchPizzas() async throws -> [Pizza]
}
