import Foundation

/// Lấy sản phẩm từ https://dummyjson.com/docs/products.
struct RemoteProductRepository: ProductRepository {
    let client: APIClient

    func products(matching query: ProductQuery, skip: Int, limit: Int) async throws -> ProductPage {
        var items = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "skip", value: String(skip)),
            URLQueryItem(name: "select", value: ProductDTO.listFields)
        ]
        if let sortBy = query.sort.field.apiName {
            items.append(URLQueryItem(name: "sortBy", value: sortBy))
            items.append(URLQueryItem(name: "order", value: query.sort.direction.apiName))
        }
        var path = "products"
        if !query.text.isEmpty {
            path = "products/search"
            items.append(URLQueryItem(name: "q", value: query.text))
        }
        let list: ProductListDTO = try await client.get(path, query: items)
        return list.page
    }

    func productDetail(id: Product.ID) async throws -> ProductDetail {
        let dto: ProductDetailDTO = try await client.get("products/\(id)")
        return dto.detail
    }
}

private extension ProductSort.Field {
    var apiName: String? {
        switch self {
        case .standard: nil
        case .title: "title"
        case .price: "price"
        case .rating: "rating"
        }
    }
}

private extension ProductSort.Direction {
    var apiName: String {
        switch self {
        case .ascending: "asc"
        case .descending: "desc"
        }
    }
}
