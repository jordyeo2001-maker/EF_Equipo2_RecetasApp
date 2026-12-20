import Foundation
import Observation

enum LoadState {
    case loading
    case loaded([Recipe])
    case failed(String)
}

@MainActor
@Observable
final class RecipesViewModel {
    private(set) var state: LoadState = .loading
    private(set) var submittedQuery = "chicken"
    var query = "chicken"

    private let search: (String) async throws -> [Recipe]
    private var requestNumber = 0
    private var didStart = false

    init(search: @escaping (String) async throws -> [Recipe] = RecipeAPIService().searchRecipes(query:)) {
        self.search = search
    }

    func loadIfNeeded() async {
        guard !didStart else { return }
        await loadRecipes()
    }

    func loadRecipes() async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        submittedQuery = text.isEmpty ? "chicken" : text
        await fetch(showProgress: true)
    }

    func searchTextChanged() async {
        if query.isEmpty && submittedQuery != "chicken" {
            await loadRecipes()
        }
    }

    func retry() async {
        await fetch(showProgress: true)
    }

    func refresh() async {
        await fetch(showProgress: false)
    }

    private func fetch(showProgress: Bool) async {
        didStart = true
        requestNumber += 1
        let request = requestNumber
        if showProgress { state = .loading }

        // An older search must never replace a newer result.
        let nextState: LoadState
        do {
            let items = try await search(submittedQuery)
            nextState = .loaded(items)
        } catch {
            nextState = .failed(error.localizedDescription)
        }
        guard request == requestNumber else { return }
        guard !Task.isCancelled else {
            if showProgress { didStart = false }
            return
        }
        state = nextState
    }
}
