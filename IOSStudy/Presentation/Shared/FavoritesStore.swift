import Observation

/// Danh sách yêu thích dùng chung cho mọi màn hình: thêm hay bỏ ở một nơi thì mọi nơi khác đổi theo ngay.
@MainActor
@Observable
final class FavoritesStore {
    private(set) var state: ViewState<[FavoriteProduct]> = .loading
    /// Lần thêm hoặc bỏ vừa rồi không ghi được vào máy.
    var isShowingSaveError = false

    private let getFavorites: GetFavoritesUseCase
    private let addFavorite: AddFavoriteUseCase
    private let removeFavorite: RemoveFavoriteUseCase

    init(repository: any FavoriteRepository) {
        getFavorites = GetFavoritesUseCase(repository: repository)
        addFavorite = AddFavoriteUseCase(repository: repository)
        removeFavorite = RemoveFavoriteUseCase(repository: repository)
    }

    func contains(_ id: Product.ID) -> Bool {
        state.value?.contains { $0.id == id } ?? false
    }

    func load() async {
        do {
            state = .loaded(try await getFavorites())
        } catch {
            state = .failed(AppError(error))
        }
    }

    func add(_ product: Product) async {
        await change { try await addFavorite(product) }
    }

    func remove(id: Product.ID) async {
        await change { try await removeFavorite(id: id) }
    }

    /// Ghi xong luôn đọc lại từ SwiftData, để màn hình chỉ hiện những gì đã thật sự được lưu.
    private func change(_ write: () async throws -> Void) async {
        do {
            try await write()
        } catch {
            isShowingSaveError = true
        }
        await load()
    }
}
