import SwiftUI

enum AppFont {
    static func regular(_ size: CGFloat) -> Font {
        .custom("Figtree-Regular", size: size)
    }

    static func semiBold(_ size: CGFloat) -> Font {
        .custom("Figtree-SemiBold", size: size)
    }

    static func extraBold(_ size: CGFloat) -> Font {
        .custom("Figtree-ExtraBold", size: size)
    }
}

enum AppMotion {
    static let sliceStagger: Double = 0.14
    static let sliceDuration: Double = 0.32
    static let holdAfterAssemble: Double = 0.28
    static let fillDuration: Double = 0.72
    static let morphDuration: Double = 0.9
    static let catalogFade: Double = 0.45
    static let sizeChange: Double = 0.35
    static let zoomDuration: Double = 0.55
}

enum DesignCanvas {
    static let width: CGFloat = 375
    static let height: CGFloat = 812

    static let splashPizza: CGFloat = 270
    static let splashPizzaTop: CGFloat = 271

    static let fillEllipse: CGFloat = 1127
    static let fillCenterY: CGFloat = 405.5

    static let headerEllipse: CGFloat = 607
    static let headerCenterY: CGFloat = 220.5

    static let sidePizza: CGFloat = 80
    static let carouselSnap: CGFloat = 187
    static let zoomPizza: CGFloat = 956

    static func scale(for size: CGSize) -> CGFloat {
        size.width / width
    }
}
