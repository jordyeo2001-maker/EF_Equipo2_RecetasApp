import SwiftUI

struct RemoteImage: View {
    let url: URL?

    var body: some View {
        // The container fixes the crop regardless of the photo's aspect ratio.
        Rectangle()
            .fill(Color(.tertiarySystemFill))
            .overlay {
                if let url {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .failure:
                            placeholder
                        case .empty:
                            ProgressView()
                        @unknown default:
                            placeholder
                        }
                    }
                } else {
                    placeholder
                }
            }
            .clipped()
    }

    private var placeholder: some View {
        Image(systemName: "fork.knife")
            .font(.title2)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Foto no disponible")
    }
}

#Preview {
    RemoteImage(url: nil)
        .frame(width: 160, height: 160)
}
