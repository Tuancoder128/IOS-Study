import SwiftUI

/// Một dòng sản phẩm, dùng chung cho danh sách sản phẩm và danh sách yêu thích.
struct ProductRow: View {
    let product: Product
    var isFavorite = false

    var body: some View {
        HStack(spacing: 12) {
            RemoteImage(url: product.thumbnailURL)
                .frame(width: 72, height: 72)
                .clipShape(.rect(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(product.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(product.brand ?? product.categoryName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                // Cỡ chữ lớn không đủ chỗ trên một hàng thì xếp dọc.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { facts }
                    VStack(alignment: .leading, spacing: 2) { facts }
                }
                .font(.subheadline)
            }
            Spacer(minLength: 0)
            if isFavorite {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.pink)
                    .accessibilityLabel("Favorite")
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var facts: some View {
        // Hiện giá gốc vì API sắp xếp theo giá này; giá sau khuyến mãi có ở màn hình chi tiết.
        Text(product.price, format: .productPrice)
            .fontWeight(.semibold)
            .lineLimit(1)
        if let discount = product.roundedDiscount {
            Text(-discount, format: .percent)
                .foregroundStyle(.red)
                .lineLimit(1)
        }
        RatingLabel(rating: product.rating)
    }
}

struct RatingLabel: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .foregroundStyle(.orange)
            Text(rating, format: .number.precision(.fractionLength(1)))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating")
        .accessibilityValue(Text(rating, format: .number.precision(.fractionLength(1))))
    }
}

extension Product {
    /// "mens-shirts" thành "Mens Shirts".
    var categoryName: String {
        category.replacingOccurrences(of: "-", with: " ").capitalized
    }

    /// Phần trăm khuyến mãi làm tròn; nil khi làm tròn về 0, vì có sản phẩm chỉ giảm 0,04%.
    var roundedDiscount: Int? {
        let percent = Int(discountPercentage.rounded())
        return percent > 0 ? percent : nil
    }
}

extension FormatStyle where Self == FloatingPointFormatStyle<Double>.Currency {
    /// DummyJSON tính giá bằng đô la Mỹ; cách viết theo ngôn ngữ của máy.
    static var productPrice: Self { Self(code: "USD") }
}
