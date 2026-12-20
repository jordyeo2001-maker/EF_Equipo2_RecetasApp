import SwiftUI

// P02: detalle · P03: guardar en Firestore
struct RecipeDetailView: View {
    let recipe: Recipe
    @Environment(FavoritesViewModel.self) private var favorites

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                RemoteImage(url: recipe.imageURL)
                    .frame(height: 280)
                    .clipShape(.rect(cornerRadius: 16))

                Text(recipe.name)
                    .font(.largeTitle.bold())

                Text("\(recipe.category) · \(recipe.area)")
                    .foregroundStyle(.secondary)

                Button {
                    favorites.add(recipe)
                } label: {
                    Label(favorites.contains(recipe) ? "En favoritas" : "Agregar a favoritas",
                          systemImage: favorites.contains(recipe) ? "checkmark" : "heart")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(favorites.contains(recipe))

                Text("Ingredientes")
                    .font(.title2.bold())
                ForEach(recipe.ingredients, id: \.self) { ingredient in
                    Label(ingredient, systemImage: "circle.fill")
                        .labelStyle(.titleAndIcon)
                        .font(.body)
                }

                Text("Preparación")
                    .font(.title2.bold())
                Text(recipe.instructions)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: SampleRecipes.all[0])
    }
    .environment(FavoritesViewModel())
}
