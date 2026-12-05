# HƯỚNG DẪN SỬ DỤNG — health_app (Quản lý sức khỏe)

## 1. Chạy ứng dụng
```
flutter pub get
flutter run -d windows        # hoặc thiết bị bạn đang dùng
flutter test                  # chạy kiểm tra các hàm tính toán
```
- Lần chạy đầu app tự tạo database `healthApp4.db` kèm dữ liệu mẫu (13 bài tập, 3 nhóm, tài khoản admin).
- **Tài khoản admin có sẵn:** `admin@health.app` / `admin123`.
- Muốn làm lại dữ liệu từ đầu: đóng app, xóa file `healthApp4.db` (thường nằm trong thư mục `.dart_tool/sqflite_common_ffi/databases` của project khi chạy trên máy tính), rồi chạy lại. Nếu còn phiên đăng nhập cũ, app tự đăng xuất.

## 2. Làm quen giao diện
- **Trang chủ** là thư viện bài tập: hàng chip nhóm (Cardio, Sức mạnh, Linh hoạt) ở trên, lưới bài tập ở dưới.
- **Menu** nằm ở **góc phải trên cùng** (biểu tượng ba gạch). Chưa đăng nhập chỉ có Đăng nhập / Đăng ký; đăng nhập rồi mới có đủ chức năng.
- Sau khi đăng nhập, đầu trang chủ có khung **"Đang xem hồ sơ: …"** (đang quản lý sức khỏe của ai) và khung **Nhắc nhở** (khi có).
- Mọi trang dữ liệu hiện tên hồ sơ đang xem trên thanh tiêu đề, ví dụ "Kế hoạch hôm nay (Nguyễn An)".

## 3. Ý tưởng chính: một tài khoản, nhiều hồ sơ
Bạn đăng nhập bằng **một tài khoản**, nhưng có thể quản lý sức khỏe của **nhiều người** (bản thân, vợ/chồng, con, bố, mẹ).
Mỗi người là một **hồ sơ** có dữ liệu riêng: chỉ số, mục tiêu, kế hoạch, lịch tập, nhật ký. Đổi hồ sơ đang xem là cả app chuyển sang dữ liệu của người đó.

## 4. Hướng dẫn từng chức năng

### 4.1 Xem thư viện bài tập (không cần đăng nhập)
1. Ở trang chủ bấm một chip nhóm để lọc; bấm lại để bỏ lọc.
2. Bấm **Chi tiết** ở một bài: xem mô tả, mức độ, calo/phút, dụng cụ, lợi ích, lưu ý (chỉ hiện nếu có) và các **bài cùng nhóm** (bấm để chuyển sang bài đó).

### 4.2 Đăng ký và đăng nhập
1. Menu → **Đăng ký**: nhập email, mật khẩu (từ 6 ký tự), tên, họ, **năm sinh** → Đăng ký. App tự tạo hồ sơ "Bản thân" cho bạn.
2. Menu → **Đăng nhập**: nhập email và mật khẩu. Mật khẩu hiện dấu chấm.
3. Menu → **Đăng xuất** để thoát. Menu → email của bạn mở trang **Tài khoản** (thông tin đăng nhập).

### 4.3 Hồ sơ người thân
Menu → **Hồ sơ người thân**.
- **Thêm người thân:** nhập họ tên, năm sinh, chọn quan hệ (Vợ/Chồng, Con, Bố, Mẹ, Khác) → Lưu.
- **Đổi hồ sơ đang xem:** bấm biểu tượng hai mũi tên ở hồ sơ muốn xem. Hồ sơ đang xem có dấu ✓ và chữ "Đang xem". Từ lúc này mọi trang dùng dữ liệu của hồ sơ đó.
- **Sửa:** bấm biểu tượng bút chì (đổi tên, năm sinh, quan hệ; hồ sơ "Bản thân" không đổi quan hệ được).
- **Xóa:** bấm biểu tượng thùng rác **hai lần** (lần đầu chỉ cảnh báo và đổi màu đỏ). Xóa là mất toàn bộ dữ liệu của hồ sơ đó. Không xóa được hồ sơ "Bản thân" và hồ sơ đang xem.

