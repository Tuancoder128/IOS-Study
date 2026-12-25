import Foundation

/// Thông tin đầy đủ của sản phẩm, chỉ có khi mở màn hình chi tiết.
struct ProductDetail: Sendable {
    let product: Product
    let description: String
    let imageURLs: [URL]
    let stock: Int
    let availability: ProductAvailability?
    let shipping: String
    let warranty: String
    let returnPolicy: String
    let reviews: [ProductReview]
}

enum ProductAvailability: Sendable {
    case inStock
    case lowStock
    case outOfStock
}

struct ProductReview: Sendable {
    let reviewerName: String
    let rating: Int
    let comment: String
    let date: Date?
}
