import Foundation
import Observation

@MainActor
@Observable
final class ProductDetailViewModel {
    let productTitle: String
    private(set) var state: ViewState<ProductDetail> = .loading
    @ObservationIgnored private var loadedAt: Date?

    private let productID: Product.ID
    private let fetchDetail: FetchProductDetailUseCase
    private let favorites: FavoritesStore

    init(
        productID: Product.ID,
        productTitle: String,
        fetchDetail: FetchProductDetailUseCase,
        favorites: FavoritesStore
    ) {
        self.productID = productID
        self.productTitle = productTitle
        self.fetchDetail = fetchDetail
        self.favorites = favorites
    }

    var isFavorite: Bool { favorites.contains(productID) }

    /// Bỏ yêu thích thì lúc nào cũng được; muốn thêm phải tải xong thông tin sản phẩm để lưu.
    var canChangeFavorite: Bool { isFavorite || state.value != nil }

    func loadIfNeeded() async {
        guard state.value == nil else { return }
        await load()
    }

    /// App quay lại từ nền: thử lại nếu lần trước lỗi, tải mới nếu dữ liệu đã cũ.
    func refreshIfStale() async {
        switch state {
        case .loading:
            return
        case .failed:
            await load()
        case .loaded:
            guard let loadedAt, loadedAt.isStale else { return }
            await load()
        }
    }

    func load() async {
        if state.value == nil { state = .loading }
        do {
            state = .loaded(try await fetchDetail(id: productID))
            loadedAt = .now
        } catch {
            // Đã có thông tin của chính sản phẩm này thì giữ lại, không thay bằng màn hình lỗi.
            guard !Task.isCancelled, state.value == nil else { return }
            state = .failed(AppError(error))
        }
    }

    func addToFavorites() async {
        guard let product = state.value?.product else { return }
        await favorites.add(product)
    }

    func removeFromFavorites() async {
        await favorites.remove(id: productID)
    }
}
