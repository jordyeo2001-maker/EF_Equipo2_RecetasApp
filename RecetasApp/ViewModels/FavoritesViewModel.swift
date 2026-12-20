import Foundation
import Observation
import FirebaseFirestore

@MainActor
@Observable
final class FavoritesViewModel {
    private(set) var items: [FavoriteRecipe] = []
    private(set) var isReady = false
    private(set) var isLoading = false
    var errorMessage: String?

    private let service: any FavoritesStore
    private var pendingIDs: Set<String> = []
    @ObservationIgnored private var listener: ListenerRegistration?
    @ObservationIgnored private var session = UUID()

    init(service: any FavoritesStore = FavoritesService()) {
        self.service = service
    }

    func contains(_ recipe: Recipe) -> Bool {
        items.contains { $0.recipeId == recipe.id }
    }

    func isPending(_ id: String) -> Bool {
        pendingIDs.contains(id)
    }

    func canAdd(_ recipe: Recipe) -> Bool {
        isReady && !contains(recipe) && !isPending(recipe.id)
    }

    func add(_ recipe: Recipe) {
        guard canAdd(recipe) else { return }
        // Block a second tap before the first asynchronous call can yield.
        pendingIDs.insert(recipe.id)
        errorMessage = nil
        Task {
            defer { pendingIDs.remove(recipe.id) }
            do {
                try await service.addIfMissing(FavoriteRecipe(recipe: recipe))
            } catch {
                errorMessage = "No se pudo guardar la receta. Revisa tu conexión y vuelve a intentarlo."
            }
        }
    }

    func startListening() {
        guard listener == nil else { return }
        isLoading = true
        isReady = false
        errorMessage = nil
        let current = session
        listener = service.listen { [weak self] result in
            Task { @MainActor in
                guard let self, self.session == current else { return }
                self.receive(result)
            }
        }
    }

    private func receive(_ result: Result<[FavoriteRecipe], Error>) {
        isLoading = false
        switch result {
        case .success(let recipes):
            // Keep the most recent row for each recipe, even if the database contains old duplicates.
            var seen = Set<String>()
            items = recipes.filter { seen.insert($0.recipeId).inserted }
            isReady = true
        case .failure:
            stopListening()
            errorMessage = "No se pudieron cargar las favoritas. Revisa la conexión y las reglas de Firestore."
        }
    }

    func stopListening() {
        session = UUID()
        listener?.remove()
        listener = nil
        isLoading = false
        isReady = false
    }
}
