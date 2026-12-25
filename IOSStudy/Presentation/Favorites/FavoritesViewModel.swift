import Observation

@MainActor
@Observable
final class FavoritesViewModel {
    private let favorites: FavoritesStore

    init(favorites: FavoritesStore) {
        self.favorites = favorites
    }

    var state: ViewState<[FavoriteProduct]> { favorites.state }

    var products: [FavoriteProduct] { state.value ?? [] }

    func retry() async {
        await favorites.load()
    }

    func remove(_ favorite: FavoriteProduct) async {
        await favorites.remove(id: favorite.id)
    }
}
