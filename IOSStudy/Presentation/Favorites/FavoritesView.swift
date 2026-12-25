import SwiftUI

struct FavoritesView: View {
    @State private var viewModel: FavoritesViewModel

    init(viewModel: FavoritesViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        List(viewModel.products) { favorite in
            FavoriteRow(favorite: favorite) { await viewModel.remove(favorite) }
        }
        .listStyle(.plain)
        .animation(.default, value: viewModel.products)
        .overlay { stateOverlay }
        .navigationTitle("Favorites")
    }

    @ViewBuilder private var stateOverlay: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .failed(let error):
            ErrorStateView(error: error) { await viewModel.retry() }
        case .loaded(let favorites) where favorites.isEmpty:
            ContentUnavailableView(
                "No Favorites Yet",
                systemImage: "heart",
                description: Text("Open a product and tap the heart to save it here.")
            )
        case .loaded:
            EmptyView()
        }
    }
}

private struct FavoriteRow: View {
    let favorite: FavoriteProduct
    let onRemove: () async -> Void

    @State private var isConfirmingRemoval = false

    var body: some View {
        NavigationLink(value: ProductRoute(favorite.product)) {
            ProductRow(product: favorite.product)
        }
        .swipeActions {
            // Không dùng `role: .destructive`: List sẽ cho dòng biến mất ngay, trước khi người dùng xác nhận.
            Button {
                isConfirmingRemoval = true
            } label: {
                Label("Remove", systemImage: "heart.slash")
            }
            .tint(.red)
        }
        .removeFavoriteConfirmation(
            productTitle: favorite.product.title,
            isPresented: $isConfirmingRemoval,
            onConfirm: onRemove
        )
    }
}
