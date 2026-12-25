enum AppTab: String, Codable {
    case products
    case favorites
}

/// Màn hình chi tiết của một sản phẩm, mở được từ cả hai tab. Mang theo tên sản phẩm để có tiêu đề ngay, kể cả khi chưa
/// tải xong hoặc mất mạng.
struct ProductRoute: Hashable, Codable {
    let id: Product.ID
    let title: String

    init(_ product: Product) {
        id = product.id
        title = product.title
    }
}

/// Tab đang chọn và các màn hình đang mở ở mỗi tab. Lưu lại được để dựng lại đúng chỗ khi iOS tắt app ở nền, hoặc khởi
/// động lại app vì người dùng đổi ngôn ngữ.
struct NavigationState: Equatable, Codable {
    var tab: AppTab = .products
    var productPath: [ProductRoute] = []
    var favoritePath: [ProductRoute] = []
}
