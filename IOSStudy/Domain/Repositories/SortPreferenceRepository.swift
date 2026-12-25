/// Nơi nhớ cách sắp xếp người dùng đã chọn.
protocol SortPreferenceRepository {
    func load() -> ProductSort
    func save(_ sort: ProductSort)
}
