import Foundation

@Observable
final class CatalogViewModel {
    let pizzas: [Pizza]
    var selectedID: String?
    var selectedSize: PizzaSize
    var quantity: Int
    var isZoomed: Bool

    init(pizzas: [Pizza]) {
        self.pizzas = pizzas
        let first = pizzas[0]
        self.selectedID = first.id
        self.selectedSize = first.defaultSize
        self.quantity = 1
        self.isZoomed = false
    }

    var selectedPizza: Pizza {
        pizzas.first { $0.id == selectedID } ?? pizzas[0]
    }

    var availableSizes: [PizzaSize] {
        let sizes = selectedPizza.variants.map(\.size)
        return PizzaSize.allCases.filter { sizes.contains($0) }
    }

    var formattedPrice: String {
        PizzaPriceCalculator.formatted(
            PizzaPriceCalculator.total(
                pizza: selectedPizza,
                size: selectedSize,
                quantity: quantity
            )
        )
    }

    func increment() {
        quantity = min(quantity + 1, 99)
    }

    func decrement() {
        quantity = max(quantity - 1, 1)
    }

    func toggleZoom() {
        isZoomed.toggle()
    }

    func selectPizza(id: String) {
        guard selectedID != id else { return }
        selectedID = id
    }

    func handleSelectionChange() {
        quantity = 1
        if selectedPizza.variant(for: selectedSize) == nil {
            selectedSize = selectedPizza.defaultSize
        }
        isZoomed = false
    }
}
