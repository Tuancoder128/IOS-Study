import SwiftUI

struct ProductDetailView: View {
    @State private var viewModel: ProductDetailViewModel
    @State private var isConfirmingRemoval = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    init(viewModel: ProductDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        // ZStack đứng yên khi đổi trạng thái. Nếu gắn `.task` thẳng vào switch thì mỗi lần đổi nhánh nó lại chạy, và
        // lúc mất mạng sẽ thành vòng lặp tải, lỗi, tải.
        ZStack {
            switch viewModel.state {
            case .loading:
                ProgressView()
            case .failed(let error):
                ErrorStateView(error: error) { await viewModel.load() }
            case .loaded(let detail):
                content(detail)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(viewModel.productTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { favoriteButton }
        }
        .task { await viewModel.loadIfNeeded() }
        .onReturnFromBackground { await viewModel.refreshIfStale() }
    }

    private var favoriteButton: some View {
        Button {
            if viewModel.isFavorite {
                isConfirmingRemoval = true
            } else {
                Task { await viewModel.addToFavorites() }
            }
        } label: {
            Label(
                viewModel.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                systemImage: viewModel.isFavorite ? "heart.fill" : "heart"
            )
        }
        .tint(.pink)
        .disabled(!viewModel.canChangeFavorite)
        .removeFavoriteConfirmation(productTitle: viewModel.productTitle, isPresented: $isConfirmingRemoval) {
            await viewModel.removeFromFavorites()
        }
    }

    private func content(_ detail: ProductDetail) -> some View {
        // Màn hình rộng hoặc cầm ngang thì ảnh và thông tin nằm cạnh nhau. AnyLayout giữ nguyên các view con khi đổi
        // kiểu xếp, nên xoay máy không làm mất tấm ảnh đang xem.
        let isWide = horizontalSizeClass == .regular || verticalSizeClass == .compact
        let layout = isWide
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 24))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 20))
        return ScrollView {
            layout {
                ImageGallery(urls: detail.imageURLs)
                VStack(alignment: .leading, spacing: 24) {
                    ProductSummary(detail: detail)
                    DetailSection("Description") {
                        Text(detail.description)
                    }
                    DetailSection("Information") {
                        LabeledContent("Category", value: detail.product.categoryName)
                        // Xcode 16 coi tiêu đề của LabeledContent(_:value:format:) là chuỗi thường nên không dịch.
                        LabeledContent("Quantity in Stock", value: detail.stock.formatted())
                        LabeledContent("Shipping", value: detail.shipping)
                        LabeledContent("Warranty", value: detail.warranty)
                        LabeledContent("Returns", value: detail.returnPolicy)
                    }
                    if !detail.reviews.isEmpty {
                        DetailSection("Reviews") {
                            ForEach(Array(detail.reviews.enumerated()), id: \.offset) { _, review in
                                ReviewRow(review: review)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
    }
}

/// Tên, giá, điểm đánh giá và tình trạng hàng.
private struct ProductSummary: View {
    let detail: ProductDetail

    var body: some View {
        let product = detail.product
        VStack(alignment: .leading, spacing: 8) {
            if let brand = product.brand {
                Text(brand)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text(product.title)
                .font(.title2.bold())
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(product.discountedPrice, format: .productPrice)
                    .font(.title.bold())
                if product.discountPercentage > 0 {
                    Text(product.price, format: .productPrice)
                        .strikethrough()
                        .foregroundStyle(.secondary)
                }
                if let discount = product.roundedDiscount {
                    Text(-discount, format: .percent)
                        .fontWeight(.semibold)
                        .foregroundStyle(.red)
                }
            }
            HStack(spacing: 12) {
                RatingLabel(rating: product.rating)
                if let availability = detail.availability {
                    Text(availability.title)
                        .foregroundStyle(availability.color)
                }
            }
            .font(.subheadline)
        }
    }
}

private struct DetailSection<Content: View>: View {
    private let title: LocalizedStringKey
    private let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}

private struct ReviewRow: View {
    let review: ProductReview

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(review.reviewerName)
                    .fontWeight(.medium)
                Spacer()
                RatingLabel(rating: Double(review.rating))
            }
            Text(review.comment)
            if let date = review.date {
                Text(date, format: .dateTime.day().month().year())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemBackground), in: .rect(cornerRadius: 12))
    }
}

private extension ProductAvailability {
    var title: LocalizedStringKey {
        switch self {
        case .inStock: "In Stock"
        case .lowStock: "Low Stock"
        case .outOfStock: "Out of Stock"
        }
    }

    var color: Color {
        switch self {
        case .inStock: .green
        case .lowStock: .orange
        case .outOfStock: .red
        }
    }
}
