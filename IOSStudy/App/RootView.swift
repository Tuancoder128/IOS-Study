import SwiftUI

/// Khung app: hai tab, mỗi tab có ngăn xếp màn hình riêng.
struct RootView: View {
    let container: AppContainer

    @State private var navigation = NavigationState()
    @SceneStorage("navigation") private var savedNavigation: Data?

    var body: some View {
        @Bindable var favorites = container.favorites

        TabView(selection: $navigation.tab) {
            NavigationStack(path: $navigation.productPath) {
                ProductListView(viewModel: container.makeProductListViewModel())
                    .navigationDestination(for: ProductRoute.self) { productDetail($0) }
            }
            .tabItem { Label("Products", systemImage: "bag") }
            .tag(AppTab.products)

            NavigationStack(path: $navigation.favoritePath) {
                FavoritesView(viewModel: container.makeFavoritesViewModel())
                    .navigationDestination(for: ProductRoute.self) { productDetail($0) }
            }
            .tabItem { Label("Favorites", systemImage: "heart") }
            .tag(AppTab.favorites)
        }
        .alert("Couldn't Update Favorites", isPresented: $favorites.isShowingSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your change wasn't saved. Please try again.")
        }
        .onAppear { restoreNavigation() }
        .onChange(of: navigation) { savedNavigation = try? JSONEncoder().encode(navigation) }
        .task { await container.favorites.load() }
    }

    private func productDetail(_ route: ProductRoute) -> some View {
        ProductDetailView(viewModel: container.makeProductDetailViewModel(productID: route.id))
    }

    private func restoreNavigation() {
        guard let savedNavigation,
              let saved = try? JSONDecoder().decode(NavigationState.self, from: savedNavigation)
        else { return }
        navigation = saved
    }
}
