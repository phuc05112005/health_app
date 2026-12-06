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

| Nhóm              | Chức năng                                                                             |
| ----------------- | ------------------------------------------------------------------------------------- |
| Tài khoản         | Đăng ký (có năm sinh), đăng nhập, đăng xuất, trang tài khoản, phân quyền member/admin |
| Hồ sơ người thân  | Một tài khoản quản lý sức khỏe nhiều người: thêm, sửa, xóa, đổi hồ sơ đang xem        |
| Thư viện bài tập  | Trang chủ lọc theo nhóm (FilterChip), lưới bài tập, trang chi tiết, bài tập cùng nhóm |
| Kế hoạch hôm nay  | Thêm bài, tăng/giảm số phút, xóa, "Ghi nhật ký"                                       |
| Lịch tập          | Lên lịch ngày giờ (lặp 7 ngày), hoàn thành (tự ghi nhật ký), bỏ qua, xóa              |
| Nhắc nhở          | Khung nhắc nhở ở trang chủ                                                            |
| Nhật ký tập luyện | Xem lịch sử, xóa; tự tính calo                                                        |
| Chỉ số cơ thể     | Nhập cân nặng + chiều cao, tự tính BMI và phân loại                                   |
| Mục tiêu          | Cân nặng mục tiêu, thanh tiến độ                                                      |
| Thống kê          | BMI, tiến độ, bảng 7 ngày (số buổi, phút, calo)                                       |
| Quản trị          | Thành viên, vai trò, quản lý thư viện bài tập, tổng quan sức khỏe mọi hồ sơ           |

Nhắc nhở hiện ở trang chủ khi mở app hoặc quay về: buổi tập đến giờ / sắp tới / quá hạn, hôm nay chưa tập (sau 15:00),
chưa có hoặc lâu chưa cập nhật chỉ số (từ 7 ngày). Không dùng thông báo hệ thống vì phải thêm package ngoài chương trình học.
