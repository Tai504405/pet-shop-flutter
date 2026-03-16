# Petivo - Ứng dụng Quản lý & Mua sắm sản phẩm Thú cưng

Petivo là một ứng dụng di động được xây dựng bằng Flutter, cung cấp giải pháp mua sắm phụ kiện, thức ăn và đồ dùng cho thú cưng một cách tiện lợi. Ứng dụng tích hợp hệ thống quản lý đơn hàng và phân quyền người dùng thông qua Firebase.

## 🚀 Tính năng chính

### Dành cho Khách hàng
- **Đăng ký & Đăng nhập**: Quản lý tài khoản cá nhân.
- **Duyệt sản phẩm**: Xem danh sách sản phẩm đa dạng cho chó, mèo...
- **Giỏ hàng thông minh**: Thêm sản phẩm, điều chỉnh số lượng và tính tổng tiền tự động.
- **Đặt hàng**: Quy trình đặt hàng nhanh chóng với thông tin cá nhân được bảo mật.
- **Theo dõi đơn hàng**: Kiểm tra trạng thái đơn hàng (Đang chờ xử lý, Đang giao, Đã hoàn thành).

### Dành cho Quản trị viên (Admin)
- **Quản lý kho hàng**: Thêm mới sản phẩm trực tiếp từ ứng dụng kèm hình ảnh.
- **Quản lý đơn hàng**: Xem chi tiết các đơn hàng mới, thông tin khách hàng và cập nhật trạng thái đơn hàng để thông báo cho người dùng.
- **Phân quyền bảo mật**: Tự động chuyển hướng đến bảng điều khiển Admin dựa trên vai trò người dùng trong hệ thống.

## 🛠 Công nghệ sử dụng
- **Frontend**: Flutter (Dart)
- **Backend & Database**: 
  - Firebase Authentication (Quản lý người dùng)
  - Cloud Firestore (Cơ sở dữ liệu NoSQL cho sản phẩm và đơn hàng)
- **UI/UX**: Google Fonts (Poppins), Custom Gradients, Micro-animations.

## 📥 Cài đặt và Chạy thử

1. **Yêu cầu**: Đã cài đặt Flutter SDK và có kết nối Internet.
2. **Tải thư viện**:
   ```bash
   flutter pub get
   ```
3. **Chạy ứng dụng**:
   - Chạy trên Web (Chrome): `flutter run -d chrome`
   - Chạy trên Windows: `flutter run -d windows` (Yêu cầu Visual Studio C++)
   - Chạy trên Android/BlueStacks: Đảm bảo đã bật ADB và kết nối thiết bị.

## 📝 Thông tin thêm
Dự án được phát triển với trọng tâm là trải nghiệm người dùng mượt mà và hệ thống quản lý đơn hàng minh bạch cho quản trị viên.

---
*Phát triển bởi Tai504405*
