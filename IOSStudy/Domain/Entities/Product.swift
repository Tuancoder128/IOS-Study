import Foundation

/// Thông tin tóm tắt của sản phẩm: đủ để vẽ một dòng trong danh sách và để lưu vào mục yêu thích.
struct Product: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    /// Nhiều sản phẩm (thực phẩm, đồ bếp…) không có thương hiệu.
    let brand: String?
    let category: String
    /// Giá trước khuyến mãi. API sắp xếp theo giá này.
    let price: Double
    let discountPercentage: Double
    let rating: Double
    let thumbnailURL: URL?

    var discountedPrice: Double {
        price * (1 - discountPercentage / 100)
    }
}

/// Một trang kết quả của danh sách sản phẩm.
struct ProductPage: Sendable {
    let products: [Product]
    /// Tổng số sản phẩm khớp điều kiện ở máy chủ, để biết còn trang sau hay không.
    let total: Int
}
