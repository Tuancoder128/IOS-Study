# IOS Study

App iOS (SwiftUI) xem sản phẩm từ [DummyJSON](https://dummyjson.com/docs/products): tìm kiếm, sắp xếp, xem chi tiết và
lưu sản phẩm yêu thích vào máy.

## Chạy thử

Cần Xcode 16 trở lên, máy ảo hoặc iPhone chạy iOS 17.1 trở lên. Không dùng thư viện ngoài.

1. Mở `IOSStudy.xcodeproj`.
2. Chọn máy ảo rồi bấm Run. Chạy trên iPhone thật thì vào target `IOSStudy` → Signing & Capabilities và chọn Team.

## Yêu cầu của đề và chỗ làm

| Yêu cầu | Cách làm | File |
| --- | --- | --- |
| Tab chuyển giữa danh sách và yêu thích | `TabView`, mỗi tab một `NavigationStack` | `App/RootView.swift` |
| Danh sách từ REST API, tìm kiếm, sắp xếp | `/products`, `/products/search` với `sortBy`, `order`; cuộn tới cuối thì tải trang tiếp | `Presentation/ProductList` |
| Chi tiết từ REST API | `/products/{id}` | `Presentation/ProductDetail` |
| Thêm, bỏ yêu thích, lưu bằng SwiftData | Nút trái tim ở màn hình chi tiết | `Data/Persistence/SwiftDataFavoriteRepository.swift` |
| Đồng bộ yêu thích giữa các màn hình | Mọi màn hình đọc chung một `FavoritesStore` | `Presentation/Shared/FavoritesStore.swift` |
| Nhớ cách sắp xếp | `UserDefaults` | `Data/Persistence/UserDefaultsSortPreferenceRepository.swift` |
| `confirmationDialog`, `sheet`, `alert` | Hỏi lại trước khi bỏ yêu thích; bảng chọn sắp xếp; báo lỗi làm mới và lỗi lưu | `View+Interactions.swift`, `SortSheet.swift` |
| Clean Architecture, MVVM, `@Observable`, async/await | Xem phần dưới | |

## Kiến trúc

```
Presentation  View → ViewModel (@Observable)
                        │
Domain        UseCase → protocol Repository, Entity
                        ▲
Data          APIClient + DTO, SwiftData, UserDefaults
```

- **Domain** không biết gì về SwiftUI, URLSession hay SwiftData.
- **Data** hiện thực các protocol của Domain và đổi mọi lỗi mạng về `AppError`.
- **Presentation** thể hiện dữ liệu qua `ViewState`: `loading`, `loaded`, `failed`.
- `App/AppContainer.swift` là nơi duy nhất ghép ba tầng lại với nhau.

## Giữ trạng thái khi ngữ cảnh thay đổi

| Tình huống | Cách xử lý | Cách thử trên máy ảo |
| --- | --- | --- |
| Xoay máy | View model nằm trong `@State`; màn hình chi tiết đổi cách xếp bằng `AnyLayout` nên vẫn ở đúng tấm ảnh đang xem | `⌘ ←`, `⌘ →` |
| Dark mode | Dùng màu hệ thống; ảnh sản phẩm luôn đặt trên nền sáng vì ảnh có nền trong suốt | `⌘ ⇧ A` |
| Đổi ngôn ngữ (Anh, Việt) | iOS khởi động lại app; tab, màn hình đang mở và từ khoá được dựng lại từ `@SceneStorage` | Thêm tiếng Việt ở Settings → General → Language & Region, rồi chọn ở Settings → Apps → IOS Study → Language |
| Ra nền rồi quay lại | Lần trước lỗi thì tự tải lại; dữ liệu cũ hơn 5 phút thì tải mới mà không mất vị trí cuộn | `⌘ ⇧ H` rồi mở lại app |
| Mất mạng | Báo lỗi kèm nút thử lại; tab Yêu thích vẫn xem được vì đọc từ máy, riêng ảnh cần có mạng | Tắt Wi-Fi của máy Mac |
