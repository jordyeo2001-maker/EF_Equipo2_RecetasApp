import SwiftUI

// P04: Mis favoritas en tiempo real
struct FavoritesView: View {
    @Environment(FavoritesViewModel.self) private var saved

    var body: some View {
        NavigationStack {
            List(saved.items) { item in
                HStack(spacing: 12) {
                    RemoteImage(url: item.imageURL.flatMap(URL.init(string:)))
                        .frame(width: 56, height: 56)
                        .clipShape(.rect(cornerRadius: 8))
                    VStack(alignment: .leading) {
                        Text(item.name).font(.headline)
                        Text(item.category)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(item.addedAt, format: .dateTime.day().month().hour().minute())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .overlay {
                if saved.items.isEmpty {
                    ContentUnavailableView("Aún no tienes favoritas", systemImage: "heart",
                                           description: Text("Agrega recetas desde su detalle."))
                }
            }
            .navigationTitle("Mis favoritas")
        }
    }
}

#Preview {
    FavoritesView()
        .environment(FavoritesViewModel())
}
