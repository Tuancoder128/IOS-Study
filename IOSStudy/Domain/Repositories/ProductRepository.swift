/// Nơi lấy sản phẩm. Domain chỉ nêu cần gì; tầng Data quyết định lấy từ đâu.
protocol ProductRepository: Sendable {
    func products(matching query: ProductQuery, skip: Int, limit: Int) async throws -> ProductPage
    func productDetail(id: Product.ID) async throws -> ProductDetail
}
