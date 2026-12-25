import SwiftUI

extension View {
    /// Hỏi lại trước khi bỏ yêu thích. Gắn vào chính nút hay dòng được bấm, vì trên iPad và từ iOS 26 hộp thoại hiện
    /// ngay cạnh view này.
    func removeFavoriteConfirmation(
        productTitle: String,
        isPresented: Binding<Bool>,
        onConfirm: @escaping () async -> Void
    ) -> some View {
        confirmationDialog("Remove from Favorites?", isPresented: isPresented, titleVisibility: .visible) {
            Button("Remove", role: .destructive) {
                Task { await onConfirm() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("“\(productTitle)” will be removed from your favorites.")
        }
    }

    /// Chạy khi app thật sự quay lại từ nền, không tính lúc chỉ kéo Trung tâm thông báo hay mở trình chuyển app.
    func onReturnFromBackground(perform action: @escaping () async -> Void) -> some View {
        modifier(ReturnFromBackgroundModifier(action: action))
    }
}

private struct ReturnFromBackgroundModifier: ViewModifier {
    let action: () async -> Void

    @Environment(\.scenePhase) private var scenePhase
    @State private var wasInBackground = false

    func body(content: Content) -> some View {
        content.onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                wasInBackground = true
            case .active where wasInBackground:
                wasInBackground = false
                Task { await action() }
            default:
                break
            }
        }
    }
}
