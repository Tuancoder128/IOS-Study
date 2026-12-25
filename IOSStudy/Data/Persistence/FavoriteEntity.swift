import Foundation
import SwiftData

/// Một dòng trong bảng yêu thích của SwiftData. Lưu bản sao thông tin tóm tắt để tab Yêu thích xem được khi mất mạng.
@Model
final class FavoriteEntity {
    @Attribute(.unique) var productID: Int
    var title: String
    var brand: String?
    var category: String
    var price: Double
    var discountPercentage: Double
    var rating: Double
    var thumbnail: String?
    var addedAt: Date

    init(_ favorite: FavoriteProduct) {
        let product = favorite.product
        productID = product.id
        title = product.title
        brand = product.brand
        category = product.category
        price = product.price
        discountPercentage = product.discountPercentage
        rating = product.rating
        thumbnail = product.thumbnailURL?.absoluteString
        addedAt = favorite.addedAt
    }

    var favorite: FavoriteProduct {
        FavoriteProduct(
            product: Product(
                id: productID,
                title: title,
                brand: brand,
                category: category,
                price: price,
                discountPercentage: discountPercentage,
                rating: rating,
                thumbnailURL: thumbnail.flatMap(URL.init(string:))
            ),
            addedAt: addedAt
        )
    }
}
