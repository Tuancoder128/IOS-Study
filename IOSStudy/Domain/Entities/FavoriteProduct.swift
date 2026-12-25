import Foundation

/// Sản phẩm đã đánh dấu yêu thích, kèm thời điểm thêm để xếp cái mới lên đầu.
struct FavoriteProduct: Identifiable, Hashable, Sendable {
    let product: Product
    let addedAt: Date

    var id: Product.ID { product.id }
}
