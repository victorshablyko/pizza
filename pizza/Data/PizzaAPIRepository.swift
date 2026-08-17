import Foundation

struct PizzaAPIRepository: PizzaRepository {
    static let endpoint = URL(string: "https://oursongapp.com/api/pizzas")!

    private let client: HTTPClient
    private let decoder: JSONDecoder

    init(client: HTTPClient, decoder: JSONDecoder = JSONDecoder()) {
        self.client = client
        self.decoder = decoder
    }

    func fetchPizzas() async throws -> [Pizza] {
        do {
            let data = try await client.data(from: Self.endpoint)
            let response = try decoder.decode(PizzasResponseDTO.self, from: data)
            return try PizzaMapper.map(response)
        } catch let error as PizzaRepositoryError {
            throw error
        } catch is DecodingError {
            throw PizzaRepositoryError.invalidData
        } catch {
            throw PizzaRepositoryError.network
        }
    }
}
