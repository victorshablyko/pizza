import SwiftUI

struct CatalogView: View {
    @Bindable var viewModel: CatalogViewModel
    let imageLoader: any ImageLoading
    var loadError: PizzaRepositoryError?
    var onRetry: () -> Void

    @State private var pinchScale: CGFloat = 1
    @State private var pinchLive: CGFloat = 1

    var body: some View {
        GeometryReader { geo in
            let metrics = CatalogMetrics(size: geo.size)
            ZStack {
                header(metrics: metrics)
                    .offset(y: viewModel.isZoomed ? -160 * metrics.scale : 0)
                    .opacity(viewModel.isZoomed ? 0 : 1)

                carousel(metrics: metrics)
                    .frame(height: metrics.maxPizzaDiameter)
                    .position(x: metrics.width / 2, y: metrics.pizzaCenterY)
                    .opacity(viewModel.isZoomed ? 0 : 1)
                    .allowsHitTesting(viewModel.isZoomed == false)
                    .animation(nil, value: viewModel.isZoomed)

                zoomOverlay(metrics: metrics)

                if viewModel.isZoomed == false {
                    Button {
                        withAnimation(.spring(duration: AppMotion.zoomDuration, bounce: 0.08)) {
                            viewModel.toggleZoom()
                        }
                    } label: {
                        ZoomLoupeView()
                            .scaleEffect(metrics.scale)
                    }
                    .buttonStyle(.plain)
                    .position(x: metrics.width / 2, y: metrics.pizzaCenterY)
                }

                bottomChrome(metrics: metrics)
                    .offset(y: viewModel.isZoomed ? 340 * metrics.scale : 0)
                    .opacity(viewModel.isZoomed ? 0 : 1)

                if let loadError, viewModel.pizzas.isEmpty == false {
                    errorBanner(loadError)
                }
            }
            .frame(width: metrics.width, height: metrics.height)
        }
        .onChange(of: viewModel.selectedID) { _, _ in
            viewModel.handleSelectionChange()
        }
        .onChange(of: viewModel.isZoomed) { _, zoomed in
            if zoomed == false {
                pinchScale = 1
                pinchLive = 1
            }
        }
    }

