import Foundation
import FirebaseFirestore

protocol FavoritesStore {
    func addIfMissing(_ item: FavoriteRecipe) async throws
    func listen(onChange: @escaping (Result<[FavoriteRecipe], Error>) -> Void) -> ListenerRegistration
}

struct FavoritesService: FavoritesStore {
    private var collection: CollectionReference {
        Firestore.firestore().collection("favorites")
    }

    func addIfMissing(_ item: FavoriteRecipe) async throws {
        // Another device may have saved this recipe while our listener was catching up.
        let matches = try await collection.whereField("recipeId", isEqualTo: item.recipeId)
            .limit(to: 1)
            .getDocuments(source: .server)
        guard matches.documents.isEmpty else { return }

        // Wait for the write acknowledgement, including permission errors.
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            do {
                try collection.addDocument(from: item) { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    func listen(onChange: @escaping (Result<[FavoriteRecipe], Error>) -> Void) -> ListenerRegistration {
        collection.order(by: "addedAt", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error {
                    onChange(.failure(error))
                    return
                }
                guard let snapshot else { return }
                do {
                    let items = try snapshot.documents.map {
                        try $0.data(as: FavoriteRecipe.self, with: .estimate)
                    }
                    onChange(.success(items))
                } catch {
                    onChange(.failure(error))
                }
            }
    }
}
