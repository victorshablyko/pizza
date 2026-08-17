import SwiftUI

@main
struct pizzaApp: App {
    private let dependencies = AppDependencies.live

    var body: some Scene {
        WindowGroup {
            AppFlowView(dependencies: dependencies)
        }
    }
}
