import Foundation

enum PizzaPriceCalculator {
    static func total(pizza: Pizza, size: PizzaSize, quantity: Int) -> Decimal {
        let unit = pizza.price(for: size) ?? 0
        return unit * Decimal(max(quantity, 0))
    }

    static func formatted(_ value: Decimal) -> String {
        let formatter = Self.currencyFormatter
        return formatter.string(from: value as NSDecimalNumber) ?? "$0.00"
    }

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.locale = Locale(identifier: "en_US")
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()
}
