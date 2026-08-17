import SwiftUI

/// Radial wipe from 3 o'clock, clockwise. `progress` 0...1 maps to 0...360°.
struct RadialRevealMask: Shape {
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let clamped = min(max(progress, 0), 1)
        var path = Path()
        guard clamped > 0 else { return path }

        if clamped >= 1 {
            path.addRect(rect)
            return path
        }

        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = hypot(rect.width, rect.height) / 2
        // SwiftUI 0° is 3 o'clock. clockwise: false is visually clockwise (Y-down).
        let start = Angle.degrees(0)
        let end = Angle.degrees(Double(clamped) * 360)

        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: start,
            endAngle: end,
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

struct PizzaSliceAssemblerView: View {
    var revealProgress: CGFloat
    var pizzaScale: CGFloat = 1

    var body: some View {
        Image("SplashPizza")
            .resizable()
            .scaledToFit()
            .mask {
                RadialRevealMask(progress: revealProgress)
            }
            .scaleEffect(pizzaScale)
    }
}

struct SplashView: View {
    var pizzaScale: CGFloat = 1
    var onFinished: () -> Void

    @State private var revealProgress: CGFloat = 0
    @State private var didFinish = false

    var body: some View {
        GeometryReader { geo in
            let scale = DesignCanvas.scale(for: geo.size)
            let size = DesignCanvas.splashPizza * scale
            PizzaSliceAssemblerView(revealProgress: revealProgress, pizzaScale: pizzaScale)
                .frame(width: size, height: size)
                .position(
                    x: geo.size.width / 2,
                    y: (DesignCanvas.splashPizzaTop + DesignCanvas.splashPizza / 2) * scale
                )
        }
        .task {
            await playAssembly()
        }
    }

    private func playAssembly() async {
        for slice in 1...8 {
            withAnimation(.easeInOut(duration: AppMotion.sliceDuration)) {
                revealProgress = CGFloat(slice) / 8
            }
            try? await Task.sleep(for: .seconds(AppMotion.sliceStagger))
        }
        try? await Task.sleep(for: .seconds(AppMotion.sliceDuration + AppMotion.holdAfterAssemble))
        guard didFinish == false else { return }
        didFinish = true
        onFinished()
    }
}
