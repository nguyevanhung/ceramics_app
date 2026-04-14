# 📱 Ứng Dụng Quản Lý Cửa Hàng Gốm

**API chính:** http://interview.geneat.pro/api/v1

##  Cấu Hình Base URL cho API

Base URL API được cấu hình trong file `lib/config/app_config.dart`:

```dart
static const String baseUrl = 'http://interview.geneat.pro/api/v1';
```


**Tài khoản test**: `0901234567` / `123456`

---

## 📦 Các Thư Viện (Packages) Chính Đã Sử Dụng


| **provider** | Quản lý trạng thái (state management) 
| **dio** | HTTP client để gọi API, hỗ trợ JWT tokens 
| **flutter_secure_storage** | Lưu trữ token an toàn 
| **fl_chart** | Vẽ biểu đồ (pie chart, bar chart) 
| **intl** | Định dạng ngày tháng, số tiền 
| **json_annotation** | Sinh mã JSON serialization tự động 
| **json_serializable** | Tạo code mapping JSON ↔ Dart object 

---

## Các Tính Năng

- Đăng nhập với JWT token
- Danh sách sản phẩm
- Tạo đơn hàng + Giỏ hàng
- Thống kê doanh số (biểu đồ)
- Xử lý lỗi toàn cục

---


```bash
flutter run
flutter pub run build_runner build