### 4.4 Chỉ số cơ thể và BMI
Menu → **Chỉ số cơ thể** → **Thêm chỉ số**.
1. Nhập **cân nặng (kg)** và **chiều cao (cm)** (chiều cao được điền sẵn từ lần trước) → Lưu. Chỉ số được lưu cho ngày hôm nay.
2. Danh sách hiện từng lần đo kèm **BMI** và phân loại (Thiếu cân / Bình thường / Thừa cân / Béo phì). Bấm thùng rác để xóa lần đo nhập sai.
3. Với hồ sơ dưới 18 tuổi, trang nhắc rằng phân loại BMI dành cho người lớn, chỉ tham khảo.
- Cách tính: BMI = cân nặng ÷ (chiều cao tính bằng mét)². Ví dụ 70 kg, 175 cm → 22,9 (Bình thường).

### 4.5 Mục tiêu cân nặng
Menu → **Mục tiêu** → **Đặt mục tiêu mới**.
1. Cần có ít nhất một chỉ số cơ thể trước (để biết cân nặng lúc bắt đầu).
2. Nhập cân nặng mục tiêu (khác cân nặng hiện tại) → Lưu.
3. Trang Mục tiêu hiện cân nặng lúc đặt, mục tiêu, cân nặng hiện tại và thanh tiến độ (%). Giảm cân hay tăng cân đều tính đúng. Mỗi lần đặt mục tiêu mới sẽ thay mục tiêu đang hiển thị.

### 4.6 Kế hoạch hôm nay và ghi nhật ký
Dùng khi bạn muốn **ghi lại những bài đã tập hôm nay**.
1. Vào **Chi tiết** của một bài → **Thêm vào kế hoạch** (mặc định 30 phút; thêm lại bài đó thì cộng thêm 30 phút).
2. Menu → **Kế hoạch hôm nay**: bấm **−** / **+** để đổi số phút (mỗi lần 5 phút), thùng rác để bỏ bài. Dưới bảng có tổng thời gian và calo dự kiến.
3. Tập xong bấm **Ghi nhật ký**: các bài chuyển vào Nhật ký của hôm nay và kế hoạch được làm trống.

### 4.7 Lịch tập
Dùng khi bạn muốn **hẹn trước** một buổi tập.
1. Menu → **Lịch tập** → **Thêm lịch tập** (hoặc ở Chi tiết bài → **Lên lịch tập**, bài sẽ được chọn sẵn).
2. Chọn bài, chọn ngày (hôm nay đến 6 ngày tới), nhập giờ dạng `HH:mm` (ví dụ `06:30`), nhập số phút. Bật **Lặp lại hàng ngày trong 7 ngày** để tạo 7 buổi liên tiếp. Không đặt được giờ đã qua trong ngày hôm nay.
3. Mỗi buổi có trạng thái:
   - **Chờ tập** → bấm dấu tích **Hoàn thành** (chỉ khi đã đến ngày tập): buổi chuyển "Đã hoàn thành" và **tự ghi vào Nhật ký**.
   - **Bỏ qua** (biểu tượng bỏ qua): đánh dấu không tập, giữ lại lịch sử.
   - **Xóa**: bỏ hẳn buổi đó.
   - Buổi còn "Chờ tập" mà đã qua ngày hiển thị là **Quá hạn**.

### 4.8 Nhắc nhở
Khung **Nhắc nhở** ở trang chủ tự cập nhật mỗi khi bạn mở app hoặc quay về trang chủ:
- "Đã đến giờ tập … / Sắp tới: …" cho lịch hôm nay.
- "Bạn có N buổi tập quá hạn chưa xác nhận".
- "Hôm nay chưa ghi nhận buổi tập nào" (sau 15:00).
- Nhắc nhập chỉ số khi chưa có, hoặc đã từ 7 ngày chưa cập nhật cân nặng.
Lưu ý: đây là nhắc nhở **trong app**, không phải thông báo hiện ra khi tắt app.

