import Foundation
import SwiftData

/// Nơi duy nhất ghép các tầng lại với nhau: chọn repository thật của tầng Data rồi đưa vào view model.
@MainActor
final class AppContainer {
    let favorites: FavoritesStore

    private let productRepository: any ProductRepository
    private let sortPreference: any SortPreferenceRepository

    init() {
        do {
            let modelContainer = try ModelContainer(for: FavoriteEntity.self)
            favorites = FavoritesStore(repository: SwiftDataFavoriteRepository(modelContainer: modelContainer))
        } catch {
            fatalError("Không mở được kho dữ liệu SwiftData: \(error)")
        }
        productRepository = RemoteProductRepository(client: .dummyJSON)
        sortPreference = UserDefaultsSortPreferenceRepository(defaults: .standard)
    }

    // Các hàm tạo dưới đây có thể bị gọi lại mỗi khi SwiftUI dựng lại view. `@State` chỉ giữ bản đầu tiên, và việc khởi
    // tạo view model không gọi API nên bản thừa vô hại.

    func makeProductListViewModel() -> ProductListViewModel {
        ProductListViewModel(
            fetchProducts: FetchProductsUseCase(repository: productRepository),
            sortPreference: sortPreference,
            favorites: favorites
        )
    }

    func makeProductDetailViewModel(for route: ProductRoute) -> ProductDetailViewModel {
        ProductDetailViewModel(
            productID: route.id,
            productTitle: route.title,
            fetchDetail: FetchProductDetailUseCase(repository: productRepository),
            favorites: favorites
        )
    }

    func makeFavoritesViewModel() -> FavoritesViewModel {
        FavoritesViewModel(favorites: favorites)
    }
}
