import SwiftUI

/// Cả màn hình báo lỗi, kèm nút thử lại.
struct ErrorStateView: View {
    let error: AppError
    let retry: () async -> Void

    var body: some View {
        ContentUnavailableView {
            Label(error.title, systemImage: error.systemImage)
        } description: {
            Text(error.message)
        } actions: {
            Button("Try Again") {
                Task { await retry() }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