### 4.9 Nhật ký tập luyện
Menu → **Nhật ký tập luyện**: lịch sử các buổi đã tập (bài, số phút, ngày, calo). Nhật ký chỉ có hai nguồn: nút **Ghi nhật ký** (Kế hoạch) và nút **Hoàn thành** (Lịch tập). Ở đây bạn chỉ xem và xóa buổi ghi nhầm.

### 4.10 Thống kê
Menu → **Thống kê**: BMI mới nhất, tiến độ mục tiêu cân nặng, và bảng **7 ngày gần nhất** (số buổi, số phút, calo từng ngày) kèm dòng tổng. Ngày không tập hiển thị 0.

### 4.11 Dành cho admin (đăng nhập `admin@health.app`)
Menu của admin có thêm:
- **Thành viên:** danh sách tài khoản, nút xóa (không xóa được chính mình; xóa tài khoản sẽ xóa luôn các hồ sơ và dữ liệu của tài khoản đó).
- **Vai trò:** xem danh sách vai trò (member, admin).
- **Quản lý bài tập:** thêm bài tập mới (tên, nhóm, mức độ, calo/phút, mô tả; dụng cụ/lợi ích/lưu ý có thể bỏ trống) hoặc xóa. Bài đang nằm trong kế hoạch, nhật ký hoặc lịch tập của ai đó thì không xóa được.
- **Sức khỏe thành viên:** bảng mọi hồ sơ trong hệ thống: tài khoản chủ, tên, quan hệ, tuổi, cân nặng và BMI mới nhất.

## 5. Bảng tóm tắt chức năng

| Chức năng | Để làm gì | Vào từ đâu |
|---|---|---|
| Thư viện bài tập | Xem, lọc bài tập, xem chi tiết | Trang chủ |
| Đăng ký / Đăng nhập | Tạo và dùng tài khoản | Menu |
| Hồ sơ người thân | Quản lý sức khỏe nhiều người | Menu |
| Chỉ số cơ thể | Nhập cân nặng, chiều cao, xem BMI | Menu |
| Mục tiêu | Đặt và theo dõi cân nặng mục tiêu | Menu |
| Kế hoạch hôm nay | Gom bài tập rồi ghi vào nhật ký | Chi tiết bài → Menu |
| Lịch tập | Hẹn giờ tập, lặp 7 ngày, hoàn thành/bỏ qua | Menu hoặc Chi tiết bài |
| Nhắc nhở | Nhắc lịch, quá hạn, nhập chỉ số | Trang chủ (tự hiện) |
| Nhật ký tập luyện | Xem lịch sử các buổi đã tập | Menu |
| Thống kê | Bảng 7 ngày, BMI, tiến độ | Menu |
| Quản trị | Thành viên, vai trò, bài tập, tổng quan sức khỏe | Menu (admin) |

## 6. Giới hạn nhập liệu
Mật khẩu ≥ 6 ký tự · năm sinh từ 1900 đến năm nay · cân nặng 5–300 kg · chiều cao 40–250 cm · cân nặng mục tiêu 5–300 kg ·
số phút lịch tập 5–600 · kế hoạch 5–600 phút (bước 5).

## 7. Hỏi đáp nhanh
- **Không thấy menu?** Biểu tượng ba gạch ở góc phải trên cùng của thanh tiêu đề.
- **Vừa ghi mà không thấy trong Nhật ký?** Nhật ký theo hồ sơ đang xem; kiểm tra dòng "Đang xem hồ sơ" ở trang chủ.
- **Ghi nhật ký cho ngày khác?** Ghi từ Kế hoạch luôn tính ngày hôm nay; buổi trong Lịch tập tính theo ngày của lịch khi bấm Hoàn thành.
- **Nhập nhầm cân nặng?** Vào Chỉ số cơ thể, xóa dòng sai rồi nhập lại.
- **Quên mật khẩu?** Chưa có chức năng khôi phục. Admin xóa tài khoản trong trang Thành viên để đăng ký lại.
- **Nhắc nhở không hiện?** Chỉ hiện khi có việc cần nhắc; hãy thử thêm một lịch tập giờ sau giờ hiện tại.
- **Dữ liệu lưu ở đâu?** Trong file database trên máy (SQLite), không gửi lên mạng.
