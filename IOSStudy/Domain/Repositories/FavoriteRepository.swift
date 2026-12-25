/// Nơi lưu sản phẩm yêu thích trong máy.
protocol FavoriteRepository: Sendable {
    func favorites() async throws -> [FavoriteProduct]
    func add(_ favorite: FavoriteProduct) async throws
    func remove(id: Product.ID) async throws
}
