/// Lấy một trang sản phẩm theo từ khoá và cách sắp xếp.
struct FetchProductsUseCase: Sendable {
    static let pageSize = 20

    let repository: any ProductRepository

    func callAsFunction(_ query: ProductQuery, skip: Int = 0, limit: Int = pageSize) async throws -> ProductPage {
        try await repository.products(matching: query, skip: skip, limit: limit)
    }
}

/// Lấy thông tin đầy đủ của một sản phẩm.
struct FetchProductDetailUseCase: Sendable {
    let repository: any ProductRepository

    func callAsFunction(id: Product.ID) async throws -> ProductDetail {
        try await repository.productDetail(id: id)
    }
}
