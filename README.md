# 🎨 COM – Commission Management

> Ứng dụng di động giúp **artist** quản lý các đơn **commission** của mình: theo dõi tiến độ, tiền cọc và thanh toán, hạn giao và thu nhập, tất cả **offline** trên điện thoại, không cần tài khoản.

![Platform](https://img.shields.io/badge/mobile-Android%20(Flutter)-02569B)
![Language](https://img.shields.io/badge/language-Dart-0175C2)
![Database](https://img.shields.io/badge/database-SQLite%20(sqflite)-003B57)
![State](https://img.shields.io/badge/state-Provider-7960B5)
![Web](https://img.shields.io/badge/web-Flutter%20Web%20(Netlify)-00C7B7)

🌐 **Bản web:** https://comthursday.netlify.app

---

## 1. Vấn đề và hướng giải quyết

Artist nhận commission thường quản lý đơn bằng tin nhắn, ghi chú hoặc bảng tính rời rạc:

| Vấn đề | Hậu quả |
|---|---|
| Hạn giao nằm rải rác trong tin nhắn | Quên hoặc nhầm deadline, trễ đơn |
| Tiền cọc và tiền còn lại không được ghi tập trung | Không biết khách đã trả bao nhiêu, còn phải thu bao nhiêu |
| Không có chỗ theo dõi đơn đang ở bước nào | Khó trả lời khách và khó sắp xếp công việc |
| Không có thống kê | Khó biết thu nhập theo thời gian, khó tìm lại đơn cũ |

**COM gom tất cả vào một ứng dụng offline.** Vòng đời một đơn:

```mermaid
flowchart LR
    A[Yêu cầu mới] --> B[Chờ cọc] --> C[Đang vẽ] --> D[Chờ duyệt] --> E[Hoàn thành]
    A -.-> X[Đã hủy]
    B -.-> X
    C -.-> X
    D -.-> X
```

> Trạng thái do artist tự chọn; ứng dụng không bắt buộc thứ tự chuyển trạng thái.

Trong khi vẽ, mỗi đơn có checklist 4 bước: **Sketch → Lineart → Coloring → Final Artwork**. Đánh dấu bước nào thì các bước trước đó tự hoàn thành.

---

## 2. Tính năng

| Nhóm | Chức năng |
|---|---|
| 📋 Commission | Tạo, xem, sửa, xóa (có hộp thoại xác nhận); tìm theo tên đơn, tên khách hoặc mã đơn; lọc theo 6 trạng thái và theo loại, dùng đồng thời |
| 🏷️ Loại commission | Tự thêm và xóa tên loại; xóa loại không làm hỏng đơn cũ; luôn giữ ít nhất một loại |
| ✅ Tiến độ | Checklist 4 bước tuần tự, phần trăm hoàn thành, đếm lượt chỉnh sửa miễn phí |
| 💰 Thanh toán | Ghi nhận từng khoản (cọc, một phần, thanh toán cuối), tự tính số đã nhận và còn phải thu, lịch sử thanh toán |
| 📅 Deadline | Lịch tháng, chấm tím (còn hạn) và chấm đỏ (quá hạn), danh sách quá hạn và còn hạn |
| 🔔 Nhắc hạn | Thông báo cục bộ lúc 9:00 sáng hôm trước và đúng ngày deadline (giờ Việt Nam), tự đặt lại khi dữ liệu thay đổi |
| 📊 Tổng quan và Thu nhập | Thống kê số đơn, deadline sắp đến, thu nhập tháng, tổng doanh thu, đã nhận, còn phải thu |
| 🛡️ Kiểm tra dữ liệu | Báo lỗi khi thiếu tên đơn hoặc tên khách, giá không lớn hơn 0, cọc lớn hơn giá, deadline trước ngày nhận, thanh toán vượt số còn lại |

**Bản web:** có bản Flutter web triển khai tại https://comthursday.netlify.app. Vì ứng dụng không có server, dữ liệu trên web và trên Android được lưu riêng, không đồng bộ với nhau. Thông báo nhắc hạn được thiết kế và kiểm thử cho Android.

**Chưa làm:** ảnh tham khảo đính kèm đơn (có sẵn cột dữ liệu), biểu đồ và thống kê doanh thu theo từng tháng, số suất vẽ, sửa hoặc xóa khoản thanh toán, đổi tên loại, sao lưu hoặc xuất dữ liệu, bản iOS (cần máy Mac).

---

## 3. Kiến trúc tổng quan

```mermaid
flowchart LR
    subgraph App["📱 Android app (Flutter)"]
        UI["Screens / Widgets"] --> PV["Provider<br/>(ChangeNotifier)"]
        PV --> RP["Repository<br/>(toàn bộ SQL)"]
        PV --> NS["NotificationService"]
    end
    RP --> DB[("SQLite<br/>com_v2.db")]
    NS --> OS["Hệ điều hành Android<br/>(hẹn giờ thông báo)"]
    PV -. "notifyListeners()" .-> UI
```

### Quy tắc phân chia

> **UI không viết SQL. Mọi thay đổi dữ liệu đi qua Provider → Repository, rồi Provider tải lại và báo giao diện vẽ lại.**

| Việc cần làm | Đi đường nào | Vì sao |
|---|---|---|
| Hiển thị danh sách, số liệu | Screens đọc từ Provider (`context.watch`) | Dữ liệu đã nằm sẵn trong bộ nhớ, màn hình tự cập nhật |
| Tạo, sửa, xóa đơn | Screens → Provider → Repository → SQLite | SQL nằm một chỗ, có transaction |
| Đánh dấu tiến độ, ghi thanh toán | Screens → Repository (qua Provider) | Kiểm tra quy tắc nghiệp vụ trước khi ghi |
| Đặt lời nhắc deadline | Provider `load()` → `NotificationService.syncAll()` | Mỗi lần dữ liệu đổi là đặt lại toàn bộ lời nhắc |

---

## 4. Công nghệ sử dụng

| Mục đích | Công nghệ |
|---|---|
| Framework và ngôn ngữ | Flutter 3.47.6, Dart 3.13.5, Material 3 |
| Cơ sở dữ liệu | SQLite qua `sqflite` ^2.4.1 (có `onUpgrade`, transaction, khóa ngoại) |
| Quản lý trạng thái | `provider` ^6.1.2 (`ChangeNotifier`) |
| Định dạng tiền và ngày | `intl` ^0.20.2, `path` ^1.9.0 |
| Lịch tháng | `table_calendar` |
| Thông báo | `flutter_local_notifications` 21.0.0, `timezone` 0.11.2 |
| Build Android | Android SDK 36, NDK 28.2.13676358, Gradle 9.3.1, core library desugaring |
| Bản web | Flutter web (`flutter build web`), triển khai trên Netlify |

---

## 5. Thiết kế cơ sở dữ liệu

Cơ sở dữ liệu `com_v2.db` (phiên bản 2) gồm **5 bảng**. Toàn bộ câu lệnh tạo bảng nằm trong [`docs/com_schema.sql`](docs/com_schema.sql).

![ERD](docs/COM_ERD.png)

```mermaid
erDiagram
    CUSTOMERS ||--o{ COMMISSIONS : "đặt"
    COMMISSIONS ||--|{ PROGRESS : "gồm 4 bước"
    COMMISSIONS ||--o{ PAYMENTS : "nhận tiền"

    CUSTOMERS {
        int id PK
        text name
        text contact
    }
    COMMISSIONS {
        int id PK
        text code UK
        text title
        int customer_id FK
        text artwork_type
        int price
        int deposit
        text received_date
        text deadline
        text status
        int revision_limit
        int revision_used
    }
    PROGRESS {
        int id PK
        int commission_id FK
        text step
        int sort_order
        int is_done
        text done_date
    }
    PAYMENTS {
        int id PK
        int commission_id FK
        int amount
        text type
        text paid_at
    }
    ARTWORK_TYPES {
        int id PK
        text name UK
    }
```

> `ARTWORK_TYPES` là bảng độc lập: đơn lưu tên loại dưới dạng chữ, nên xóa một loại không làm hỏng đơn cũ.

### Trạng thái của commission

| Giá trị lưu | Hiển thị | Còn xử lý |
|---|---|---|
| `New Request` | Yêu cầu mới | Có |
| `Waiting for Deposit` | Chờ cọc | Có |
| `In Progress` | Đang vẽ | Có |
| `Waiting for Approval` | Chờ duyệt | Có |
| `Completed` | Hoàn thành | Không |
| `Cancelled` | Đã hủy | Không |

### Quyết định thiết kế

- **Tiền là số nguyên** (VND không có phần lẻ); **ngày là chuỗi `yyyy-MM-dd`** nên sắp xếp đúng thứ tự thời gian.
- **Tách bảng thanh toán:** số đã nhận được tính từ các khoản thực tế, không lưu một con số có thể lệch.
- **Giá trị suy ra không lưu:** tiền còn lại, phần trăm tiến độ và trạng thái quá hạn được tính khi cần.
- **`ON DELETE CASCADE`:** xóa đơn thì tiến độ và thanh toán tự xóa theo (cần `PRAGMA foreign_keys = ON`).
- **Nâng phiên bản:** bản 2 chỉ thêm bảng `artwork_types` qua `onUpgrade`, dữ liệu bản 1 được giữ nguyên.

---

## 6. Quy tắc nghiệp vụ và độ tin cậy

- **Còn phải thu** = giá đơn − tổng các khoản đã nhận, không bao giờ nhỏ hơn 0.
- **Tiến độ tuần tự:** đánh dấu bước n thì bước 1 đến n hoàn thành; bỏ đánh dấu bước n thì bước n trở đi chưa hoàn thành.
- **Quá hạn** = đơn còn xử lý có deadline trước ngày hôm nay.
- **Kiểm tra dữ liệu hai lớp:** giao diện báo lỗi cho người dùng; Repository từ chối tên đơn và tên khách trống phòng khi giao diện bỏ sót.
- **Tạo đơn nằm trong một transaction:** khách hàng, đơn và 4 bước tiến độ cùng thành công hoặc không lưu gì.
- **Dữ liệu chỉ nằm trên thiết bị (hoặc trình duyệt với bản web):** không đăng nhập, không gửi lên server. Gỡ ứng dụng là mất dữ liệu vì chưa có sao lưu; dữ liệu web và Android không đồng bộ.
- **Thông báo** cần người dùng cho phép (Android 13 trở lên); nhắc hạn dùng chế độ hẹn giờ không chính xác tuyệt đối nên có thể lệch vài phút.

---

## 7. Giao diện

Giao diện theo bộ mockup 12 màn hình, tông lavender, thẻ bo góc (Figma: *[điền link nếu có]*).

| Màn hình | Nội dung chính |
|---|---|
| Tổng quan | Thu nhập tháng, 4 thẻ thống kê, 3 deadline gần nhất, 5 đơn gần đây |
| Commission | Tìm kiếm, chip lọc trạng thái, chip lọc loại, nút Tạo đơn, danh sách |
| Tạo / sửa đơn | Biểu mẫu có kiểm tra dữ liệu, chọn ngày, chọn loại kèm thêm/xóa loại |
| Chi tiết đơn | Ba thẻ Brief, Tiến độ, Thanh toán; nút sửa và xóa |
| Deadline | Thẻ xin quyền thông báo, nút thử thông báo, lịch tháng, danh sách quá hạn và còn hạn |
| Thu nhập | Tổng đã nhận, tổng doanh thu, còn phải thu, lịch sử thanh toán |

**Khác mockup:** logo ghi COM thay vì CMS; lọc bằng chip 6 trạng thái và chip loại thay cho 3 thẻ gom nhóm; chưa có số suất vẽ.

---

## 8. Cấu trúc repository

```
COM/
├── lib/
│   ├── main.dart
│   ├── core/          # app_theme, constants, formatters
│   ├── models/        # commission, progress_step, payment
│   ├── data/          # database_helper, commission_repository
│   ├── providers/     # commission_provider
│   ├── services/      # notification_service
│   ├── screens/       # home_shell, dashboard, commission_list, commission_form,
│   │                  # commission_detail, deadline, income
│   └── widgets/       # common, commission_card, artwork_type_sheet
├── android/           # cấu hình Android (build.gradle.kts, AndroidManifest.xml)
├── web/               # cấu hình bản web (index.html, manifest.json)
├── test/
├── docs/              # báo cáo, ERD, schema.sql
│   ├── BaoCao_COM.pdf
│   ├── COM_ERD.png
│   └── com_schema.sql
├── pubspec.yaml
└── README.md
```

---

## 9. Cài đặt và chạy

Yêu cầu: Flutter SDK, Android Studio (Android SDK, Command-line Tools, NDK), bật Developer Mode trên Windows.

```bash
flutter doctor        # mục Android toolchain phải có dấu tích
flutter pub get
flutter analyze
flutter run           # chạy trên máy ảo hoặc điện thoại Android
```

Đóng gói APK:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

> APK hiện ký bằng khóa debug: đủ để cài thử và trình bày, **chưa đưa lên Google Play** được.

Bản web:

```bash
flutter build web
# build/web  ->  triển khai lên Netlify (https://comthursday.netlify.app)
```

---

## 10. Lộ trình và tiến độ

- [x] **Giai đoạn 1:** giao diện và điều hướng theo mockup
- [x] **Giai đoạn 2:** SQLite và CRUD commission, tìm kiếm, lọc
- [x] **Giai đoạn 3:** tiến độ, thanh toán, lịch deadline, thông báo nhắc hạn, quản lý loại commission
- [x] **Giai đoạn 4:** số liệu ở Tổng quan và Thu nhập
- [x] **Giai đoạn 5:** kiểm tra bằng `flutter analyze`, đóng gói APK
- [x] **Bản web:** build Flutter web và triển khai trên Netlify
- [ ] Ảnh tham khảo, biểu đồ doanh thu theo tháng
- [ ] Sao lưu và xuất dữ liệu
- [ ] Bản iOS

Kiểm thử hiện chủ yếu là **thủ công** trên máy ảo Android; kiểm thử tự động còn rất ít.

---

## 11. Nhóm thực hiện

| Thành viên | Git cá nhân |
|---|---|
| *(Phạm Lê Minh Thư - 056306001745)* | *(http://github.com/thup16206-gif)* |
| *(Trần Ngọc Tú - 075206006564)* | *(https://github.com/TuDoii)* |
| *(Phạm Thanh Sang - 040207008220)* | *(https://github.com/thzan50-kingdom7)* |


Giảng viên hướng dẫn: Trương Quang Tuấn
Trường: Đại học Giao thông Vận tải Thành phố Hồ Chí Minh
Môn: Lập trình thiết bị di động
MHP: 012012103403
