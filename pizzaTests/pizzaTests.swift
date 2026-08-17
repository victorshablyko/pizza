import Foundation
import Testing
@testable import pizza

@MainActor
struct PizzaPriceCalculatorTests {
    private let pizza = Pizza(
        id: "midnight-harvest",
        name: "Midnight Harvest",
        description: "Olives and cheese.",
        imageURL: URL(string: "https://example.com/pizza.png")!,
        variants: [
            PizzaVariant(size: .small, price: Decimal(string: "14.99")!),
            PizzaVariant(size: .medium, price: Decimal(string: "17.99")!),
            PizzaVariant(size: .large, price: Decimal(string: "21.99")!)
        ],
        defaultSize: .medium
    )

    @Test func totalUsesSelectedSizeAndQuantity() {
        let mediumOne = PizzaPriceCalculator.total(pizza: pizza, size: .medium, quantity: 1)
        let largeTwo = PizzaPriceCalculator.total(pizza: pizza, size: .large, quantity: 2)
        let smallThree = PizzaPriceCalculator.total(pizza: pizza, size: .small, quantity: 3)

        #expect(mediumOne == Decimal(string: "17.99"))
        #expect(largeTwo == Decimal(string: "43.98"))
        #expect(smallThree == Decimal(string: "44.97"))
    }

    @Test func formattedPriceUsesUSD() {
        let total = PizzaPriceCalculator.total(pizza: pizza, size: .medium, quantity: 1)
        #expect(PizzaPriceCalculator.formatted(total) == "$17.99")
    }
}

@MainActor
struct PizzaMapperTests {
    @Test func mapsAPIPayload() throws {
        let json = """
        {
          "pizzas": [
            {
              "id": "midnight-harvest",
              "name": "Midnight Harvest",
              "description": "Black olives and cheeses.",
              "image_url": "https://oursongapp.com/images/pizzas/pizza_midnight_harvest.png",
              "variants": [
                { "size": "S", "price": 14.99 },
                { "size": "M", "price": 17.99 },
                { "size": "L", "price": 21.99 }
              ],
              "default_size": "M"
            }
          ]
        }
        """.data(using: .utf8)!

        let dto = try JSONDecoder().decode(PizzasResponseDTO.self, from: json)
        let pizzas = try PizzaMapper.map(dto)

        #expect(pizzas.count == 1)
        #expect(pizzas[0].id == "midnight-harvest")
        #expect(pizzas[0].defaultSize == .medium)
        #expect(pizzas[0].variants.count == 3)
        #expect(pizzas[0].price(for: .small) == Decimal(string: "14.99"))
        #expect(pizzas[0].imageURL.host == "oursongapp.com")
    }

    @Test func emptyPayloadThrows() {
        #expect(throws: PizzaRepositoryError.empty) {
            try PizzaMapper.map(PizzasResponseDTO(pizzas: []))
        }
    }
}

@MainActor
struct PizzaAPIRepositoryTests {
    @Test func fetchPizzasDecodesFromClient() async throws {
        let json = """
        {
          "pizzas": [
            {
              "id": "pepperoni-blast",
              "name": "Pepperoni Blast",
              "description": "Pepperoni.",
              "image_url": "https://oursongapp.com/images/pizzas/pizza_pepperoni_blast.png",
              "variants": [
                { "size": "S", "price": 15.5 },
                { "size": "M", "price": 17.99 },
                { "size": "L", "price": 22.5 }
              ],
              "default_size": "M"
            }
          ]
        }
        """.data(using: .utf8)!

        let repository = PizzaAPIRepository(client: MockHTTPClient(result: .success(json)))
        let pizzas = try await repository.fetchPizzas()

        #expect(pizzas.count == 1)
        #expect(pizzas[0].name == "Pepperoni Blast")
        #expect(pizzas[0].price(for: .small) == Decimal(string: "15.5"))
    }

    @Test func invalidJSONMapsToInvalidData() async {
        let repository = PizzaAPIRepository(
            client: MockHTTPClient(result: .success(Data("not-json".utf8)))
        )
        await #expect(throws: PizzaRepositoryError.invalidData) {
            try await repository.fetchPizzas()
        }
    }

    @Test func transportFailureMapsToNetwork() async {
        let repository = PizzaAPIRepository(
            client: MockHTTPClient(result: .failure(HTTPError.invalidResponse))
        )
        await #expect(throws: PizzaRepositoryError.network) {
            try await repository.fetchPizzas()
        }
    }
}

@MainActor
struct CatalogViewModelTests {
    @Test func changingSizeUpdatesPrice() {
        let viewModel = CatalogViewModel(pizzas: [Self.samplePizza])
        #expect(viewModel.formattedPrice == "$17.99")

        viewModel.selectedSize = .large
        viewModel.quantity = 2
        #expect(viewModel.formattedPrice == "$43.98")
    }

    @Test func decrementDoesNotGoBelowOne() {
        let viewModel = CatalogViewModel(pizzas: [Self.samplePizza])
        viewModel.decrement()
        #expect(viewModel.quantity == 1)
    }

    private static let samplePizza = Pizza(
        id: "midnight-harvest",
        name: "Midnight Harvest",
        description: "Olives and cheese.",
        imageURL: URL(string: "https://example.com/pizza.png")!,
        variants: [
            PizzaVariant(size: .small, price: Decimal(string: "14.99")!),
            PizzaVariant(size: .medium, price: Decimal(string: "17.99")!),
            PizzaVariant(size: .large, price: Decimal(string: "21.99")!)
        ],
        defaultSize: .medium
    )
}

private struct MockHTTPClient: HTTPClient {
    let result: Result<Data, Error>

    func data(from url: URL) async throws -> Data {
        try result.get()
    }
}
