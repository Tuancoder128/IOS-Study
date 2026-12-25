import Foundation

/// Lấy các sản phẩm yêu thích, cái mới thêm lên đầu.
struct GetFavoritesUseCase: Sendable {
    let repository: any FavoriteRepository

    func callAsFunction() async throws -> [FavoriteProduct] {
        try await repository.favorites().sorted { $0.addedAt > $1.addedAt }
    }
}

/// Thêm sản phẩm vào mục yêu thích, ghi lại thời điểm thêm.
struct AddFavoriteUseCase: Sendable {
    let repository: any FavoriteRepository

    func callAsFunction(_ product: Product, now: Date = .now) async throws {
        try await repository.add(FavoriteProduct(product: product, addedAt: now))
    }
}

/// Bỏ sản phẩm khỏi mục yêu thích.
struct RemoveFavoriteUseCase: Sendable {
    let repository: any FavoriteRepository

    func callAsFunction(id: Product.ID) async throws {
        try await repository.remove(id: id)
    }
}
