    # Recetas App · Evaluación final (EF) · Aula 1

    Proyecto base. Lee el enunciado y las instrucciones (Blackboard) antes de empezar.

    ## Antes del examen

    1. Agrega el `GoogleService-Info.plist` del proyecto de Firebase de tu equipo a la carpeta `RecetasApp` (bundle ID `pe.edu.cibertec.RecetasApp`).
    2. Abre `RecetasApp.xcodeproj` y espera a que Xcode descargue **firebase-ios-sdk 11.15.0**.
    3. Compila con ⌘B y ejecuta con ⌘R: la app debe abrir sin cerrarse.

    ## Ya viene listo (no lo modifiques)

    | Archivo | Qué hace |
    |---|---|
    | `RecetasAppApp.swift` | `FirebaseApp.configure()` |
    | `Models/Recipe.swift` | Modelo `Recipe` |
| `Models/RecipeDTO.swift` | DTOs de TheMealDB y `toRecipe()` |
| `Services/RecipeAPIService.swift` | `searchRecipes(query:) async throws -> [Recipe]` |
| `Data/SampleRecipes.swift` | Datos de ejemplo para los `#Preview` |
    | `firestore.rules` | Plantilla de reglas (P05) |

    API: [TheMealDB](https://www.themealdb.com/api.php), gratis y sin clave.

    ## Integrantes (Equipo 2)

    | Código | Apellidos y nombres |
    |---|---|
    | i202504392 | Esteban Osorio Jordy Jhonatan |
    | i201910984 | Castillo Pérez Ricardo |
    | i202504176 | Mora Escobar Jorge Luis |
    | i202408366 | Chapa Santos David Antony |

    | Código | Apellidos y nombres |
    |---|---|
    | | |
