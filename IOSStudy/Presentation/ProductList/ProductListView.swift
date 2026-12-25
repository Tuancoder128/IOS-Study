import SwiftUI

struct ProductListView: View {
    @State private var viewModel: ProductListViewModel
    @State private var isShowingSort = false
    @SceneStorage("productList.searchText") private var savedSearchText = ""

    init(viewModel: ProductListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollViewReader { proxy in
            // Luôn giữ List, trạng thái tải và lỗi phủ lên trên: đổi trạng thái không làm mất vị trí cuộn, không làm
            // `.task` chạy lại, và lúc lỗi vẫn kéo xuống để tải lại được.
            List {
                ForEach(viewModel.products) { product in
                    NavigationLink(value: ProductRoute(product)) {
                        ProductRow(product: product, isFavorite: viewModel.isFavorite(product))
                    }
                }
                if let nextPage = viewModel.nextPage {
                    nextPageRow(nextPage)
                }
            }
            .listStyle(.plain)
            .opacity(viewModel.isUpdating ? 0.4 : 1)
            .overlay { stateOverlay }
            .refreshable { await viewModel.refresh() }
            .onChange(of: viewModel.loadedQuery) { oldQuery, _ in
                // Kết quả của điều kiện mới thì xem từ đầu.
                if oldQuery != nil, let first = viewModel.products.first {
                    proxy.scrollTo(first.id, anchor: .top)
                }
            }
        }
        .navigationTitle("Products")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingSort = true
                } label: {
                    Label("Sort", systemImage: sortIcon)
                }
            }
        }
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search products"
        )
        // Mặc định iOS ẩn các nút trên thanh tiêu đề khi đang tìm; giữ lại để sắp xếp được cả kết quả tìm kiếm.
        .searchPresentationToolbarBehavior(.avoidHidingContent)
        .sheet(isPresented: $isShowingSort) {
            SortSheet(sort: viewModel.sort) { viewModel.apply($0) }
        }
        .alert("Couldn't Refresh", isPresented: $viewModel.isShowingRefreshError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The list below may be out of date.")
        }
        .onAppear { viewModel.searchText = savedSearchText }
        .onChange(of: viewModel.searchText) { savedSearchText = viewModel.searchText }
        .task(id: viewModel.query) { await viewModel.loadIfNeeded() }
        .onReturnFromBackground { await viewModel.refreshIfStale() }
    }

    @ViewBuilder private var stateOverlay: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case .failed(let error):
            ErrorStateView(error: error) { await viewModel.retry() }
        case .loaded where viewModel.isUpdating:
            ProgressView()
        case .loaded(let products) where products.isEmpty:
            ContentUnavailableView.search(text: viewModel.query.text)
        case .loaded:
            EmptyView()
        }
    }

    private func nextPageRow(_ page: ProductListViewModel.NextPage) -> some View {
        // ZStack chứ không phải Group: Group chuyển `.task` xuống từng nhánh, mỗi lần đổi nhánh lại tải thêm một lần.
        ZStack {
            if viewModel.nextPageError == nil {
                ProgressView()
            } else {
                Button("Couldn't load more. Tap to retry.") {
                    Task { await viewModel.loadNextPage(page) }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .listRowSeparator(.hidden)
        .task { await viewModel.loadNextPage(page) }
        // Mỗi trang là một dòng mới, nên dòng này chỉ tải khi người dùng thật sự cuộn tới cuối.
        .id(page)
    }

    /// Đang sắp xếp khác mặc định thì đổi biểu tượng, vì lựa chọn được nhớ qua các lần mở app.
    private var sortIcon: String {
        viewModel.sort.field == .standard ? "arrow.up.arrow.down" : "arrow.up.arrow.down.circle.fill"
    }
}
