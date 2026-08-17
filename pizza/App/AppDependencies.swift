import Foundation

struct AppDependencies {
    let pizzaRepository: any PizzaRepository
    let imageLoader: any ImageLoading

    static var live: AppDependencies {
        AppDependencies(
            pizzaRepository: PizzaAPIRepository(client: URLSessionHTTPClient()),
            imageLoader: CachedImageLoader()
        )
    }
}
