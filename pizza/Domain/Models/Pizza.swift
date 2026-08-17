import Foundation

struct PizzaVariant: Equatable, Sendable {
    let size: PizzaSize
    let price: Decimal
}

struct Pizza: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let description: String
    let imageURL: URL
    let variants: [PizzaVariant]
    let defaultSize: PizzaSize

    func variant(for size: PizzaSize) -> PizzaVariant? {
        variants.first { $0.size == size }
    }

    func price(for size: PizzaSize) -> Decimal? {
        variant(for: size)?.price
    }
}
