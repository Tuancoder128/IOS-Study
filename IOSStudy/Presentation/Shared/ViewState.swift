import Foundation

/// Trạng thái dữ liệu mà màn hình phải thể hiện.
enum ViewState<Value> {
    case loading
    case loaded(Value)
    case failed(AppError)

    var value: Value? {
        if case .loaded(let value) = self { value } else { nil }
    }
}

extension Date {
    /// Dữ liệu tải từ lúc này đã quá 5 phút, nên tải lại khi app quay lại từ nền.
    var isStale: Bool { timeIntervalSinceNow < -5 * 60 }
}
