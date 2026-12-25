/// Lỗi mà giao diện cần phân biệt. Không nhắc tới URLSession hay SwiftData để tầng trên không phụ thuộc chúng.
enum AppError: Error {
    case offline
    case timeout
    case notFound
    case tooManyRequests
    case server
    case invalidData
    case unknown

    init(_ error: any Error) {
        self = error as? AppError ?? .unknown
    }
}
