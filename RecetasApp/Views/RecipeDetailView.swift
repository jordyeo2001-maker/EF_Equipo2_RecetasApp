import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @Environment(FavoritesViewModel.self) private var favorites

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                RemoteImage(url: recipe.imageURL)
                    .frame(height: 250)
                    .clipShape(.rect(cornerRadius: 20))
                    .accessibilityLabel("Foto de \(recipe.name)")

                VStack(alignment: .leading, spacing: 8) {
                    Text(recipe.name)
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                    Label("Categoría · \(recipe.category)", systemImage: "tag")
                    Label("Origen · \(recipe.area)", systemImage: "globe")
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Ingredientes")
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                    if recipe.ingredients.isEmpty {
                        Text("No hay ingredientes disponibles.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(recipe.ingredients.indices, id: \.self) { index in
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 7))
                                .foregroundStyle(.tint)
                                .accessibilityHidden(true)
                            Text(recipe.ingredients[index])
                        }
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 12) {
                    Text("Preparación")
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(recipe.instructions.isEmpty ? "Sin instrucciones." : recipe.instructions)
                        .lineSpacing(5)
                        .textSelection(.enabled)
                }
            }
            .frame(maxWidth: 660, alignment: .leading)
            .padding(18)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            favoriteButton
                .frame(maxWidth: 660)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(.regularMaterial)
        }
    }

    private var favoriteButton: some View {
        let saved = favorites.contains(recipe)
        let pending = favorites.isPending(recipe.id)
        return Button {
            favorites.add(recipe)
        } label: {
            Group {
                if pending {
                    Label("Guardando…", systemImage: "arrow.triangle.2.circlepath")
                } else if saved {
                    Label("En favoritas", systemImage: "checkmark")
                } else {
                    Label("Agregar a favoritas", systemImage: "plus")
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(!favorites.canAdd(recipe))
        .accessibilityHint(favorites.isReady ? "" : "Espera a que se conecten las favoritas.")
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: SampleRecipes.all[0])
    }
    .environment(FavoritesViewModel())
}
