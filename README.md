# health_app — Ứng dụng quản lý sức khỏe

Đồ án lập trình đa nền tảng. Dart/Flutter + SQLite, làm theo đúng khuôn project mẫu Trek Bikes
(không thêm package, không dùng kỹ thuật ngoài bài thực hành).

## Chạy thử
```
flutter pub get
flutter test
flutter run -d windows     # hoặc thiết bị khác
```
- Tài khoản admin có sẵn: `admin@health.app` / `admin123`.
- Database: `healthApp4.db`. Muốn tạo lại dữ liệu mẫu: xóa file này (app tự đăng xuất nếu còn phiên cũ).

## Chức năng
| Nhóm | Chức năng |
|---|---|
| Tài khoản | Đăng ký (có năm sinh), đăng nhập, đăng xuất, trang tài khoản, phân quyền member/admin |
| Hồ sơ người thân | Một tài khoản quản lý sức khỏe nhiều người: thêm, sửa, xóa, đổi hồ sơ đang xem |
| Thư viện bài tập | Trang chủ lọc theo nhóm (FilterChip), lưới bài tập, trang chi tiết, bài tập cùng nhóm |
| Kế hoạch hôm nay | Thêm bài, tăng/giảm số phút, xóa, "Ghi nhật ký" |
| Lịch tập | Lên lịch ngày giờ (lặp 7 ngày), hoàn thành (tự ghi nhật ký), bỏ qua, xóa |
| Nhắc nhở | Khung nhắc nhở ở trang chủ |
| Nhật ký tập luyện | Xem lịch sử, xóa; tự tính calo |
| Chỉ số cơ thể | Nhập cân nặng + chiều cao, tự tính BMI và phân loại |
| Mục tiêu | Cân nặng mục tiêu, thanh tiến độ |
| Thống kê | BMI, tiến độ, bảng 7 ngày (số buổi, phút, calo) |
| Quản trị | Thành viên, vai trò, quản lý thư viện bài tập, tổng quan sức khỏe mọi hồ sơ |

Nhắc nhở hiện ở trang chủ khi mở app hoặc quay về: buổi tập đến giờ / sắp tới / quá hạn, hôm nay chưa tập (sau 15:00),
chưa có hoặc lâu chưa cập nhật chỉ số (từ 7 ngày). Không dùng thông báo hệ thống vì phải thêm package ngoài chương trình học.

## Đối chiếu với project mẫu (Trek Bikes)
| Mẫu | Bản này | Ghi chú |
|---|---|---|
| `category` | `category` | Cardio / Sức mạnh / Linh hoạt |
| `bike` | `activityType` | Cột equipment, benefit, note cho phép NULL, hiện bằng `if (x != null)` |
| `home_page` (FilterChip + GridView) | `home_page` | Thêm khung hồ sơ đang xem và nhắc nhở |
| `details_page` (arguments, Table, liên quan) | `details_page` | Giữ nguyên cách làm |
| `cart` + `cart_page` | `plan` + `plan_page` | `minutes` đóng vai trò `quantity`, nút +/- 5 phút |
| Checkout tạo `invoice` | `_onCheckout` tạo `activityLog` | Ghi xong thì xóa plan |
| `status` + `invoice` | `status` + `schedule` | `statusId`, JOIN lấy `statusName` |
| `login/register/profile/member/role` | Giữ nguyên | Thêm kiểm tra dữ liệu, `obscureText` |
| `Helper.randomString` | `Helper` + `HealthCalc` | Hàm `static` thuần |

Mỗi bảng có: model (`xxx.dart`), repository (`xxx_repository.dart`), page (`xxx_page.dart`).
Form thêm dữ liệu là **page riêng** (`xxx_add_page.dart`) giống `login_page`/`register_page`:
`Navigator.pop(context, true)` khi lưu, trang gọi dùng `await Navigator.pushNamed(...)` rồi tải lại nếu kết quả là `true`.

Phần thêm ngoài mẫu: `SessionHelper.requireLogin/requireAdmin` (chặn trang khi chưa đăng nhập / không phải admin)
và `ReminderHelper` (tạo danh sách nhắc nhở). Cả hai chỉ ghép từ `SessionHelper`, repository và `Navigator` đã học.

## Tài liệu
- `HUONG_DAN_SU_DUNG.md`: cách dùng từng chức năng.
- `GIAI_THICH.md`: giải thích kỹ thuật, luồng từng chức năng, kịch bản demo.
- `BO_VAN_DAP.md`: bộ 140 câu hỏi–đáp (cơ bản đến câu bẫy), bài đọc code, bài sửa code tại chỗ.
