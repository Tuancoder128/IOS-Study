import Foundation

/// Nhớ cách sắp xếp trong UserDefaults, lần mở app sau vẫn giữ nguyên.
struct UserDefaultsSortPreferenceRepository: SortPreferenceRepository {
    private static let fieldKey = "productSort.field"
    private static let directionKey = "productSort.direction"

    let defaults: UserDefaults

    func load() -> ProductSort {
        let standard = ProductSort()
        return ProductSort(
            field: defaults.string(forKey: Self.fieldKey)
                .flatMap(ProductSort.Field.init(rawValue:)) ?? standard.field,
            direction: defaults.string(forKey: Self.directionKey)
                .flatMap(ProductSort.Direction.init(rawValue:)) ?? standard.direction
        )
    }

    func save(_ sort: ProductSort) {
        defaults.set(sort.field.rawValue, forKey: Self.fieldKey)
        defaults.set(sort.direction.rawValue, forKey: Self.directionKey)
    }
}