    private func header(metrics: CatalogMetrics) -> some View {
        HStack {
            CircleIconButton(assetName: "IconBack")
            Spacer()
            VStack(spacing: 2) {
                Text("Pizzas")
                    .font(AppFont.regular(10))
                    .foregroundStyle(.black.opacity(0.7))
                Text(viewModel.selectedPizza.name)
                    .font(AppFont.semiBold(24))
                    .tracking(-0.48)
                    .foregroundStyle(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer()
            CircleIconButton(assetName: "IconHeart", iconSize: 20)
        }
        .padding(.horizontal, 24 * metrics.scale)
        .padding(.top, 62 * metrics.scale)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(.easeInOut(duration: 0.2), value: viewModel.selectedID)
    }

    private func carousel(metrics: CatalogMetrics) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(viewModel.pizzas) { pizza in
                    carouselPage(pizza, metrics: metrics)
                        .id(pizza.id)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, metrics.scrollInset, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $viewModel.selectedID)
        .scrollClipDisabled()
    }

    private func carouselPage(_ pizza: Pizza, metrics: CatalogMetrics) -> some View {
        let isSelected = pizza.id == viewModel.selectedID
        let targetDiameter = isSelected
            ? metrics.pizzaDiameter(viewModel.selectedSize)
            : metrics.sidePizza
        let scale = targetDiameter / metrics.maxPizzaDiameter

        return RemotePizzaImage(url: pizza.imageURL, loader: imageLoader)
            .frame(width: metrics.maxPizzaDiameter, height: metrics.maxPizzaDiameter)
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.35), radius: 2, y: 2)
            .scaleEffect(scale, anchor: .center)
            .animation(.easeInOut(duration: 0.25), value: isSelected)
            .animation(.spring(duration: AppMotion.sizeChange, bounce: 0.2), value: viewModel.selectedSize)
            .frame(width: metrics.snap, height: metrics.maxPizzaDiameter)
            .contentShape(Rectangle())
            .onTapGesture {
                guard pizza.id != viewModel.selectedID else { return }
                withAnimation(.easeInOut(duration: 0.25)) {
                    viewModel.selectPizza(id: pizza.id)
                }
            }
    }

    private func zoomOverlay(metrics: CatalogMetrics) -> some View {
        let catalogDiameter = metrics.pizzaDiameter(viewModel.selectedSize)
        let zoomDiameter = metrics.zoomDiameter
        let scale = viewModel.isZoomed
            ? pinchScale * pinchLive
            : catalogDiameter / zoomDiameter

        return RemotePizzaImage(url: viewModel.selectedPizza.imageURL, loader: imageLoader)
            .frame(width: zoomDiameter, height: zoomDiameter)
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
            .scaleEffect(scale, anchor: .center)
            .position(
                x: metrics.width / 2,
                y: viewModel.isZoomed ? metrics.height / 2 : metrics.pizzaCenterY
            )
            .animation(.spring(duration: AppMotion.zoomDuration, bounce: 0.08), value: viewModel.isZoomed)
            .opacity(viewModel.isZoomed ? 1 : 0)
            .animation(nil, value: viewModel.isZoomed)
            .allowsHitTesting(viewModel.isZoomed)
            .onTapGesture {
                withAnimation(.spring(duration: AppMotion.zoomDuration, bounce: 0.08)) {
                    viewModel.toggleZoom()
                }
            }
            .simultaneousGesture(
                MagnifyGesture()
                    .onChanged { value in
                        pinchLive = value.magnification
                    }
                    .onEnded { value in
                        pinchScale = min(3, max(1, pinchScale * value.magnification))
                        pinchLive = 1
                    }
            )
    }

    private func bottomChrome(metrics: CatalogMetrics) -> some View {
        VStack(spacing: 0) {
            BananaScaleView()
                .scaleEffect(metrics.scale, anchor: .bottom)
            SizePickerView(sizes: viewModel.availableSizes, selected: $viewModel.selectedSize)
                .scaleEffect(metrics.scale, anchor: .top)
                .padding(.top, -20 * metrics.scale)
            Text(viewModel.selectedPizza.description)
                .font(AppFont.regular(14))
                .foregroundStyle(.black)
                .lineSpacing(6)
                .frame(width: 314 * metrics.scale, alignment: .leading)
                .padding(.top, 21 * metrics.scale)
            Spacer(minLength: 0)
            orderLine
                .padding(.bottom, 57 * metrics.scale)
        }
        .padding(.top, 449 * metrics.scale)
        .frame(width: metrics.width, height: metrics.height, alignment: .top)
        .animation(.easeInOut(duration: 0.2), value: viewModel.selectedID)
        .animation(.easeInOut(duration: 0.2), value: viewModel.quantity)
    }

    private var orderLine: some View {
        HStack(spacing: 0) {
            QuantityStepperView(
                quantity: viewModel.quantity,
                onDecrement: viewModel.decrement,
                onIncrement: viewModel.increment
            )
            Text(viewModel.formattedPrice)
                .font(AppFont.extraBold(24))
                .foregroundStyle(.black)
                .frame(width: 100)
            PrimaryButton(title: "Add")
        }
        .frame(width: 326, height: 48)
    }

    private func errorBanner(_ error: PizzaRepositoryError) -> some View {
        VStack {
            Spacer()
            Button("Retry loading", action: onRetry)
                .font(AppFont.semiBold(14))
                .padding(12)
                .background(.white, in: Capsule())
                .shadow(radius: 8)
                .padding(.bottom, 120)
        }
        .allowsHitTesting(true)
    }
}

private struct CatalogMetrics {
    let width: CGFloat
    let height: CGFloat
    let scale: CGFloat

    init(size: CGSize) {
        width = size.width
        height = size.height
        scale = size.width / DesignCanvas.width
    }

    var snap: CGFloat { DesignCanvas.carouselSnap * scale }
    var sidePizza: CGFloat { DesignCanvas.sidePizza * scale }
    var scrollInset: CGFloat { (width - snap) / 2 }
    var pizzaCenterY: CGFloat { 286 * scale }
    var zoomDiameter: CGFloat { hypot(width, height) + 2 }
    var maxPizzaDiameter: CGFloat { PizzaSize.large.imageDiameter * scale }

    func pizzaDiameter(_ size: PizzaSize) -> CGFloat {
        size.imageDiameter * scale
    }
}
