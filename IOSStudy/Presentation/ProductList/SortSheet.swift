import SwiftUI

/// Bảng chọn cách sắp xếp. Chỉ áp dụng khi bấm Apply, nên chọn thử không gọi API nhiều lần.
struct SortSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var sort: ProductSort
    private let onApply: (ProductSort) -> Void

    init(sort: ProductSort, onApply: @escaping (ProductSort) -> Void) {
        _sort = State(initialValue: sort)
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Sort By", selection: $sort.field) {
                    ForEach(ProductSort.Field.allCases, id: \.self) { field in
                        Text(field.label).tag(field)
                    }
                }
                .pickerStyle(.inline)
                if sort.field != .standard {
                    Picker("Order", selection: $sort.direction) {
                        ForEach(ProductSort.Direction.allCases, id: \.self) { direction in
                            Text(direction.label).tag(direction)
                        }
                    }
                    .pickerStyle(.inline)
                }
            }
            .navigationTitle("Sort Products")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply(sort)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

private extension ProductSort.Field {
    var label: LocalizedStringKey {
        switch self {
        case .standard: "Default"
        case .title: "Name"
        case .price: "Price"
        case .rating: "Rating"
        }
    }
}

private extension ProductSort.Direction {
    var label: LocalizedStringKey {
        switch self {
        case .ascending: "Ascending"
        case .descending: "Descending"
        }
    }
}
