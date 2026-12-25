import Foundation

/// Cách sắp xếp danh sách sản phẩm.
struct ProductSort: Hashable, Sendable {
    enum Field: String, CaseIterable, Sendable {
        /// Thứ tự gốc của máy chủ, không phân biệt tăng hay giảm.
        case standard
        case title
        case price
        case rating
    }

    enum Direction: String, CaseIterable, Sendable {
        case ascending
        case descending
    }

    var field: Field = .standard
    var direction: Direction = .ascending
}

/// Điều kiện của danh sách. Hai điều kiện bằng nhau thì cho cùng kết quả, không cần gọi lại API.
struct ProductQuery: Hashable, Sendable {
    let text: String
    let sort: ProductSort

    init(text: String, sort: ProductSort) {
        self.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        self.sort = sort
    }
}
