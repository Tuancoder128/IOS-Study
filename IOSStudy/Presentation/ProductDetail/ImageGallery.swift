import SwiftUI

/// Dãy ảnh vuốt ngang từng tấm. `scrollPosition` giữ đúng tấm đang xem khi xoay máy.
struct ImageGallery: View {
    let urls: [URL]

    @State private var currentURL: URL?

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(urls, id: \.self) { url in
                    RemoteImage(url: url)
                        .containerRelativeFrame([.horizontal, .vertical])
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $currentURL)
        .scrollIndicators(.hidden)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 480)
        .clipShape(.rect(cornerRadius: 16))
        .overlay(alignment: .bottom) {
            if urls.count > 1 { pageDots }
        }
        .frame(maxWidth: .infinity)
    }

    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(urls, id: \.self) { url in
                Circle()
                    // Ảnh luôn nằm trên nền sáng nên chấm luôn màu đen, cả khi dark mode.
                    .fill(.black.opacity(url == (currentURL ?? urls.first) ? 0.7 : 0.2))
                    .frame(width: 7, height: 7)
            }
        }
        .padding(12)
        .accessibilityHidden(true)
    }
}
