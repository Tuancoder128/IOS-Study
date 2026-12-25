import Foundation
import SwiftData

/// Đọc, ghi mục yêu thích bằng SwiftData trong một actor riêng. Chỉ trả về struct của Domain, không để lộ đối tượng
/// `@Model` ra ngoài actor.
@ModelActor
actor SwiftDataFavoriteRepository: FavoriteRepository {
    func favorites() throws -> [FavoriteProduct] {
        try modelContext.fetch(FetchDescriptor<FavoriteEntity>()).map(\.favorite)
    }

    func add(_ favorite: FavoriteProduct) throws {
        modelContext.insert(FavoriteEntity(favorite))
        try save()
    }

    func remove(id: Product.ID) throws {
        let descriptor = FetchDescriptor(predicate: #Predicate<FavoriteEntity> { $0.productID == id })
        for entity in try modelContext.fetch(descriptor) {
            modelContext.delete(entity)
        }
        try save()
    }

    /// Ghi không được thì bỏ thay đổi đang chờ, để lần đọc sau vẫn đúng với dữ liệu trong máy.
    private func save() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
}
