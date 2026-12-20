import Foundation
import FirebaseFirestore

struct FavoriteRecipe: Identifiable, Codable {
    @DocumentID var id: String?
    let recipeId: String
    let name: String
    let category: String
    @ExplicitNull var imageURL: String?
    @ServerTimestamp var addedAt: Date?

    init(recipe: Recipe) {
        recipeId = recipe.id
        name = recipe.name
        category = recipe.category
        imageURL = recipe.imageURL?.absoluteString
        // Firestore supplies the time so devices share the same clock.
        addedAt = nil
    }
}
