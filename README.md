# Recetas App · Equipo 2

Aplicación para iOS 17 desarrollada con SwiftUI y MVVM. La pestaña **Recetas** consulta [TheMealDB](https://www.themealdb.com/api.php). **Mis favoritas** muestra en tiempo real las recetas guardadas por quienes usan la misma base de Firestore.

[Repositorio del Equipo 2](https://github.com/jordyeo2001-maker/EF_Equipo2_RecetasApp)

## Integrantes

| Código | Apellidos y nombres |
|---|---|
| i202504392 | Esteban Osorio Jordy Jhonatan |
| i201910984 | Castillo Pérez Ricardo |
| i202504176 | Mora Escobar Jorge Luis |
| i202408366 | Chapa Santos David Antony |

## Ejecutar en la Mac

1. Abrir `RecetasApp.xcodeproj` en Xcode 16 o posterior. Esperar la resolución de Firebase iOS SDK 11.15.0 mediante Swift Package Manager.
2. Verificar que `RecetasApp/GoogleService-Info.plist` pertenezca al destino RecetasApp. El identificador de la aplicación es `pe.edu.cibertec.RecetasApp`.
3. En el proyecto de Firebase del equipo, revisar **Firestore Database → Reglas**. Comparar las reglas activas con `firestore.rules`. Publicar las reglas del ejercicio en la base de prácticas para habilitar el guardado. El archivo local por sí solo no cambia la consola.
4. Seleccionar un simulador iPhone con iOS 17 o posterior. Compilar con **⌘B** y ejecutar con **⌘R**.

## Qué comprobar

| Parte | Prueba | Resultado esperado |
|---|---|---|
| P01 · API | Abrir la app. Buscar `pasta` y luego `zzzxq987xyz`. Probar otra búsqueda sin internet, reconectar y pulsar **Reintentar**. | Carga inicial de `chicken`, cuadrícula de fotos, estado vacío, error recuperable y nueva carga. |
| P02 · Detalle | Tocar una receta y recorrer la pantalla. | Foto, nombre, categoría, origen, ingredientes y preparación de esa receta. |
| P03 · Guardado | Elegir una receta nueva, tocar dos veces rápidamente **Agregar a favoritas**, volver atrás y abrirla otra vez. | Un documento nuevo en `favorites` y botón **En favoritas** deshabilitado. |
| P04 · Tiempo real | Abrir **Mis favoritas** en otro simulador con el mismo proyecto. Guardar una segunda receta desde el primero. | La nueva aparece arriba sin recargar. Si la colección está vacía se muestra **Aún no tienes favoritas**. |
| P05 · Reglas | En el simulador de reglas, leer `favorites/prueba`, intentar crear un documento con un campo extra y probar actualizar o borrar uno existente. | La lectura está permitida. La creación inválida, la edición y el borrado se rechazan. |

Los textos de la interfaz están en español. Los nombres, categorías, ingredientes e instrucciones conservan el contenido que devuelve la API. Escribir las búsquedas en inglés y pulsar Buscar en el teclado.

## Organización

- `ContentView` crea las dos pestañas y comparte una instancia de `FavoritesViewModel`. Al pasar a segundo plano se retira la escucha. Al volver se inicia una sola vez.
- `RecipesViewModel` gestiona los estados de carga, error y datos. `RecipeAPIService` descarga la respuesta y `MealDTO.toRecipe()` la transforma al modelo que se muestra.
- `RecipesView` usa navegación por valor. `RecipeDetailView` presenta el objeto seleccionado y envía la acción de guardar al ViewModel.
- `FavoritesViewModel` comprueba las recetas conocidas y las pendientes. `FavoritesService` consulta por `recipeId` antes de guardar con `addDocument(from:)` y escucha los cambios con `addSnapshotListener`.

## Datos de Firestore

La colección raíz `favorites` es compartida y admite lectura pública para el ejercicio. No requiere una cuenta de usuario. Cada documento tiene un identificador automático leído con `@DocumentID`. El identificador de la receta de TheMealDB se guarda por separado en `recipeId`.

| Campo | Contenido |
|---|---|
| `recipeId` | Identificador de TheMealDB en texto |
| `name` | Nombre de la receta |
| `category` | Categoría |
| `imageURL` | URL de imagen de TheMealDB o valor nulo mediante `@ExplicitNull` |
| `addedAt` | Fecha de servidor mediante `@ServerTimestamp` |

Las reglas validan los cinco campos y bloquean las modificaciones, las eliminaciones y el acceso a otras rutas. Esta configuración está pensada para la evaluación. No guardar datos personales en esta colección pública.

La app bloquea el doble toque y comprueba los guardados anteriores. Dos dispositivos podrían consultar y escribir en el mismo instante porque los ID se generan automáticamente. La lista muestra una sola fila por `recipeId`, con la más reciente primero.
