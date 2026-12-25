import Foundation
import Observation

@MainActor
@Observable
final class ProductListViewModel {
    /// Trang kế tiếp của danh sách đang hiện.
    struct NextPage: Hashable {
        let query: ProductQuery
        let skip: Int
    }

    var searchText = ""
    private(set) var sort: ProductSort
    private(set) var state: ViewState<[Product]> = .loading
    private(set) var nextPageError: AppError?
    /// Kéo để làm mới không được; danh sách cũ vẫn còn trên màn hình.
    var isShowingRefreshError = false

    /// Điều kiện của danh sách đang hiện; nil khi chưa có danh sách.
    private(set) var loadedQuery: ProductQuery?
    private var total = 0
    @ObservationIgnored private var requestedQuery: ProductQuery?
    @ObservationIgnored private var loadedAt: Date?

    private let fetchProducts: FetchProductsUseCase
    private let sortPreference: any SortPreferenceRepository
    private let favorites: FavoritesStore

    init(
        fetchProducts: FetchProductsUseCase,
        sortPreference: any SortPreferenceRepository,
        favorites: FavoritesStore
    ) {
        self.fetchProducts = fetchProducts
        self.sortPreference = sortPreference
        self.favorites = favorites
        sort = sortPreference.load()
    }

    /// Điều kiện người dùng đang chọn.
    var query: ProductQuery { ProductQuery(text: searchText, sort: sort) }

    var products: [Product] { state.value ?? [] }

    /// Vừa đổi từ khoá hay cách sắp xếp, danh sách trên màn hình vẫn là của điều kiện cũ.
    var isUpdating: Bool { state.value != nil && loadedQuery != query }

    var nextPage: NextPage? {
        guard let loadedQuery, products.count < total else { return nil }
        return NextPage(query: loadedQuery, skip: products.count)
    }

    func isFavorite(_ product: Product) -> Bool {
        favorites.contains(product.id)
    }

    func apply(_ sort: ProductSort) {
        self.sort = sort
        sortPreference.save(sort)
    }

    /// Chạy khi màn hình hiện ra và mỗi khi `query` đổi. Quay lại từ màn hình khác thì danh sách còn nguyên, không tải
    /// lại.
    func loadIfNeeded() async {
        let query = query
        guard query != loadedQuery else { return }
        if let requestedQuery, requestedQuery.text != query.text {
            // Đang gõ tìm kiếm: chờ ngừng gõ rồi mới gọi API. Gõ tiếp thì việc này bị huỷ.
            do { try await Task.sleep(for: .milliseconds(400)) } catch { return }
        }
        await load()
    }

    func retry() async {
        await load()
    }

    func refresh() async {
        if await load() != nil, state.value != nil {
            isShowingRefreshError = true
        }
    }

    /// App quay lại từ nền: thử lại nếu lần trước lỗi, tải mới nếu dữ liệu đã cũ.
    func refreshIfStale() async {
        switch state {
        case .loading:
            return
        case .failed:
            await load()
        case .loaded(let products):
            guard loadedQuery == query, let loadedAt, loadedAt.isStale else { return }
            // Xin đúng số dòng đang có để danh sách không ngắn lại và giữ nguyên vị trí cuộn.
            await load(limit: max(products.count, FetchProductsUseCase.pageSize))
        }
    }

    func loadNextPage(_ page: NextPage) async {
        nextPageError = nil
        do {
            let result = try await fetchProducts(page.query, skip: page.skip)
            guard page == nextPage, !Task.isCancelled else { return }
            let shownIDs = Set(products.map(\.id))
            let newProducts = result.products.filter { !shownIDs.contains($0.id) }
            state = .loaded(products + newProducts)
            // Không có thêm gì mới thì coi như đã hết, tránh hỏi mãi cùng một trang.
            total = newProducts.isEmpty ? products.count : result.total
        } catch {
            guard page == nextPage, !Task.isCancelled else { return }
            nextPageError = AppError(error)
        }
    }

    /// Tải lại từ đầu danh sách. Trả về lỗi, nếu có, để nơi gọi quyết định có báo thêm không.
    @discardableResult
    private func load(limit: Int = FetchProductsUseCase.pageSize) async -> AppError? {
        let query = query
        requestedQuery = query
        if state.value == nil { state = .loading }
        do {
            let page = try await fetchProducts(query, limit: limit)
            guard query == self.query, !Task.isCancelled else { return nil }
            state = .loaded(page.products)
            total = page.total
            loadedQuery = query
            loadedAt = .now
            nextPageError = nil
            return nil
        } catch {
            // Bị huỷ hoặc điều kiện đã đổi trong lúc chờ: lần tải mới hơn sẽ lo phần hiển thị.
            guard query == self.query, !Task.isCancelled else { return nil }
            let error = AppError(error)
            if loadedQuery != query {
                // Danh sách đang hiện là của điều kiện khác, giữ lại sẽ gây hiểu nhầm.
                state = .failed(error)
                loadedQuery = nil
            }
            return error
        }
    }
}
