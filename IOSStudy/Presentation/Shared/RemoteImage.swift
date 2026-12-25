import SwiftUI
import UIKit

/// Tải ảnh và nhớ trong bộ nhớ. Không dùng AsyncImage vì máy chủ ảnh cấm lưu cache (`Cache-Control: no-store`): với
/// AsyncImage, mỗi lần cuộn qua lại là một lần tải lại từ đầu.
@MainActor
final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()

    private init() {
        cache.totalCostLimit = 100 * 1024 * 1024
    }

    func cachedImage(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    func image(for url: URL) async throws -> UIImage {
        if let image = cachedImage(for: url) { return image }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let image = await UIImage(data: data)?.byPreparingForDisplay()
        else { throw URLError(.cannotDecodeContentData) }
        let bytes = image.size.width * image.scale * image.size.height * image.scale * 4
        cache.setObject(image, forKey: url as NSURL, cost: Int(bytes))
        return image
    }
}

/// Ảnh sản phẩm trên mạng, nằm gọn trong khung.
struct RemoteImage: View {
    let url: URL?

    @State private var image: UIImage?
    @State private var isFailed = false

    var body: some View {
        ZStack {
            // Ảnh có nền trong suốt nên luôn đặt trên nền sáng, để món hàng màu đen không bị chìm trong dark mode.
            Color(white: 0.95)
            if let image = image ?? cachedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else if isFailed {
                Image(systemName: "photo")
                    .foregroundStyle(.gray)
            } else {
                ProgressView()
                    .tint(.gray)
            }
        }
        .accessibilityHidden(true)
        .onChange(of: url) { image = nil }
        .task(id: url) { await load() }
    }

    /// Ảnh đã tải trước đó thì hiện ngay, không nháy vòng quay.
    private var cachedImage: UIImage? {
        url.flatMap { ImageLoader.shared.cachedImage(for: $0) }
    }

    private func load() async {
        guard image == nil else { return }
        guard let url else {
            isFailed = true
            return
        }
        isFailed = false
        do {
            image = try await ImageLoader.shared.image(for: url)
        } catch {
            // Dòng cuộn khỏi màn hình thì việc tải bị huỷ, không phải lỗi; lúc hiện lại sẽ tải tiếp.
            isFailed = !Task.isCancelled
        }
    }
}
