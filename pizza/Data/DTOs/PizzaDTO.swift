import Foundation

struct PizzasResponseDTO: Decodable, Equatable {
    let pizzas: [PizzaDTO]
}

struct PizzaDTO: Decodable, Equatable {
    let id: String
    let name: String
    let description: String
    let imageURL: URL
    let variants: [PizzaVariantDTO]
    let defaultSize: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case imageURL = "image_url"
        case variants
        case defaultSize = "default_size"
    }
}

struct PizzaVariantDTO: Decodable, Equatable {
    let size: String
    let price: Decimal

    enum CodingKeys: String, CodingKey {
        case size
        case price
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        size = try container.decode(String.self, forKey: .size)
        let amount = try container.decode(Double.self, forKey: .price)
        price = Decimal(string: String(format: "%.2f", amount)) ?? Decimal(amount)
    }
}

enum PizzaMapper {
    static func map(_ response: PizzasResponseDTO) throws -> [Pizza] {
        let pizzas = try response.pizzas.map { try map($0) }
        guard pizzas.isEmpty == false else {
            throw PizzaRepositoryError.empty
        }
        return pizzas
    }

    static func map(_ dto: PizzaDTO) throws -> Pizza {
        let variants = dto.variants.compactMap { variant -> PizzaVariant? in
            guard let size = PizzaSize(rawValue: variant.size) else { return nil }
            return PizzaVariant(size: size, price: variant.price)
        }
        guard variants.isEmpty == false else {
            throw PizzaRepositoryError.invalidData
        }

        let defaultSize = dto.defaultSize.flatMap(PizzaSize.init(rawValue:))
            ?? variants.first?.size
            ?? .medium

        return Pizza(
            id: dto.id,
            name: dto.name,
            description: dto.description,
            imageURL: dto.imageURL,
            variants: variants,
            defaultSize: defaultSize
        )
    }
}
