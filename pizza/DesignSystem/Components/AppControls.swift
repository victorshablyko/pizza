import SwiftUI

struct CircleIconButton: View {
    let assetName: String
    var iconSize: CGFloat = 24
    var action: (() -> Void)?

    var body: some View {
        Button(action: { action?() }) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 48, height: 48)
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
                Image(assetName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
            }
        }
        .buttonStyle(.plain)
        .allowsHitTesting(action != nil)
    }
}

struct PrimaryButton: View {
    let title: String
    var width: CGFloat = 83
    var action: (() -> Void)?

    var body: some View {
        Button(action: { action?() }) {
            Text(title)
                .font(AppFont.extraBold(24))
                .foregroundStyle(.white)
                .frame(width: width, height: 48)
                .background(Color.accentColor, in: Capsule())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(action != nil)
    }
}

struct SizePickerView: View {
    let sizes: [PizzaSize]
    @Binding var selected: PizzaSize

    var body: some View {
        ZStack(alignment: .top) {
            ForEach(Array(sizes.enumerated()), id: \.element.id) { index, size in
                Button {
                    selected = size
                } label: {
                    sizeChip(size)
                }
                .buttonStyle(.plain)
                .offset(x: chipOffsetX(index: index, count: sizes.count), y: size == .medium ? 16 : 0)
            }
        }
        .frame(width: 244, height: 64, alignment: .top)
    }

    private func sizeChip(_ size: PizzaSize) -> some View {
        Text(size.rawValue)
            .font(AppFont.semiBold(18))
            .tracking(-0.36)
            .foregroundStyle(size == selected ? Color.white : Color.black)
            .frame(width: 48, height: 48)
            .background(
                Circle().fill(size == selected ? Color.black : Color.white)
            )
            .overlay {
                if size == selected {
                    Circle().stroke(Color.white, lineWidth: 2)
                }
            }
            .shadow(
                color: .black.opacity(size == selected ? 0 : 0.15),
                radius: 4,
                y: 2
            )
    }

    private func chipOffsetX(index: Int, count: Int) -> CGFloat {
        guard count > 1 else { return 0 }
        let usable: CGFloat = 244 - 48
        let x = usable * CGFloat(index) / CGFloat(count - 1)
        return x - usable / 2
    }
}

struct QuantityStepperView: View {
    let quantity: Int
    var onDecrement: () -> Void
    var onIncrement: () -> Void

    var body: some View {
        ZStack {
            Capsule()
                .fill(Color("Highlight"))
            HStack(spacing: 0) {
                stepperButton(plus: false, action: onDecrement)
                Spacer(minLength: 0)
                Text("\(quantity)")
                    .font(AppFont.extraBold(24))
                    .foregroundStyle(.black)
                    .frame(width: 47)
                Spacer(minLength: 0)
                stepperButton(plus: true, action: onIncrement)
            }
        }
        .frame(width: 143, height: 48)
    }

    private func stepperButton(plus: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.15), radius: 4, y: 2)
                Capsule()
                    .fill(Color.black)
                    .frame(width: 14, height: 1.5)
                if plus {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: 1.5, height: 14)
                }
            }
            .frame(width: 48, height: 48)
        }
        .buttonStyle(.plain)
    }
}

struct BananaScaleView: View {
    var body: some View {
        Image("BananaScale")
            .resizable()
            .scaledToFit()
            .frame(width: 97, height: 63)
    }
}

struct ZoomLoupeView: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.18))
                .frame(width: 88, height: 88)
                .blur(radius: 18)
            Image("IconZoom")
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .shadow(color: .black.opacity(0.25), radius: 4, y: 1)
        }
        .frame(width: 88, height: 88)
        .contentShape(Rectangle())
    }
}
