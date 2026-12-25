import Foundation

/// Sản phẩm đúng như JSON của DummyJSON.
struct ProductDTO: Decodable {
    /// Các trường xin máy chủ trả về cho danh sách, bỏ phần chỉ màn hình chi tiết mới dùng.
    static let listFields = "id,title,brand,category,price,discountPercentage,rating,thumbnail"

    let id: Int
    let title: String
    let brand: String?
    let category: String
    let price: Double
    let discountPercentage: Double
    let rating: Double
    let thumbnail: String

    var product: Product {
        Product(
            id: id,
            title: title,
            brand: brand,
            category: category,
            price: price,
            discountPercentage: discountPercentage,
            rating: rating,
            thumbnailURL: URL(string: thumbnail)
        )
    }
}

struct ProductListDTO: Decodable {
    let products: [ProductDTO]
    let total: Int

    var page: ProductPage {
        ProductPage(products: products.map(\.product), total: total)
    }
}

struct ProductDetailDTO: Decodable {
    struct Review: Decodable {
        let rating: Int
        let comment: String
        let date: String
        let reviewerName: String
    }

    let product: ProductDTO
    let description: String
    let images: [String]
    let stock: Int
    let availabilityStatus: String
    let shippingInformation: String
    let warrantyInformation: String
    let returnPolicy: String
    let reviews: [Review]

    private enum CodingKeys: String, CodingKey {
        case description, images, stock, availabilityStatus, shippingInformation, warrantyInformation, returnPolicy,
             reviews
    }

    init(from decoder: any Decoder) throws {
        // Các trường chung với danh sách nằm cùng cấp trong JSON nên đọc lại từ chính decoder này.
        product = try ProductDTO(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        description = try container.decode(String.self, forKey: .description)
        images = try container.decode([String].self, forKey: .images)
        stock = try container.decode(Int.self, forKey: .stock)
        availabilityStatus = try container.decode(String.self, forKey: .availabilityStatus)
        shippingInformation = try container.decode(String.self, forKey: .shippingInformation)
        warrantyInformation = try container.decode(String.self, forKey: .warrantyInformation)
        returnPolicy = try container.decode(String.self, forKey: .returnPolicy)
        reviews = try container.decode([Review].self, forKey: .reviews)
    }

    var detail: ProductDetail {
        ProductDetail(
            product: product.product,
            description: description,
            imageURLs: images.compactMap(URL.init(string:)),
            stock: stock,
            availability: availability,
            shipping: shippingInformation,
            warranty: warrantyInformation,
            returnPolicy: returnPolicy,
            reviews: reviews.map(\.review)
        )
    }

    private var availability: ProductAvailability? {
        switch availabilityStatus {
        case "In Stock": .inStock
        case "Low Stock": .lowStock
        case "Out of Stock": .outOfStock
        default: nil
        }
    }
}

private extension ProductDetailDTO.Review {
    var review: ProductReview {
        ProductReview(
            reviewerName: reviewerName,
            rating: rating,
            comment: comment,
            // Ngày của API có phần nghìn giây, kiểu `.iso8601` của JSONDecoder không đọc được.
            date: try? Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(date)
        )
    }
}
