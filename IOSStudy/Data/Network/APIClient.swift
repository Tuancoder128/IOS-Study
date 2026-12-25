import Foundation

/// Gọi REST API và giải mã JSON. Mọi lỗi mạng được đổi về `AppError` ngay tại đây.
struct APIClient: Sendable {
    let baseURL: URL
    let session: URLSession

    static let dummyJSON: APIClient = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 20
        return APIClient(
            baseURL: URL(string: "https://dummyjson.com")!,
            session: URLSession(configuration: configuration)
        )
    }()

    func get<Response: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> Response {
        let data = try await load(makeURL(path: path, query: query))
        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw AppError.invalidData
        }
    }

    private func makeURL(path: String, query: [URLQueryItem]) throws -> URL {
        guard var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false)
        else { throw AppError.unknown }
        if !query.isEmpty {
            components.queryItems = query
            // URLComponents để nguyên dấu "+", còn máy chủ đọc "+" thành dấu cách.
            components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        }
        guard let url = components.url else { throw AppError.unknown }
        return url
    }

    private func load(_ url: URL) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await send(url)
        } catch let error as URLError {
            throw error.asAppError
        }
        guard let status = (response as? HTTPURLResponse)?.statusCode else { throw AppError.unknown }
        switch status {
        case 200...299: return data
        case 404: throw AppError.notFound
        case 429: throw AppError.tooManyRequests
        default: throw AppError.server
        }
    }

    /// iOS cắt kết nối khi app bị treo ở nền, nên lúc quay lại, request đang chờ sẽ lỗi. Đây là GET, gọi lại không gây
    /// hại gì, nên tự thử thêm một lần trước khi báo lỗi.
    private func send(_ url: URL) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(from: url)
        } catch let error as URLError where error.code == .networkConnectionLost {
            return try await session.data(from: url)
        }
    }
}

private extension URLError {
    /// Việc bị huỷ (đổi từ khoá, rời màn hình) không phải lỗi, nên trả về `CancellationError` để nơi gọi bỏ qua.
    var asAppError: any Error {
        switch code {
        case .cancelled: CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .cannotFindHost: AppError.offline
        case .timedOut: AppError.timeout
        default: AppError.unknown
        }
    }
}
