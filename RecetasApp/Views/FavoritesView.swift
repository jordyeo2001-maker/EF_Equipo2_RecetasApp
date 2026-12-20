import SwiftUI

struct FavoritesView: View {
    @Environment(FavoritesViewModel.self) private var favorites

    var body: some View {
        NavigationStack {
            Group {
                if favorites.isLoading && favorites.items.isEmpty {
                    ProgressView("Cargando favoritas…")
                } else if !favorites.isReady && favorites.errorMessage != nil {
                    ContentUnavailableView(
                        "Favoritas sin conexión",
                        systemImage: "icloud.slash",
                        description: Text("Usa Reintentar para volver a sincronizarlas.")
                    )
                } else if favorites.items.isEmpty {
                    ContentUnavailableView(
                        "Aún no tienes favoritas",
                        systemImage: "heart",
                        description: Text("Abre una receta y pulsa «Agregar a favoritas».")
                    )
                } else {
                    List(favorites.items) { item in
                        favoriteRow(item)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Mis favoritas")
        }
    }

    private func favoriteRow(_ item: FavoriteRecipe) -> some View {
        HStack(spacing: 14) {
            RemoteImage(url: item.imageURL.flatMap(URL.init(string:)))
                .frame(width: 60, height: 60)
                .clipShape(.rect(cornerRadius: 12))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name).font(.headline)
                Text(item.category)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if let date = item.addedAt {
                    Text(date, format: .dateTime.day().month().year().hour().minute())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 4)
            if favorites.isPending(item.recipeId) {
                ProgressView().accessibilityLabel("Sincronizando")
            } else {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.red)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    FavoritesView()
        .environment(FavoritesViewModel())
}
