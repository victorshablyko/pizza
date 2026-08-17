import SwiftUI

struct AppFlowView: View {
    @State private var viewModel: AppFlowViewModel
    @State private var blob: BlobLayout = .hidden
    @State private var splashScale: CGFloat = 1
    @State private var splashOpacity: CGFloat = 1
    @State private var catalogOpacity: CGFloat = 0

    init(dependencies: AppDependencies) {
        _viewModel = State(
            initialValue: AppFlowViewModel(
                repository: dependencies.pizzaRepository,
                imageLoader: dependencies.imageLoader
            )
        )
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.white.ignoresSafeArea()

                beigeBlob(in: geo.size)

                SplashView(pizzaScale: splashScale) {
                    viewModel.didFinishAssembling()
                }
                .opacity(splashOpacity)
                .allowsHitTesting(false)

                if let catalogViewModel = viewModel.catalogViewModel {
                    CatalogView(
                        viewModel: catalogViewModel,
                        imageLoader: viewModel.imageLoader,
                        loadError: viewModel.loadError,
                        onRetry: {
                            Task { await viewModel.retryLoading() }
                        }
                    )
                    .opacity(catalogOpacity)
                    .allowsHitTesting(catalogOpacity > 0.5)
                } else if viewModel.phase == .catalog || viewModel.phase == .morphing {
                    CatalogErrorView(error: viewModel.loadError) {
                        Task { await viewModel.retryLoading() }
                    }
                    .opacity(catalogOpacity)
                    .allowsHitTesting(catalogOpacity > 0.5)
                }
            }
            .onChange(of: viewModel.phase) { _, phase in
                handlePhaseChange(phase)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
        .task {
            await viewModel.start()
        }
    }

    private func beigeBlob(in size: CGSize) -> some View {
        let scale = DesignCanvas.scale(for: size)
        return Circle()
            .fill(Color("Highlight"))
            .frame(width: blob.diameter * scale, height: blob.diameter * scale)
            .position(x: size.width / 2, y: blob.centerY * scale)
            .opacity(blob.opacity)
            .allowsHitTesting(false)
    }

    private func handlePhaseChange(_ phase: AppPhase) {
        switch phase {
        case .assembling:
            break
        case .filling:
            withAnimation(.easeInOut(duration: AppMotion.fillDuration)) {
                blob = .fill
                splashScale = 0.03
                splashOpacity = 0
            }
            Task {
                try? await Task.sleep(for: .seconds(AppMotion.fillDuration + 0.04))
                viewModel.completeFill()
            }
        case .morphing:
            withAnimation(.easeInOut(duration: AppMotion.morphDuration)) {
                blob = .header
                catalogOpacity = 1
            }
            Task {
                try? await Task.sleep(for: .seconds(AppMotion.morphDuration + 0.04))
                viewModel.completeMorph()
            }
        case .catalog:
            blob = .header
            catalogOpacity = 1
            splashOpacity = 0
        }
    }
}

private struct BlobLayout: Equatable {
    var diameter: CGFloat
    var centerY: CGFloat
    var opacity: CGFloat

    static let hidden = BlobLayout(
        diameter: DesignCanvas.splashPizza,
        centerY: DesignCanvas.splashPizzaTop + DesignCanvas.splashPizza / 2,
        opacity: 0
    )

    static let fill = BlobLayout(
        diameter: DesignCanvas.fillEllipse,
        centerY: DesignCanvas.fillCenterY,
        opacity: 1
    )

    static let header = BlobLayout(
        diameter: DesignCanvas.headerEllipse,
        centerY: DesignCanvas.headerCenterY,
        opacity: 1
    )
}

struct CatalogErrorView: View {
    let error: PizzaRepositoryError?
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Couldn't load pizzas")
                .font(AppFont.semiBold(24))
            Text(errorMessage)
                .font(AppFont.regular(14))
                .foregroundStyle(.black.opacity(0.7))
                .multilineTextAlignment(.center)
            Button("Retry", action: retry)
                .font(AppFont.extraBold(18))
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .frame(height: 48)
                .background(Color.accentColor, in: Capsule())
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .padding(.bottom, 80)
    }

    private var errorMessage: String {
        switch error {
        case .network: "Check your connection and try again."
        case .empty: "The menu is empty right now."
        default: "Something went wrong."
        }
    }
}
