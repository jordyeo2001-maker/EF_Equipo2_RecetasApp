import Foundation
import Observation
import FirebaseFirestore

@MainActor
@Observable
final class FavoritesViewModel {
    var items: [FavoriteRecipe] = []
    var errorMessage: String?

    private let service = FavoritesService()
    private var listener: ListenerRegistration?

    // P03: ¿ya está guardado?
    func contains(_ recipe: Recipe) -> Bool {
        items.contains { $0.recipeId == recipe.id }
    }

    func add(_ recipe: Recipe) {
        guard !contains(recipe) else { return }
        do {
            try service.add(FavoriteRecipe(recipe: recipe))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // P04: encender y apagar el listener
    func startListening() {
        guard listener == nil else { return }
        listener = service.listen { [weak self] items in
            Task { @MainActor in self?.items = items }
        } onError: { [weak self] error in
            Task { @MainActor in self?.errorMessage = error.localizedDescription }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }
}
