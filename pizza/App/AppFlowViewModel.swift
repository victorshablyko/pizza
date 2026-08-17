import Foundation

enum AppPhase: Equatable {
    case assembling
    case filling
    case morphing
    case catalog
}

@Observable
final class AppFlowViewModel {
    private(set) var phase: AppPhase = .assembling
    private(set) var pizzas: [Pizza] = []
    private(set) var catalogViewModel: CatalogViewModel?
    private(set) var loadError: PizzaRepositoryError?
    private(set) var isFetching = false

    let imageLoader: any ImageLoading
    private let repository: any PizzaRepository

    private var assembled = false
    private var dataSettled = false

    init(repository: any PizzaRepository, imageLoader: any ImageLoading) {
        self.repository = repository
        self.imageLoader = imageLoader
    }

    func start() async {
        isFetching = true
        do {
            let result = try await repository.fetchPizzas()
            pizzas = result
            if catalogViewModel == nil {
                catalogViewModel = CatalogViewModel(pizzas: result)
            }
            loadError = nil
            imageLoader.prefetch(result.map(\.imageURL))
        } catch let error as PizzaRepositoryError {
            loadError = error
        } catch {
            loadError = .network
        }
        isFetching = false
        dataSettled = true
        advanceFromSplashIfReady()
    }

    func didFinishAssembling() {
        assembled = true
        advanceFromSplashIfReady()
    }

    func retryLoading() async {
        dataSettled = false
        await start()
    }

    func completeFill() {
        guard phase == .filling else { return }
        phase = .morphing
    }

    func completeMorph() {
        guard phase == .morphing else { return }
        phase = .catalog
    }

    private func advanceFromSplashIfReady() {
        guard assembled, dataSettled, phase == .assembling else { return }
        phase = .filling
    }
}
