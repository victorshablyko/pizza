import SwiftUI

struct RemotePizzaImage: View {
    let url: URL
    let loader: ImageLoading

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                Circle()
                    .fill(Color("Highlight").opacity(0.45))
            }
        }
        .task(id: url) {
            image = try? await loader.image(from: url)
        }
    }
}
