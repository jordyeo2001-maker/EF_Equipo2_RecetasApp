import SwiftUI

// P01: pantalla principal con la API y sus estados
struct RecipesView: View {
    @State private var viewModel = RecipesViewModel()
    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Recetas")
                .navigationDestination(for: Recipe.self) { recipe in
                    RecipeDetailView(recipe: recipe)
                }
                // Bonus: búsqueda
                .searchable(text: $viewModel.query, prompt: "Buscar recetas (en inglés)")
                .onSubmit(of: .search) {
                    Task { await viewModel.loadRecipes() }
                }
                .task { await viewModel.loadRecipes() }
                .refreshable { await viewModel.loadRecipes() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Cargando recetas…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ContentUnavailableView {
                Label("No se pudo cargar", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Reintentar") {
                    Task { await viewModel.loadRecipes() }
                }
                .buttonStyle(.borderedProminent)
            }
        case .loaded(let items) where items.isEmpty:
            ContentUnavailableView.search(text: viewModel.query)
        case .loaded(let items):
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(items) { recipe in
                        // P02: navegación al detalle
                        NavigationLink(value: recipe) {
                            RecipeCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    RecipesView()
        .environment(FavoritesViewModel())
}
