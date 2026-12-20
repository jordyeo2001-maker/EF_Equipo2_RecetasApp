import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var favorites = FavoritesViewModel()

    var body: some View {
        TabView {
            RecipesView()
                .tabItem {
                    Label("Recetas", systemImage: "fork.knife")
                }

            FavoritesView()
                .tabItem {
                    Label("Mis favoritas", systemImage: "heart.fill")
                }
        }
        .environment(favorites)
        .environment(\.locale, Locale(identifier: "es_PE"))
        .safeAreaInset(edge: .top, spacing: 0) {
            if let message = favorites.errorMessage {
                HStack {
                    Text(message).font(.subheadline)
                    Spacer()
                    if favorites.isReady {
                        Button("Cerrar") { favorites.errorMessage = nil }
                    } else {
                        Button("Reintentar") { favorites.startListening() }
                    }
                }
                .padding()
                .background(.regularMaterial)
            }
        }
        // Both tabs share one subscription while the app is in the foreground.
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                favorites.startListening()
            } else if phase == .background {
                favorites.stopListening()
            }
        }
        .onDisappear {
            favorites.stopListening()
        }
    }
}

#Preview {
    ContentView()
}
