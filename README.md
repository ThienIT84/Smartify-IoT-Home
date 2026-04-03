# Smartify - IoT Smart Home App

Ứng dụng Flutter điều khiển nhà thông minh cho demo thực tế với ESP32, MQTT và Supabase.

## Mục tiêu dự án

- Xây dựng ứng dụng mobile điều khiển thiết bị IoT theo thời gian thực.
- Tối ưu trải nghiệm người dùng: onboarding, đăng nhập, dashboard, thêm thiết bị, điều khiển theo từng loại thiết bị.
- Kết nối được với phần cứng thật trong môi trường demo/lab.
- Tạo nền tảng mở rộng cho tự động hóa nhà thông minh.

## Tính năng chính

- Đăng ký, đăng nhập, quên mật khẩu với Supabase Auth.
- Dashboard hiển thị thiết bị, trạng thái và quick actions.
- Thêm thiết bị bằng quy trình quét mã và cấu hình.
- Điều khiển thiết bị theo loại:
  - Đèn: White, Color, Scene.
  - Camera: giao diện điều khiển CCTV.
  - Loa: giao diện âm lượng và media controls.
- Luồng onboarding và thiết lập nhà ban đầu.

## Tech stack

- Flutter, Dart
- Supabase (Auth, backend services)
- MQTT client cho giao tiếp IoT
- Shared Preferences cho lưu trữ cục bộ
- Mobile Scanner cho QR/Barcode scan

## Kiến trúc tổng quan

- `lib/core`: theme, constants, widgets dùng chung
- `lib/features`: module theo tính năng (auth, dashboard, device setup, device control, smart, account)
- `lib/services`: tích hợp MQTT và Supabase
- `assets/images`: tài nguyên hình ảnh giao diện

## Độ hoàn thiện hiện tại

- ✅ Hoàn thiện luồng auth và onboarding cơ bản.
- ✅ Hoàn thiện dashboard và điều hướng chính.
- ✅ Hoàn thiện luồng thêm thiết bị theo UI hiện tại.
- ✅ Hoàn thiện các màn hình điều khiển đèn, camera, loa.
- ✅ Đã tinh chỉnh responsive để giảm overflow trên màn hình nhỏ.
- ✅ Đã xử lý vùng an toàn phía trên để tránh che status bar.

## Hạn chế hiện tại

- Chưa có bộ test tự động đầy đủ cho các luồng quan trọng.
- Chưa chuẩn hóa hoàn toàn quy trình cấu hình môi trường cho production.
- Một số phần backend và automation nâng cao vẫn ở mức demo.

## Hướng phát triển

- Bổ sung test unit và widget test cho các module chính.
- Tách cấu hình môi trường theo dev, staging, production.
- Nâng cấp bảo mật cấu hình và quy trình quản lý secret.
- Mở rộng automation scenes và lịch hoạt động thiết bị.
- Bổ sung logging, monitoring, crash reporting.
- Chuẩn bị CI/CD cho build và phát hành.

## Cài đặt nhanh

**Yêu cầu:**
- Flutter SDK mới
- Thiết bị Android hoặc iOS để chạy thử

**Các bước:**
1. Cài dependencies:
   ```bash
   flutter pub get
   ```

2. Tạo file `.env` từ template và điền cấu hình (xem mục dưới)

3. Chạy ứng dụng:
   ```bash
   flutter run
   ```

## Biến môi trường mẫu

Tạo file `.env` tại gốc dự án:
```
SUPABASE_URL=your_supabase_url_here
SUPABASE_ANON_KEY=your_supabase_anon_key_here
```

## Bảo mật trước khi public repo

⚠️ **Quan trọng:**
- Không commit file `.env` thật với key real.
- Không đưa service role key vào ứng dụng client.
- Luôn dùng placeholder trong `.env.example`.
- Rotate key nếu key từng bị commit công khai.

## Tài liệu tham khảo

- [Flutter Docs](https://docs.flutter.dev/)
- [MQTT Protocol](https://mqtt.org/)
- [Supabase Flutter](https://supabase.com/docs/reference/dart/)
- [Material 3 Design](https://m3.material.io/)
